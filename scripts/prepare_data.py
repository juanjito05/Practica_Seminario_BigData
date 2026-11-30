"""Crea data/analysis.duckdb con la tabla `reviews` (las tres particiones, sin borrar ni cambiar filas).

Uso (desde la raíz): uv run scripts/prepare_data.py
"""

import sys

import duckdb

from common import DATABASE, FILES, RAW

EXPECTED = {"train": 1_200_000, "validation": 30_000, "test": 30_000}


def main():
    missing = [name for name, _ in FILES.values() if not (RAW / name).exists()]
    if missing:
        sys.exit("Faltan datos. Ejecuta antes: uv run scripts/download_data.py")

    # Se construye aparte y se sustituye al final: un fallo a medias no deja una base rota.
    temporary = DATABASE.with_suffix(".tmp")
    temporary.unlink(missing_ok=True)
    with duckdb.connect(str(temporary)) as connection:
        parts = " UNION ALL ".join(
            f"SELECT *, '{split}' AS split FROM '{(RAW / name).as_posix()}'"
            for split, (name, _) in FILES.items()
        )
        connection.execute(f"CREATE TABLE reviews AS {parts}")
        counts = dict(
            connection.execute("SELECT split, count(*) FROM reviews GROUP BY split").fetchall()
        )
    if counts != EXPECTED:
        temporary.unlink()
        sys.exit(f"FALLO: filas por partición {counts}, se esperaban {EXPECTED}")
    try:
        temporary.replace(DATABASE)
    except PermissionError:
        sys.exit("La base está abierta en otro programa (¿Claude con el MCP?). Ciérralo y repite.")
    print(f"OK: {sum(counts.values())} filas en la tabla reviews {counts}")


if __name__ == "__main__":
    main()
