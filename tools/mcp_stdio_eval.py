"""Ejecuta un archivo .luau en el DataModel Edit de Studio vía MCP oficial (stdio)."""
import json
import os
import subprocess
import sys


def send(proc, message):
    proc.stdin.write(json.dumps(message, ensure_ascii=False) + "\n")
    proc.stdin.flush()


def main():
    local_file = sys.argv[1]
    source = open(local_file, "r", encoding="utf-8").read()
    bat = os.path.join(os.environ["LOCALAPPDATA"], "Roblox", "mcp.bat")
    proc = subprocess.Popen(
        ["cmd.exe", "/c", bat],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        encoding="utf-8",
    )
    send(
        proc,
        {
            "jsonrpc": "2.0",
            "id": 1,
            "method": "initialize",
            "params": {
                "protocolVersion": "2024-11-05",
                "capabilities": {},
                "clientInfo": {"name": "squishy-eval", "version": "0.1"},
            },
        },
    )
    proc.stdout.readline()
    send(proc, {"jsonrpc": "2.0", "method": "notifications/initialized", "params": {}})
    send(
        proc,
        {
            "jsonrpc": "2.0",
            "id": 2,
            "method": "tools/call",
            "params": {
                "name": "execute_luau",
                "arguments": {"code": source, "datamodel_type": "Edit"},
            },
        },
    )
    while True:
        line = proc.stdout.readline()
        if not line:
            break
        try:
            msg = json.loads(line)
        except Exception:
            print("non-json", line[:200])
            continue
        if msg.get("id") == 2:
            print(json.dumps(msg, ensure_ascii=False)[:4000])
            break
    proc.terminate()


if __name__ == "__main__":
    main()
