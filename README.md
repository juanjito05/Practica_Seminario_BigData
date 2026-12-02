# Tu analista de Big Data con IA

Análisis reproducible de 1.260.000 reseñas de Amazon en 6 idiomas con DuckDB y Claude Code.
Pregunta: ¿se relacionan la longitud y la forma de escribir una reseña con sus estrellas, y cambia según el idioma y la categoría?

- Pregunta y criterios: [question.md](question.md)
- Resultados: [report.md](report.md)
- Reglas para Claude: [CLAUDE.md](CLAUDE.md)

## Requisitos

- [Git](https://git-scm.com/downloads) y [uv](https://docs.astral.sh/uv/getting-started/installation/). uv descarga Python 3.12 si falta.
- Unos 2 GB libres y 4 GB de RAM disponibles.
- [Claude Code](https://code.claude.com/docs/en/setup), solo para preguntar a los datos. El análisis se repite sin él.

## Instalar

Clona el repositorio, entra en su carpeta y ejecuta todos los comandos desde ahí:

```bash
uv sync --locked
```

## Repetir el análisis

1. Descargar los datos (unos 216 MB) y comprobar su SHA-256:

```bash
uv run scripts/download_data.py
```

2. Crear la base `data/analysis.duckdb`:

```bash
uv run scripts/prepare_data.py
```

3. Repetir todas las consultas y comparar con los resultados guardados. Tiene que decir `REPRODUCIBLE`:

```bash
uv run scripts/reproduce.py --check
```

4. Recalcular en Python puro. Tiene que decir `0 no coinciden`:

```bash
uv run scripts/verify.py
```

5. Comprobar las cifras del informe:

```bash
uv run scripts/check_report.py
```

Para generar de nuevo los resultados, por ejemplo tras cambiar una consulta: `uv run scripts/reproduce.py`.

## Usar Claude Code con los datos (MCP)

1. Copia la configuración. En Windows (PowerShell):

```powershell
Copy-Item .mcp.json.example .mcp.json
```

En Mac o Linux:

```bash
cp .mcp.json.example .mcp.json
```

2. Comprueba que el servidor lee y no puede escribir:

```bash
uv run scripts/check_mcp.py
```

3. Abre Claude Code **en la raíz del repositorio** (la ruta de la base es relativa), acepta el servidor `duckdb` y compruébalo con `/mcp`:

```bash
claude
```

## Revisión manual

`verify.py` crea `data/muestra_manual.csv` con 150 reseñas. Comprueba si el texto contiene `!` o `！` (columna `exclamacion`) y alguna palabra de 4 o más letras, todas mayúsculas (columna `mayusculas`, vacía en japonés y chino). Rellena `correcto_si_no` con `si` o `no` y guarda el resultado, sin los textos:

```bash
uv run scripts/save_manual_review.py
```

Si se completa, hay que actualizar el apartado «Revisión manual» y las limitaciones de `report.md`, y repetir `check_report.py`.

## Estructura

| Ruta | Contenido |
|---|---|
| `question.md`, `report.md` | Pregunta e informe |
| `CLAUDE.md`, `.claude/skills/` | Reglas y Skills: del dataset y de método |
| `.mcp.json.example` | Servidor de DuckDB en solo lectura |
| `queries/` | Consultas SQL: 01-16 perfilado, 20-27 subpreguntas y totales |
| `scripts/` | Descarga, preparación, análisis y comprobaciones |
| `results/` | Un CSV por consulta, huellas, verificación y revisión manual |

## Problemas frecuentes

| Problema | Solución |
|---|---|
| `uv sync` falla con un error de certificados | Un antivirus o proxy inspecciona HTTPS. Usa `uv sync --locked --system-certs`. Los scripts ya usan los certificados del sistema. |
| `check_mcp.py` no arranca por certificados | Define la variable de entorno `UV_SYSTEM_CERTS=1` y repite. |
| «La base está abierta en otro programa» | Cierra Claude Code y otros programas que usen la base, y repite. |
| `reproduce.py --check` dice NO REPRODUCIBLE | Comprueba que no has cambiado `queries/` ni `results/` y que usas `uv run`. |
