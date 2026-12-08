"""Brumavale 1.63 private-room WebSocket relay. No account or save storage."""
import asyncio
import json
import os
import secrets
import struct
import time
from dataclasses import dataclass, field

from aiohttp import WSMsgType, web

PROTOCOL = 163
ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
MAX_ROOMS = 32
MAX_CONNECTIONS = 128
MAX_FRAME = 128 * 1024
MAX_COMMAND = 4096
MAX_PLAYERS = 4
HEADER = struct.Struct("<BI")
COMMANDS = {"move", "touch", "attack", "skill", "interact", "class_skill",
            "select_lineage", "quick_potion", "torch", "guard"}


def valid_guest_message(kind, packet):
    try:
        value = json.loads(packet[HEADER.size:])
    except (ValueError, UnicodeDecodeError, RecursionError):
        return False
    if kind == 1:
        return (isinstance(value, dict) and len(value) <= 24 and
                all(isinstance(k, str) and isinstance(v, str) and len(v) <= 64
                    for k, v in value.items()))
    if not isinstance(value, list) or len(value) != 2 or not isinstance(value[0], str):
        return False
    name, payload = value
    if name not in COMMANDS:
        return False
    if name in {"move", "touch"}:
        return (isinstance(payload, list) and len(payload) == 2 and
                all(type(v) is int and abs(v) <= 10000 for v in payload))
    if name in {"class_skill", "select_lineage"}:
        return isinstance(payload, str) and len(payload) <= 64
    if name == "quick_potion":
        return type(payload) is bool
    return payload is None


@dataclass(eq=False)
class Player:
    ws: web.WebSocketResponse
    room: "Room"
    id: int
    messages: float = 45
    budget: float = 512 * 1024
    last: float = field(default_factory=time.monotonic)
    ready: bool = False

    def allow(self, size: int) -> bool:
        now = time.monotonic()
        elapsed, self.last = now - self.last, now
        self.messages = min(45, self.messages + elapsed * 25)
        self.budget = min(512 * 1024, self.budget + elapsed * 256 * 1024)
        if self.messages < 1 or self.budget < size:
            return False
        self.messages -= 1
        self.budget -= size
        return True


@dataclass
class Room:
    code: str
    players: dict[int, Player] = field(default_factory=dict)
    next_id: int = 2
    closed: bool = False


async def send_event(ws, op, **kwargs):
    if not ws.closed:
        await asyncio.wait_for(ws.send_json({"op": op, **kwargs}), timeout=5)


async def reject(ws, reason):
    try:
        await send_event(ws, "error", message=reason)
        # Allow clients polling at 30 FPS to read the rejection before close.
        await asyncio.sleep(0.15)
    finally:
        await ws.close(code=1008, message=b"room request rejected")


