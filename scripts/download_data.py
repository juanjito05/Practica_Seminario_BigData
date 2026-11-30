"""Descarga el dataset en data/raw/ y comprueba el SHA-256 de cada fichero.

Uso (desde la raíz): uv run scripts/download_data.py
"""

import hashlib
import os
import sys

# Certificados del sistema: funciona también con antivirus que inspeccionan HTTPS.
import truststore

truststore.inject_into_ssl()
os.environ.setdefault("HF_HUB_DISABLE_SYMLINKS_WARNING", "1")
# Xet usa su propio cliente de red y no lee los certificados del sistema.
os.environ.setdefault("HF_HUB_DISABLE_XET", "1")

from huggingface_hub import hf_hub_download  # noqa: E402

from common import DATASET, FILES, RAW, REVISION  # noqa: E402


def sha256(path):
    with open(path, "rb") as file:
        return hashlib.file_digest(file, "sha256").hexdigest()


def main():
    for split, (name, expected) in FILES.items():
        path = hf_hub_download(
            DATASET, name, repo_type="dataset", revision=REVISION, local_dir=RAW
        )
        if sha256(path) != expected:
            sys.exit(f"FALLO: {name} no coincide con el SHA-256 esperado. Bórralo y repite.")
        print(f"OK {split}: {name}")


if __name__ == "__main__":
    main()
