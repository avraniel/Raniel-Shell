"""Integration check with an isolated fake daemon. No real command is executed."""
import asyncio
import json
import os
from pathlib import Path
import tempfile

from websockets.asyncio.server import unix_serve


async def run():
    received = asyncio.get_running_loop().create_future()

    async def server(ws):
        async for raw in ws:
            msg = json.loads(raw)
            method = msg.get("method")
            if not method:
                received.set_result(msg)
                return
            if method == "initialized":
                continue
            result = {"ok": True}
            if method == "thread/loaded/list":
                result = {"data": ["example"]}
            if method == "thread/read":
                result = {"thread": {"status": {"activeFlags": ["waitingOnApproval"]}}}
            if method == "thread/resume":
                await ws.send(json.dumps(dict(id=891, method="item/commandExecution/requestApproval",
                                              params=dict(threadId="example", cwd="/tmp", command="pwd"))))
            await ws.send(json.dumps(dict(id=msg["id"], result=result)))

    with tempfile.TemporaryDirectory() as home:
        folder = Path(home) / "app-server-control"
        folder.mkdir(mode=0o700)
        async with unix_serve(server, str(folder / "app-server-control.sock")):
            script = Path(__file__).resolve().parents[1] / "modules/frame/codex_approvals.py"
            proc = await asyncio.create_subprocess_exec(
                "python3", "-B", str(script), env=dict(os.environ, CODEX_HOME=home),
                stdin=asyncio.subprocess.PIPE, stdout=asyncio.subprocess.PIPE)
            try:
                data = json.loads(await asyncio.wait_for(proc.stdout.readline(), 4))
                assert data["count"] == 1 and not received.done()
                click = dict(token=data["cards"][0]["token"], decision="accept")
                proc.stdin.write((json.dumps(click) + "\n").encode())
                assert await asyncio.wait_for(received, 3) == dict(id=891, result={"decision": "accept"})
                print("Isolated approval replay and one-time reply passed")
            finally:
                proc.terminate()
                await proc.wait()


if __name__ == "__main__":
    asyncio.run(run())