class Relay:
    def __init__(self):
        self.rooms: dict[str, Room] = {}
        self.connections = 0

    async def health(self, request):
        return web.json_response({"service": "brumavale-relay", "protocol": PROTOCOL,
                                  "status": "ok", "rooms": len(self.rooms)})

    async def _leave(self, player):
        room = player.room
        if room.closed or room.players.get(player.id) is not player:
            return
        room.players.pop(player.id, None)
        if player.id == 1:
            room.closed = True
            self.rooms.pop(room.code, None)
            guests = list(room.players.values())
            room.players.clear()
            async def close_guest(guest):
                try:
                    await send_event(guest.ws, "closed", message="O anfitrião encerrou a sala.")
                    await asyncio.sleep(0.1)
                except (ConnectionError, asyncio.TimeoutError):
                    pass
                finally:
                    await guest.ws.close(code=1000, message=b"host left")
            await asyncio.gather(*(close_guest(g) for g in guests), return_exceptions=True)
        elif 1 in room.players:
            try:
                await send_event(room.players[1].ws, "peer_leave", id=player.id)
            except (ConnectionError, asyncio.TimeoutError):
                pass

    async def _handshake(self, ws):
        try:
            first = await ws.receive(timeout=12)
            if first.type != WSMsgType.TEXT or len(first.data) > 512:
                await reject(ws, "Pedido de sala inválido.")
                return None
            req = json.loads(first.data)
            if not isinstance(req, dict) or type(req.get("protocol")) is not int or req["protocol"] != PROTOCOL:
                await reject(ws, "Versão incompatível. Atualize o Brumavale em todos os aparelhos.")
                return None
        except (ValueError, asyncio.TimeoutError):
            await reject(ws, "Pedido de sala inválido ou expirado.")
            return None
        op = req.get("op")
        if op == "create":
            if len(self.rooms) >= MAX_ROOMS:
                await reject(ws, "Servidor cheio. Tente novamente mais tarde.")
                return None
            code = "".join(secrets.choice(ALPHABET) for _ in range(10))
            while code in self.rooms:
                code = "".join(secrets.choice(ALPHABET) for _ in range(10))
            room = Room(code)
            player = Player(ws, room, 1, ready=True)
            room.players[1] = player
            self.rooms[code] = room
            try:
                await send_event(ws, "created", code=code, id=1)
            except (ConnectionError, asyncio.TimeoutError):
                await self._leave(player)
                return None
            return player
        if op == "join":
            code = req.get("code")
            if not isinstance(code, str) or len(code) != 10 or any(c not in ALPHABET for c in code):
                await reject(ws, "Código inválido. Confira o código do anfitrião.")
                return None
            room = self.rooms.get(code)
            if room is None or room.closed:
                await reject(ws, "Sala não encontrada ou encerrada.")
                return None
            if len(room.players) >= MAX_PLAYERS:
                await reject(ws, "Sala cheia (4 jogadores).")
                return None
            player = Player(ws, room, room.next_id)
            room.next_id += 1
            room.players[player.id] = player
            try:
                # Announce to host first so the guest's first packet cannot race its registration.
                await send_event(room.players[1].ws, "peer_join", id=player.id)
                await send_event(ws, "joined", code=code, id=player.id)
            except (ConnectionError, asyncio.TimeoutError):
                await self._leave(player)
                return None
            return player
        await reject(ws, "Operação de sala desconhecida.")
        return None

    async def socket(self, request):
        if self.connections >= MAX_CONNECTIONS:
            return web.Response(status=503, text="Servidor cheio.")
        self.connections += 1
        # A host whose TCP transport vanished behind a proxy must not
        # strand visitors. Detect a missing pong in ~15 seconds.
        ws = web.WebSocketResponse(heartbeat=10, timeout=1.0, max_msg_size=MAX_FRAME, compress=False)
        player = None
        try:
            await ws.prepare(request)
            player = await self._handshake(ws)
            if player is None:
                return ws
            async for msg in ws:
                if msg.type == WSMsgType.TEXT:
                    # Application heartbeats keep idle rooms detectable; no arbitrary text routing.
                    if msg.data == '{"op":"ping"}' and player.allow(len(msg.data)):
                        await send_event(ws, "pong")
                        continue
                    await self._leave(player)
                    await reject(ws, "Mensagem inválida.")
                    break
                if msg.type != WSMsgType.BINARY:
                    if msg.type == WSMsgType.ERROR:
                        break
                    continue
                packet = msg.data
                if len(packet) <= HEADER.size or not player.allow(len(packet)):
                    await self._leave(player)
                    await reject(ws, "Limite de mensagens excedido ou pacote inválido.")
                    break
                kind, target = HEADER.unpack_from(packet)
                room = player.room
                if room.closed:
                    break
                if player.id == 1:
                    # Host alone sends snapshots (3: full, 4: delta); never to another room.
                    if kind not in (3, 4) or target == 1:
                        await self._leave(player)
                        await reject(ws, "Comando de anfitrião inválido.")
                        break
                    receiver = room.players.get(target)
                    if receiver is None or not receiver.ready:
                        continue
                else:
                    # Guest may announce one avatar, then only send bounded input commands.
                    if (len(packet) > MAX_COMMAND or kind not in (1, 2) or target != 1 or
                            (kind == 1) == player.ready or not valid_guest_message(kind, packet)):
                        await self._leave(player)
                        await reject(ws, "Comando de visitante inválido.")
                        break
                    receiver = room.players.get(1)
                    if receiver is None:
                        break
                    if kind == 1:
                        player.ready = True
                    # Identity is assigned by relay, never trusted from a guest.
                    packet = HEADER.pack(kind, player.id) + packet[HEADER.size:]
                try:
                    await asyncio.wait_for(receiver.ws.send_bytes(packet), timeout=5)
                except (ConnectionError, asyncio.TimeoutError):
                    # A slow receiver must not block an entire room indefinitely.
                    await receiver.ws.close(code=1013, message=b"slow connection")
                    await self._leave(receiver)
        except (ConnectionError, asyncio.TimeoutError):
            pass
        finally:
            self.connections -= 1
            if player:
                # TCP loss can cancel the request handler; room cleanup must
                # outlive that request and still notify the remaining peers.
                await asyncio.shield(self._leave(player))
        return ws


def create_app():
    relay = Relay()
    app = web.Application(client_max_size=MAX_FRAME)
    app.router.add_get("/", relay.health)
    app.router.add_get("/health", relay.health)
    app.router.add_get("/ws", relay.socket)
    return app


if __name__ == "__main__":
    web.run_app(create_app(), host="0.0.0.0", port=int(os.getenv("PORT", "8080")),
                access_log=None)
