"""Envía una edición al MCP oficial de Roblox Studio por stdio (newline JSON-RPC)."""
import json
import os
import subprocess
import sys

def send(proc, message):
    proc.stdin.write(json.dumps(message, ensure_ascii=False) + "\n")
    proc.stdin.flush()

def main():
    file_path, local_file = sys.argv[1], sys.argv[2]
    class_name = sys.argv[3] if len(sys.argv) > 3 else None
    source = open(local_file, "r", encoding="utf-8").read()
    bat = os.path.join(os.environ["LOCALAPPDATA"], "Roblox", "mcp.bat")
    proc = subprocess.Popen(["cmd.exe", "/c", bat], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, text=True, encoding="utf-8")
    send(proc, {"jsonrpc": "2.0", "id": 1, "method": "initialize",
                "params": {"protocolVersion": "2024-11-05", "capabilities": {},
                           "clientInfo": {"name": "squishy-push", "version": "0.1"}}})
    print("init", proc.stdout.readline()[:200])
    send(proc, {"jsonrpc": "2.0", "method": "notifications/initialized", "params": {}})
    arguments = {
                    "file_path": file_path,
                    "datamodel_type": "Edit",
                    "edits": [{"old_string": "", "new_string": source}],
                }
    if class_name:
        arguments["className"] = class_name
    send(proc, {"jsonrpc": "2.0", "id": 2, "method": "tools/call",
                "params": {"name": "multi_edit", "arguments": arguments}})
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
            print(json.dumps(msg, ensure_ascii=False)[:1200])
            break
    proc.terminate()

if __name__ == "__main__":
    main()
