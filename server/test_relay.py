"""Transport-level security/room tests, using live aiohttp sockets."""
import json
import struct
import unittest

from aiohttp import WSMsgType
from aiohttp.test_utils import TestClient, TestServer

from relay import PROTOCOL, create_app

HEADER = struct.Struct("<BI")


def guest_packet(kind, target, body):
    return HEADER.pack(kind, target) + json.dumps(body).encode()


class RelayTests(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.client = TestClient(TestServer(create_app()))
        await self.client.start_server()
        self.sockets = []

    async def asyncTearDown(self):
        for ws in self.sockets:
            await ws.close()
        await self.client.close()

    async def connect(self, op, code="", protocol=PROTOCOL):
        ws = await self.client.ws_connect("/ws")
        self.sockets.append(ws)
        await ws.send_json({"op": op, "protocol": protocol, "code": code})
        message = await ws.receive_json(timeout=3)
        return ws, message

    async def make_room(self):
        ws, info = await self.connect("create")
        self.assertEqual(info["op"], "created")
        self.assertEqual(len(info["code"]), 10)
        return ws, info["code"]

    async def enter(self, host, code):
        guest, info = await self.connect("join", code)
        self.assertEqual(info["op"], "joined")
        pid = info["id"]
        self.assertEqual(await host.receive_json(timeout=3), {"op": "peer_join", "id": pid})
        await guest.send_bytes(guest_packet(1, 1, {"name": "Guest"}))
        packet = await host.receive_bytes(timeout=3)
        self.assertEqual(HEADER.unpack_from(packet), (1, pid))
        return guest, pid

    async def test_relay_and_isolation(self):
        host, code = await self.make_room()
        g, pid = await self.enter(host, code)
        other, second = await self.make_room()
        self.assertNotEqual(code, second)
        outsider, opid = await self.enter(other, second)
        # Peer identities are room-local; the other room cannot see frames.
        self.assertEqual(pid, opid)
        await g.send_bytes(guest_packet(2, 1, ["move", [1, 0]]))
        msg = await host.receive_bytes(timeout=3)
        self.assertEqual(HEADER.unpack_from(msg), (2, pid))
        await host.send_bytes(HEADER.pack(3, pid) + b"world")
        self.assertEqual(await g.receive_bytes(timeout=3), HEADER.pack(3, pid) + b"world")
        with self.assertRaises(TimeoutError):
            await outsider.receive(timeout=.1)
        await host.close()
        ended = await g.receive_json(timeout=3)
        self.assertEqual(ended["op"], "closed")
        await other.send_bytes(HEADER.pack(3, opid) + b"other")
        self.assertEqual(await outsider.receive_bytes(timeout=3), HEADER.pack(3, opid) + b"other")

    async def test_capacity_and_version(self):
        host, code = await self.make_room()
        guests = [await self.enter(host, code) for _ in range(3)]
        full, response = await self.connect("join", code)
        self.assertEqual(response["op"], "error")
        self.assertIn("cheia", response["message"])
        incompatible, response = await self.connect("join", code, protocol=162)
        self.assertIn("incompatível", response["message"])
        invalid, response = await self.connect("join", "AAAAAAAAAA")
        self.assertIn("Sala não encontrada", response["message"])
        g, pid = guests[0]
        await g.close()
        self.assertEqual(await host.receive_json(timeout=3), {"op": "peer_leave", "id": pid})
        new, next_id = await self.enter(host, code)
        self.assertNotEqual(pid, next_id)

    async def test_guests_cannot_inject_snapshots_or_teleport(self):
        host, code = await self.make_room()
        guest, pid = await self.enter(host, code)
        await guest.send_bytes(HEADER.pack(3, 1) + b"spoofed")
        self.assertEqual((await guest.receive_json(timeout=3))["op"], "error")
        self.assertEqual((await host.receive_json(timeout=3))["op"], "peer_leave")
        guest, pid = await self.enter(host, code)
        await guest.send_bytes(guest_packet(2, 1, ["touch", [9999999, 0]]))
        self.assertEqual((await guest.receive_json(timeout=3))["op"], "error")
        self.assertEqual((await host.receive_json(timeout=3))["op"], "peer_leave")
        guest, pid = await self.enter(host, code)
        await guest.send_bytes(guest_packet(2, 1, ["grant_gold", 1000000]))
        self.assertEqual((await guest.receive_json(timeout=3))["op"], "error")
        self.assertEqual((await host.receive_json(timeout=3))["op"], "peer_leave")

    async def test_health(self):
        response = await self.client.get("/health")
        self.assertEqual(response.status, 200)
        data = await response.json()
        self.assertEqual(data["protocol"], PROTOCOL)
        self.assertNotIn("codes", data)


if __name__ == "__main__":
    unittest.main()
