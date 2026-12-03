import hashlib, json, pathlib, sys
revision = int(sys.argv[1])
pack = pathlib.Path(sys.argv[2])
if revision <= 2:
    raise SystemExit("revision must exceed launcher base 2")
data = pack.read_bytes()
if not 0 < len(data) <= 64*1024*1024:
    raise SystemExit("pack outside supported size")
manifest = {"protocol": 1, "revision": revision, "size": len(data), "sha256": hashlib.sha256(data).hexdigest()}
pack.with_name("brumavale-update.json").write_text(json.dumps(manifest,indent=2)+"\n")
print(manifest)
