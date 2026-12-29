"""Reemplaza el Source de un script existente vía MCP oficial (execute_luau, Edit)."""
import json
import os
import subprocess
import sys

def send(proc, message):
    proc.stdin.write(json.dumps(message, ensure_ascii=False) + "\n")
    proc.stdin.flush()

def main():
    service_path, local_file = sys.argv[1], sys.argv[2]
    source = open(local_file, "r", encoding="utf-8").read()
    service, *names = service_path.split(".")
    names_expr = "".join(f":FindFirstChild({n!r})" for n in names)
    code = (
        f"local src=[==[{source}]==]\n"
        f"local obj=game:GetService({service!r}){names_expr}\n"
        "if not obj then return 'NO_EXISTE' end\n"
        "obj.Source=src\n"
        "return 'SET '..#obj.Source"
    )
    bat = os.path.join(os.environ["LOCALAPPDATA"], "Roblox", "mcp.bat")
    proc = subprocess.Popen(["cmd.exe", "/c", bat], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, text=True, encoding="utf-8")
    send(proc, {"jsonrpc": "2.0", "id": 1, "method": "initialize",
                "params": {"protocolVersion": "2024-11-05", "capabilities": {},
                           "clientInfo": {"name": "squishy-set", "version": "0.1"}}})
    proc.stdout.readline()
    send(proc, {"jsonrpc": "2.0", "method": "notifications/initialized", "params": {}})
    send(proc, {"jsonrpc": "2.0", "id": 2, "method": "tools/call",
                "params": {"name": "execute_luau", "arguments": {
                    "code": code, "datamodel_type": "Edit",
                }}})
    line = proc.stdout.readline()
    print(line[:1000])
    proc.terminate()

if __name__ == "__main__":
    main()
