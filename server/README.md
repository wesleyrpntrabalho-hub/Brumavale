# Brumavale relay — protocolo 163

Servidor de salas privadas para o Brumavale 1.63.0. Não simula o jogo: o
anfitrião executa a campanha. O serviço transporta mensagens WebSocket entre
pares autorizados e mantém apenas as salas ativas em memória.

## Executar localmente

```sh
python -m pip install -r server/requirements.txt
PORT=8080 python server/relay.py
```

Verifique `http://127.0.0.1:8080/health`. O cliente local aceita
`ws://127.0.0.1:8080/ws`; conexões externas precisam de WSS com certificado
válido. O Dockerfile permite instalação em outros provedores.

## Hospedagem pública

O Blueprint `render.yaml` solicita um web service no plano Free, sem banco.
Aponte um domínio HTTPS/WSS para a aplicação. Em Railway ou outro serviço,
use o diretório `server/` e o Dockerfile, exponha a porta `PORT` e configure
`/health` para verificação. Nunca coloque chaves no repositório. Os limites e
preços do provedor são independentes do jogo.

Antes de divulgar a URL, confirme `GET /health` e execute um teste real de
criação, entrada, movimento e fechamento de sala pela rede pública. Depois
atualize `docs/online-server.json` para
`{"protocol":163,"endpoint":"wss://DOMINIO/ws"}`. O menu do jogo consulta esse
diretório confiável sem precisar de novo APK. O campo vazio significa que o
servidor público ainda não foi ativado; não é uma URL fictícia.

### Protocolo

Handshake JSON: `{"op":"create","protocol":163}` ou
`{"op":"join","protocol":163,"code":"XXXXXXXXXX"}`. Eventos JSON de entrada,
saída, sala cheia, encerramento e heartbeat. Quadros binários de 5 bytes de
cabeçalho (tipo uint8 + id uint32 little-endian) e corpo:
1 avatar JSON, 2 comando JSON, 3 estado completo comprimido GZIP,
4 delta confiável comprimido GZIP. Só o anfitrião envia 3/4; só um visitante
registrado envia 1/2. O serviço atribui a identidade e restringe o destino.
O cliente limita a descompressão a 4 MiB e o relay limita o quadro a 128 KiB.

O código é um convite privado aleatório de 10 caracteres (não é conta).
Não há lista pública; compartilhe apenas com pessoas de confiança.
O anfitrião é a autoridade, portanto não é um sistema competitivo à prova
de trapaça. Saves e inventário do visitante não são gravados pelo relay.

### Testes

```sh
(cd server && python -m unittest -v test_relay)
bash tools/test_online.sh
```

A CI também verifica o cliente Android nativo, por conexão real via adb
reverse, e os testes de regressão do jogo.
