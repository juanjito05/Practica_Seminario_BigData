"""Ejecuta todas las consultas de queries/ y guarda results/*.csv y results/fingerprints.json.

Uso (desde la raíz):
    uv run scripts/reproduce.py            genera los resultados
    uv run scripts/reproduce.py --check    repite y compara con lo guardado, sin escribir nada
"""

import argparse
import csv
import hashlib
import io
import json
import sys

import duckdb

from common import DATABASE, RESULTS, ROOT

FINGERPRINTS = RESULTS / "fingerprints.json"


def run(connection, sql):
    result = connection.execute(sql)
    buffer = io.StringIO()
    writer = csv.writer(buffer, lineterminator="\n")
    writer.writerow([column[0] for column in result.description])
    writer.writerows(result.fetchall())
    return buffer.getvalue().encode("utf-8")


def digest(content):
    return hashlib.sha256(content).hexdigest()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    check = parser.parse_args().check
    if not DATABASE.exists():
        sys.exit("Falta la base. Ejecuta antes: uv run scripts/prepare_data.py")

    with duckdb.connect(str(DATABASE), read_only=True) as connection:
        outputs = {
            path.stem: run(connection, path.read_text(encoding="utf-8"))
            for path in sorted((ROOT / "queries").glob("*.sql"))
        }
    prints = {name: digest(content) for name, content in outputs.items()}

    if not check:
        RESULTS.mkdir(exist_ok=True)
        for name, content in outputs.items():
            (RESULTS / f"{name}.csv").write_bytes(content)
        FINGERPRINTS.write_text(json.dumps(prints, indent=2) + "\n", encoding="utf-8", newline="\n")
        print(f"OK: {len(outputs)} resultados guardados en results/")
        return

    saved = json.loads(FINGERPRINTS.read_text(encoding="utf-8")) if FINGERPRINTS.exists() else {}
    failures = [] if saved else ["no hay huellas guardadas en results/fingerprints.json"]
    for name in sorted(saved.keys() | prints.keys()):
        path = RESULTS / f"{name}.csv"
        if saved.get(name) != prints.get(name):
            failures.append(f"{name}: el resultado recalculado no coincide con la huella")
        elif not path.exists() or digest(path.read_bytes()) != saved[name]:
            failures.append(f"{name}: el CSV guardado falta o se ha modificado")
    if failures:
        sys.exit("NO REPRODUCIBLE\n" + "\n".join(failures))
    print(f"REPRODUCIBLE: {len(prints)} resultados idénticos")


if __name__ == "__main__":
    main()
