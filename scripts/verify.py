"""Recalcula en Python puro las subpreguntas 1 a 5 y las compara con los CSV de results/.

No usa el SQL del análisis: DuckDB solo entrega las filas. Guarda results/verificacion.csv.
También deja una muestra para revisar a mano en data/muestra_manual.csv (no se sube: lleva texto).

Uso (desde la raíz, después de reproduce.py): uv run scripts/verify.py
"""

import csv
import sys
from collections import Counter, defaultdict
from statistics import median

import duckdb

from common import DATA, DATABASE, RESULTS

LATIN = {"de", "en", "es", "fr"}


def read(name):
    with open(RESULTS / f"{name}.csv", encoding="utf-8", newline="") as file:
        return list(csv.DictReader(file))


def has_upper_word(text):
    # Corta el texto en tramos de letras sin expresiones regulares.
    word = ""
    for char in text + " ":
        if char.isalpha():
            word += char
            continue
        if len(word) >= 4 and all(letter.isupper() for letter in word):
            return True
        word = ""
    return False


def main():
    with duckdb.connect(str(DATABASE), read_only=True) as connection:
        rows = connection.execute(
            "SELECT review_id, language, stars, product_category, split, review_body FROM reviews"
        ).fetchall()
    rows.sort()  # por review_id, que es único

    train_texts = {(r[1], r[5]) for r in rows if r[4] == "train"}
    seen = defaultdict(set)
    scenarios = defaultdict(lambda: defaultdict(list))  # escenario -> (idioma, estrella) -> medidas
    cells = defaultdict(lambda: defaultdict(list))  # (idioma, categoría) -> estrella -> longitudes
    for review_id, language, stars, category, split, body in rows:
        text = (language, body)
        measure = (len(body), "!" in body or "！" in body, language in LATIN and has_upper_word(body))
        targets = []
        if split == "train":
            targets.append("1_train")
            cells[language, category][stars].append(len(body))
            names = ["2_train_sin_repetidos"]
            if not (language == "zh" and "复制走" in body):
                names.append("3_train_sin_repetidos_ni_plantilla")
        else:
            names = ["4_replica_val_test"] if text not in train_texts else []
        for name in names:
            if text not in seen[name]:
                seen[name].add(text)
                targets.append(name)
        for name in targets:
            scenarios[name][language, stars].append(measure)

    checks = Counter()
    failures = []

    def compare(block, label, saved, computed):
        checks[block] += 1
        if abs(float(saved) - float(computed)) > 0.0051:
            failures.append((block, label, saved, computed))

    for row in read("21_sp2_longitud_estrellas"):
        group = scenarios["1_train"][row["language"], int(row["stars"])]
        label = f"{row['language']}-{row['stars']}"
        compare("21_sp2_longitud_estrellas", label, row["n"], len(group))
        compare("21_sp2_longitud_estrellas", label, row["mediana"], median(m[0] for m in group))

    for row in read("25_sp5_longitud_escenarios"):
        scenario = scenarios[row["escenario"]]
        group = scenario[row["language"], int(row["stars"])]
        overall = [m[0] for key, values in scenario.items() if key[0] == row["language"] for m in values]
        label = f"{row['escenario']}-{row['language']}-{row['stars']}"
        compare("25_sp5_longitud_escenarios", label, row["n"], len(group))
        compare("25_sp5_longitud_escenarios", label, row["mediana"], median(m[0] for m in group))
        # tres decimales: se compara multiplicado por 10 para usar la misma tolerancia
        relative = median(m[0] for m in group) / median(overall)
        compare("25_sp5_longitud_escenarios", label, float(row["relativa"]) * 10, relative * 10)

    for name in ("24_sp4_signos_estrellas", "26_sp5_signos_escenarios"):
        for row in read(name):
            scenario = row.get("escenario", "1_train")
            group = scenarios[scenario][row["language"], int(row["stars"])]
            label = f"{scenario}-{row['language']}-{row['stars']}"
            count = sum(m[1] for m in group)
            compare(name, label, row["n_excl"], count)
            compare(name, label, row["pct_excl"], 100 * count / len(group))
            if row["language"] in LATIN:
                count = sum(m[2] for m in group)
                compare(name, label, row["n_mayus"], count)
                compare(name, label, row["pct_mayus"], 100 * count / len(group))

    valid = {
        key: {stars: median(lengths) for stars, lengths in levels.items()}
        for key, levels in cells.items()
        if len(levels) == 5 and min(map(len, levels.values())) >= 100
    }
    saved = {(row["language"], row["product_category"]): row for row in read("22_sp3_celdas")}
    compare("22_sp3_celdas", "celdas", len(saved), len(valid))
    if saved.keys() != valid.keys():
        failures.append(("22_sp3_celdas", "celdas distintas", sorted(saved.keys() ^ valid.keys()), ""))
    for key in saved.keys() & valid.keys():
        for stars in range(1, 6):
            compare("22_sp3_celdas", f"{key}-{stars}", saved[key][f"mediana_{stars}"], valid[key][stars])
        top = max(valid[key].values())
        winners = "+".join(str(s) for s in range(1, 6) if valid[key][s] == top)
        checks["22_sp3_celdas"] += 1
        if winners != saved[key]["estrellas_max"]:
            failures.append(("22_sp3_celdas", key, saved[key]["estrellas_max"], winners))

    for row in read("23_sp3_resumen"):
        group = [m for key, m in valid.items() if key[0] == row["language"]]
        tops = Counter()
        for medians in group:
            winners = [s for s in medians if medians[s] == max(medians.values())]
            tops[winners[0] if len(winners) == 1 else "empate"] += 1
        expected = {f"max_en_{s}": tops[s] for s in range(1, 6)}
        expected |= {
            "n_categorias": len(group),
            "n_empates": tops["empate"],
            "n_m5_menor_m1": sum(m[5] < m[1] for m in group),
            "n_m5_menor_m3": sum(m[5] < m[3] for m in group),
        }
        for column, value in expected.items():
            compare("23_sp3_resumen", f"{row['language']}-{column}", row[column], value)

    for row in read("20_sp1_reparto"):
        language = row["language"]
        total = sum(len(v) for k, levels in cells.items() if k[0] == language for v in levels.values())
        kept = [k for k in valid if k[0] == language]
        inside = sum(len(v) for k in kept for v in cells[k].values())
        compare("20_sp1_reparto", f"{language}-n", row["n"], total)
        compare("20_sp1_reparto", f"{language}-entran", row["n_categorias_entran"], len(kept))
        compare("20_sp1_reparto", f"{language}-fuera", row["n_resenas_fuera"], total - inside)

    failed = Counter(block for block, *_ in failures)
    with open(RESULTS / "verificacion.csv", "w", encoding="utf-8", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow(["resultado", "n_cifras_comprobadas", "n_no_coinciden"])
        writer.writerows((block, checks[block], failed[block]) for block in sorted(checks))
        writer.writerow(["TOTAL", sum(checks.values()), len(failures)])

    # 5 reseñas por idioma y estrella, elegidas por un orden fijo. Si ya existe no se toca:
    # puede tener una revisión manual a medias.
    if not (DATA / "muestra_manual.csv").exists():
        save_sample()

    print(f"{sum(checks.values())} cifras comprobadas, {len(failures)} no coinciden")
    for failure in failures[:20]:
        print("NO COINCIDE", *failure)
    if failures:
        sys.exit(1)


def save_sample():
    with duckdb.connect(str(DATABASE), read_only=True) as connection:
        sample = connection.execute(
            """SELECT language, stars, review_id, review_body FROM reviews WHERE split = 'train'
               QUALIFY row_number() OVER (PARTITION BY language, stars ORDER BY md5(review_id || '42')) <= 5
               ORDER BY language, stars, review_id"""
        ).fetchall()
    with open(DATA / "muestra_manual.csv", "w", encoding="utf-8-sig", newline="") as file:
        writer = csv.writer(file, delimiter=";")  # Excel en español separa por punto y coma
        writer.writerow(["language", "stars", "review_id", "caracteres", "exclamacion", "mayusculas", "correcto_si_no", "texto"])
        for language, stars, review_id, body in sample:
            upper = has_upper_word(body) if language in LATIN else ""
            # Excel interpretaría como fórmula un texto que empiece por estos signos.
            shown = "'" + body if body[0] in "=+-@" else body
            writer.writerow([language, stars, review_id, len(body), "!" in body or "！" in body, upper, "", shown])


if __name__ == "__main__":
    main()
