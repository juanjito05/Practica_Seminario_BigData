# Pregunta de investigación

**¿Se relacionan la longitud y la forma de escribir una reseña con las estrellas que da, y cambia esa relación según el idioma y la categoría del producto?**

Es una pregunta descriptiva: busca asociaciones dentro de esta muestra, no causas ni conclusiones sobre todo Amazon.

## Datos
`srvmishra832/multilingual-amazon-reviews-6-languages`: 1.260.000 reseñas en alemán, inglés, español, francés, japonés y chino.
El análisis principal usa la partición `train` (n = 1.200.000). `validation` y `test` (n = 60.000) se reservan para comprobar si los resultados se repiten.

## Subpreguntas

| | Subpregunta | Medida |
|---|---|---|
| 1 | ¿Cómo se reparten las reseñas por idioma, estrellas y categoría, y qué comparaciones permite ese reparto? | Recuentos |
| 2 | Dentro de cada idioma, ¿cambia la longitud según las estrellas? | Mediana de caracteres de `review_body` por estrella, dividida entre la mediana del idioma |
| 3 | ¿Se mantiene el patrón de la subpregunta 2 en cada categoría? | Estrella con mayor mediana, en cada celda idioma × categoría con al menos 100 reseñas en cada estrella |
| 4 | ¿Son las exclamaciones y, en los idiomas latinos, las palabras en mayúsculas más frecuentes en 1 y 5 estrellas que en 3? | % de reseñas que las contienen, dentro de cada idioma |
| 5 | ¿Cambian las conclusiones al quitar textos repetidos o al repetir el análisis en `validation` + `test`? | Las medidas 2 y 4, recalculadas |

## Criterios fijados antes del análisis
- **Longitud:** caracteres (`length`), no palabras. Solo se compara dentro del mismo idioma.
- **Exclamación:** la reseña contiene `!` o `！`.
- **Mayúsculas:** la reseña contiene alguna palabra de 4 o más letras, todas mayúsculas. Solo de, en, es y fr.
- **Tamaño mínimo:** 100 reseñas en cada nivel de estrellas de la celda.
- **Repetidos:** se conserva una reseña por (idioma, texto): la de menor `review_id`. Del conjunto de réplica se quitan los textos presentes en `train`.

Aviso: al perfilar los datos ya se vieron los recuentos de exclamaciones por estrella (`results/11_puntuacion.csv`) y los de mayúsculas por estrella, con una expresión regular provisional. La subpregunta 4 no se responde a ciegas.
