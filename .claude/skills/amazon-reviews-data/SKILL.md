---
name: amazon-reviews-data
description: Columnas, calidad, trampas y limitaciones de la tabla reviews (reseñas de Amazon en 6 idiomas). Úsala antes de escribir cualquier consulta sobre reseñas, estrellas, idiomas, categorías, productos o autores, o al explicar qué se puede concluir de estos datos.
---

# Dataset: reseñas de Amazon en 6 idiomas

Origen: `srvmishra832/multilingual-amazon-reviews-6-languages` (Hugging Face), commit fijado en `scripts/common.py`. Licencia no declarada: no redistribuyas los datos.
Tabla `reviews` en `data/analysis.duckdb`: 1.260.000 filas, una por reseña.

## Columnas

| Columna | Qué es | Calidad (`results/01_perfil_columnas.csv` y `09_fugas_y_cruces.csv`) |
|---|---|---|
| `review_id` | Clave única, con prefijo de idioma (`de_0203609`) | 1.260.000 distintos |
| `product_id` | Producto, con prefijo de idioma | 1.001.790 distintos |
| `reviewer_id` | Autor, con prefijo de idioma | 1.148.953 distintos |
| `stars` | Entero de 1 a 5 | Sin nulos ni valores fuera de rango |
| `review_body` | Texto libre | Sin nulos ni vacíos; 1.250.510 distintos |
| `review_title` | Título | 46 nulos |
| `language` | de, en, es, fr, ja, zh | 210.000 reseñas cada uno |
| `product_category` | Categoría | 31 valores |
| `split` | train, validation, test. La añade `prepare_data.py` | 1.200.000 / 30.000 / 30.000 |

## Trampas

Los números de la columna «Evidencia» son los ficheros de `results/` que empiezan así.

| Trampa | Evidencia | Qué hacer |
|---|---|---|
| Estrellas balanceadas | `02`: 40.000 por idioma y estrella en train; 1.000 en las otras particiones | No uses la media ni el reparto de estrellas como resultado |
| Los ids no cruzan idiomas | `09`: 0 productos y 0 autores en más de un idioma | No sigas un producto entre idiomas |
| Pocas reseñas por producto y autor | `04`: 136.918-194.104 productos distintos por idioma, de 210.000 reseñas | No hagas rankings de productos ni de autores |
| Longitud incomparable entre idiomas | `05`: mediana 37 (zh) a 157 (de) caracteres | Compara dentro del idioma |
| Casi no hay textos cortos | `05`: entre 11 y 762 reseñas por idioma tienen menos de 20 caracteres | Parece un filtro del origen, sin confirmar. No concluyas nada sobre reseñas muy cortas |
| El espacio no separa palabras en ja y zh | `15`: 42,5 y 26 caracteres por espacio | Mide en caracteres |
| Dos signos de exclamación | `08`: en ja, 22.906 con `！` y 1.100 con `!`; en zh, 35.266 y 1.336 | Usa `[!！]` |
| Pocas exclamaciones en español | `11`: 8.169 de 210.000; de, en y fr superan 33.000. Las tildes sí están | Causa desconocida. No compares entre idiomas |
| Mayúsculas que son siglas o marcas | `14`: HDMI, WLAN, AMAZON | No lo interpretes todo como énfasis |
| Textos repetidos | `06`: sobran 4.023 filas en zh y 220 en ja | Repite el análisis sin ellos |
| Plantilla para ganar puntos en chino | `12`: 884 reseñas con «复制走», 444 de ellas con 5 estrellas | Repite sin repetidos y menciónalo. Quitar textos idénticos no quita las variantes |
| Textos en varias particiones | `09`: 581 | Quítalos de la réplica |
| Categorías ausentes o mínimas | `10`: 4 celdas vacías y 6 con menos de 30, de 186 | Mínimo de 100 por estrella |

## Qué NO se puede concluir
- Nada sobre la nota media, la satisfacción o el volumen real de Amazon.
- Nada sobre países: hay idioma, no país.
- Nada en el tiempo: no hay fecha.
- Nada causal: las estrellas y el texto los elige la misma persona a la vez.
