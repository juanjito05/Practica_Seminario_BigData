"""Comprueba que las cifras de report.md salen de results/.

1. Cada sección (## o ###) solo puede usar cifras de los CSV que cita con `nombre`. Las que no
   citan ninguno pueden usar cualquiera.
2. Las tablas de las subpreguntas 1 a 4 se comparan celda a celda con su CSV.

Ignora el texto entre comillas invertidas, los bloques de código y los enteros menores de 32
fuera de esas tablas (estrellas, categorías, numeración). No entiende las frases: hay que leerlas.

Uso (desde la raíz): uv run scripts/check_report.py
"""

import csv
import re
import sys
from decimal import ROUND_HALF_EVEN, ROUND_HALF_UP, Decimal, InvalidOperation

from common import RESULTS, ROOT

NUMBER = re.compile(r"(?<![\w.,])\d{1,3}(?:\.\d{3})+(?:,\d+)?(?![\w])|(?<![\w.,])\d+(?:,\d+)?(?![\w])")


def read(name):
    with open(RESULTS / f"{name}.csv", encoding="utf-8", newline="") as file:
        return list(csv.reader(file))


def records(name):
    header, *rows = read(name)
    return [dict(zip(header, row)) for row in rows]


def pools(names):
    values = set()
    for name in names:
        for row in read(name):
            for cell in row:
                try:
                    number = Decimal(cell)
                except InvalidOperation:
                    continue
                if number.is_finite():
                    values.add(number)
    rounded = {
        places: {v.quantize(Decimal(1).scaleb(-places), mode) for v in values for mode in (ROUND_HALF_UP, ROUND_HALF_EVEN)}
        for places in (1, 2, 3)
    }
    return values, rounded


def check_numbers(text, every):
    checked, problems = 0, []
    sections = re.split(r"(?m)^(?=#{2,3} )", re.sub(r"```.*?```", lambda m: "\n" * m.group().count("\n"), text, flags=re.S))
    line_number = 0
    for section in sections:
        quoted = re.findall(r"`(?:results/)?([^`\n]*?)(?:\.csv)?`", section)
        cited = [name for name in every if name in quoted]
        values, rounded = pools(cited or every)
        for line in section.splitlines():
            line_number += 1
            for match in NUMBER.finditer(re.sub(r"`[^`\n]*`", "", line)):
                token = match.group()
                number = Decimal(token.replace(".", "").replace(",", "."))
                if "," not in token and number < 32:
                    continue
                checked += 1
                places = len(token.split(",")[1]) if "," in token else 0
                if number not in (values if places == 0 else rounded.get(places, values)):
                    problems.append(f"línea {line_number}: {token} no está en {', '.join(cited) or 'results/'}")
    return checked, problems


def tables(text):
    """Filas de datos de cada tabla, como listas de celdas sin negritas, indexadas por su cabecera."""
    found = {}
    for block in re.findall(r"(?m)^\|.*(?:\n\|.*)+", text):
        rows = [[cell.strip().replace("*", "") for cell in line.strip("|").split("|")] for line in block.splitlines()]
        found[rows[0][0], len(rows[0])] = rows[2:]
    return found


def check_tables(text):
    thousands = lambda n: f"{int(n):,}".replace(",", ".")
    integer = lambda x: str(int(float(x)))
    comma = lambda x, places: f"{Decimal(x):.{places}f}".replace(".", ",")
    languages = ("de", "en", "es", "fr", "ja", "zh")
    expected = {("Idioma", 5): [], ("Idioma", 7): [], ("Idioma", 8): [], ("Exclamaciones", 6): [], ("Mayúsculas", 6): []}
    for row in records("20_sp1_reparto"):
        expected["Idioma", 5].append([row["language"], thousands(row["n"]), row["n_categorias_entran"],
                                      row["n_categorias_fuera"], row["n_resenas_fuera"]])
    lengths = records("21_sp2_longitud_estrellas")
    signs = records("24_sp4_signos_estrellas")
    for language in languages:
        group = [row for row in lengths if row["language"] == language]
        expected["Idioma", 7].append([language, integer(group[0]["mediana_idioma"])]
                                     + [f"{integer(r['mediana'])} ({comma(r['relativa'], 3)})" for r in group])
        group = [row for row in signs if row["language"] == language]
        expected["Exclamaciones", 6].append([language] + [comma(r["pct_excl"], 2) for r in group])
        if group[0]["pct_mayus"]:
            expected["Mayúsculas", 6].append([language] + [comma(r["pct_mayus"], 2) for r in group])
    for row in records("23_sp3_resumen"):
        expected["Idioma", 8].append([row["language"], row["n_categorias"]]
                                     + [row[f"max_en_{s}"] for s in range(1, 6)] + [row["n_empates"]])
    found, checked, problems = tables(text), 0, []
    for key, rows in expected.items():
        for index, row in enumerate(rows):
            actual = found.get(key, [])[index : index + 1]
            checked += len(row) - 1
            if actual != [row]:
                problems.append(f"tabla {key[0]} ({key[1]} columnas): dice {actual}, debería decir {row}")
        if len(found.get(key, [])) != len(rows):
            problems.append(f"tabla {key[0]} ({key[1]} columnas): número de filas distinto")
    return checked, problems


def main():
    text = (ROOT / "report.md").read_text(encoding="utf-8")
    every = sorted(path.stem for path in RESULTS.glob("*.csv"))
    numbers, problems = check_numbers(text, every)
    cells, table_problems = check_tables(text)
    problems += table_problems
    for problem in problems:
        print("FALLO:", problem)
    if problems:
        sys.exit(f"{len(problems)} problemas")
    print(f"OK: {numbers} cifras con respaldo y {cells} celdas de tabla idénticas a results/")


if __name__ == "__main__":
    main()
