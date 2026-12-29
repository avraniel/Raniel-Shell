"""Relay local Codex command reviews. Only explicit UI clicks send decisions."""
import asyncio
import json
import os
from pathlib import Path
import secrets
import sys
import time
import unicodedata


def review(params):
    command = params.get("command")
    cwd = params.get("cwd")
    reason = params.get("reason") or ""
    choices = params.get("availableDecisions")
    if choices is None:
        choices = ["accept", "decline"]
    negative = "decline" if "decline" in choices else "cancel" if "cancel" in choices else None
    if (params.get("kind", "command") not in ("command", "humanCommand")
            or params.get("additionalPermissions") or params.get("networkApprovalContext")
            or not command or not cwd or not params.get("threadId")
            or "accept" not in choices or not negative):
        return None
    for value in (command, cwd, reason):
        if not isinstance(value, str) or len(value) > 8192 or any(
                unicodedata.category(c) in ("Cf", "Cc") and c not in "\n\t" for c in value):
            return None
    return dict(negative=negative, command=command, cwd=cwd, reason=reason, thread=params["threadId"],
                environment=params.get("environmentId") or "Local", token=secrets.token_hex(16))


class Inbox:
    def __init__(self):
        self.waiting = set()
        self.pending = {}
        self.sent = set()
        self.last = None

    def clear(self, thread):
        self.waiting.discard(thread)
        for key in list(self.pending):
            if key[0] == thread:
                del self.pending[key]
        self.sent = {key for key in self.sent if key[0] != thread}

    def event(self, msg):
        method = msg.get("method")
        p = msg.get("params", {})
        key = (p.get("threadId"), msg.get("id"))
        if method == "serverRequest/resolved":
            self.pending.pop((key[0], p["requestId"]), None)
        elif method == "item/commandExecution/requestApproval" and key[1] is not None:
            card = review(p)
            if card and key not in self.sent:
                self.pending.setdefault(key, card)

    def decide(self, click):
        decision = click.get("decision")
        if decision not in ("accept", "decline", "cancel"):
            return
        for key, card in list(self.pending.items()):
            if (card["token"] == click.get("token") and key[0] in self.waiting
                    and decision in ("accept", card["negative"])):
                self.sent.add(key)
                del self.pending[key]
                return {"id": key[1], "result": {"decision": decision}}

    def publish(self):
        cards = [v for k, v in self.pending.items() if k[0] in self.waiting]
        count = len(cards) + len(self.waiting - {c["thread"] for c in cards})
        state = dict(count=count, cards=cards)
        if state != self.last:
            if cards and not (self.last or {}).get("cards"):
                print("Codex review ready", file=sys.stderr, flush=True)
            print(json.dumps(state), flush=True)
            self.last = state


async def watch(socket, reader):
    from websockets.asyncio.client import unix_connect
    inbox = Inbox()
    async with unix_connect(str(socket), open_timeout=3, close_timeout=1, max_size=8388608) as ws:
        async def send(data):
            await ws.send(json.dumps(data))

        serial = 0

        async def request(method, params):
            nonlocal serial
            serial += 1
            await send(dict(id=serial, method=method, params=params))
            async with asyncio.timeout(6):
                while True:
                    msg = json.loads(await ws.recv())
                    if "method" not in msg and msg.get("id") == serial:
                        return msg.get("result")
                    inbox.event(msg)

        init = await request("initialize", dict(clientInfo=dict(name="raniel_shell", version="1"),
                             capabilities=dict(experimentalApi=True, requiredHumanApproval=True)))
        if not init:
            return
        await send(dict(method="initialized", params={}))
        next_poll = 0
        click = asyncio.create_task(reader.readline())
        try:
            while True:
                if time.monotonic() >= next_poll:
                    page = await request("thread/loaded/list", {})
                    if not page:
                        return
                    loaded = set(page["data"])
                    for thread in inbox.waiting - loaded:
                        inbox.clear(thread)
                    for thread in loaded:
                        result = await request("thread/read", dict(threadId=thread, includeTurns=False))
                        flags = (result or {}).get("thread", {}).get("status", {}).get("activeFlags", [])
                        if "waitingOnApproval" in flags:
                            if thread not in inbox.waiting:
                                inbox.waiting.add(thread)
                                # Subscribe to the running thread for replay without changing policy.
                                await request("thread/resume", dict(threadId=thread, excludeTurns=True))
                        elif thread in inbox.waiting:
                            inbox.clear(thread)
                            await request("thread/unsubscribe", dict(threadId=thread))
                    next_poll = time.monotonic() + 1
                inbox.publish()
                if click.done():
                    line = click.result()
                    if not line:
                        return
                    reply = inbox.decide(json.loads(line))
                    if reply:
                        await send(reply)
                    click = asyncio.create_task(reader.readline())
                    continue
                try:
                    msg = json.loads(await asyncio.wait_for(ws.recv(), .25))
                    inbox.event(msg)
                except TimeoutError:
                    pass
        finally:
            click.cancel()


async def main():
    home = Path(os.getenv("CODEX_HOME") or Path.home() / ".codex")
    socket = home / "app-server-control/app-server-control.sock"
    reader = asyncio.StreamReader()
    await asyncio.get_running_loop().connect_read_pipe(lambda: asyncio.StreamReaderProtocol(reader), sys.stdin)
    while not reader.at_eof():
        try:
            if socket.exists() and socket.stat().st_uid == os.getuid():
                await watch(socket, reader)
        except Exception as error:
            print(type(error).__name__, file=sys.stderr, flush=True)
        print('{"count":0,"cards":[],"offline":true}', flush=True)
        await asyncio.sleep(8)


if __name__ == "__main__":
    asyncio.run(main())
