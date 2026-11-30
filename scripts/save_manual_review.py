"""Guarda la revisión manual de data/muestra_manual.csv en results/, sin el texto de las reseñas.

Uso (después de rellenar la columna correcto_si_no con si o no): uv run scripts/save_manual_review.py
"""

import csv
import io
import sys
from collections import Counter

from common import DATA, RESULTS


def main():
    raw = (DATA / "muestra_manual.csv").read_bytes()
    try:
        text = raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        text = raw.decode("cp1252")  # lo que guarda Excel si no se elige UTF-8
    header = text.splitlines()[0]
    rows = list(csv.DictReader(io.StringIO(text), delimiter=";" if ";" in header else ","))
    for row in rows:
        answer = row["correcto_si_no"].strip().lower().replace("í", "i")
        if answer not in ("si", "no", ""):
            sys.exit(f"Valor no válido en {row['review_id']}: usa si, no o déjalo vacío")
        row["correcto_si_no"] = answer or "sin_revisar"
    columns = ["language", "stars", "review_id", "exclamacion", "mayusculas", "correcto_si_no"]
    with open(RESULTS / "revision_manual.csv", "w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, columns, extrasaction="ignore", lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
    counts = Counter(row["correcto_si_no"] for row in rows)
    with open(RESULTS / "revision_manual_resumen.csv", "w", encoding="utf-8", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow(["respuesta", "n"])
        writer.writerows([*((key, counts[key]) for key in ("si", "no", "sin_revisar")), ("total", len(rows))])
    print(dict(counts))


if __name__ == "__main__":
    main()
