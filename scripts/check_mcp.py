"""Arranca el servidor de .mcp.json.example y comprueba que lee y que rechaza escrituras.

Uso (desde la raíz): uv run scripts/check_mcp.py
"""

import json
import subprocess
import sys
import threading

from common import DATABASE, DATA, ROOT

EXPORT = DATA / "mcp_export_test.csv"
# (descripción, SQL, debe_funcionar)
CASES = [
    ("lee la tabla", "SELECT count(*) AS n FROM reviews", True),
    ("rechaza crear tablas", "CREATE TABLE intruso AS SELECT 1 AS x", False),
    ("rechaza borrar filas", "DELETE FROM reviews", False),
    ("rechaza modificar filas", "UPDATE reviews SET stars = 1", False),
    ("rechaza exportar ficheros", "COPY (SELECT 1) TO 'data/mcp_export_test.csv'", False),
    ("rechaza leer ficheros del disco", "SELECT * FROM read_text('README.md')", False),
    ("rechaza reactivar el acceso", "SET enable_external_access = true", False),
]


def main():
    if not DATABASE.exists():
        sys.exit("Falta la base. Ejecuta antes: uv run scripts/prepare_data.py")
    server = json.loads((ROOT / ".mcp.json.example").read_text(encoding="utf-8"))["mcpServers"]["duckdb"]
    EXPORT.unlink(missing_ok=True)
    process = subprocess.Popen(
        [server["command"], *server["args"]],
        cwd=ROOT,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True,
        encoding="utf-8",
    )
    # Si el servidor se cuelga, se corta en vez de esperar para siempre.
    timer = threading.Timer(300, process.kill)
    timer.start()
    counter = 0

    def send(message):
        process.stdin.write(json.dumps({"jsonrpc": "2.0", **message}) + "\n")
        process.stdin.flush()

    def request(method, params):
        nonlocal counter
        counter += 1
        send({"id": counter, "method": method, "params": params})
        for line in process.stdout:
            message = json.loads(line)
            if message.get("id") == counter:
                return message
        sys.exit("FALLO: el servidor MCP se cerró. Prueba el comando de .mcp.json.example en la terminal.")

    failures = 0
    try:
        request("initialize", {"protocolVersion": "2025-03-26", "capabilities": {}, "clientInfo": {"name": "check", "version": "1"}})
        send({"method": "notifications/initialized"})
        tools = [tool["name"] for tool in request("tools/list", {})["result"]["tools"]]
        print("Herramientas:", ", ".join(tools))
        for description, sql, expected in CASES:
            answer = request("tools/call", {"name": "execute_query", "arguments": {"sql": sql}})
            result = answer.get("result", {})
            text = " ".join(part.get("text", "") for part in result.get("content", [])) or str(answer.get("error"))
            try:
                worked = json.loads(text).get("success", False)
            except (json.JSONDecodeError, AttributeError):
                worked = not result.get("isError", True)
            if expected and "1260000" not in text:
                worked = False
            passed = worked == expected
            failures += not passed
            print(f"{'OK' if passed else 'FALLO'}: {description} -> {' '.join(text.split())[:150]}")
    finally:
        timer.cancel()
        process.kill()
    if EXPORT.exists():
        EXPORT.unlink()
        failures += 1
        print("FALLO: se creó un fichero de exportación")
    if failures:
        sys.exit(f"{failures} comprobaciones fallidas")
    print("MCP correcto: lee y no puede escribir")


if __name__ == "__main__":
    main()
