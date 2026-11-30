"""Ajustes compartidos. Todas las rutas son relativas a la raíz del repositorio."""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
RAW = DATA / "raw"
DATABASE = DATA / "analysis.duckdb"
RESULTS = ROOT / "results"

DATASET = "srvmishra832/multilingual-amazon-reviews-6-languages"
# Commit exacto: si el autor cambia el dataset, aquí se sigue descargando la misma versión.
REVISION = "190acc6408a383fcaed0578c105d688b720cd4f2"
# partición -> (fichero en Hugging Face, SHA-256 publicado por Hugging Face en ese commit)
FILES = {
    "train": (
        "data/train-00000-of-00001.parquet",
        "cafd9313d2146186822d606c0c288d3752a1240289aea2b2b7ea1f827d4860dc",
    ),
    "validation": (
        "data/validation-00000-of-00001.parquet",
        "e679e0e2af7e12f30249fad5618f0bf22a40669eb823e70ae0522a15ef3b9b48",
    ),
    "test": (
        "data/test-00000-of-00001.parquet",
        "6e2aeeb40e84b989d0d7544b92a60c04ec3250bb7cc4fa67f0ba804eb4186ebe",
    ),
}

# Las consolas antiguas de Windows rompen las tildes y los caracteres CJK.
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
