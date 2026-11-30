---
name: comparar-por-estrellas
description: Método para comparar una medida del texto (longitud, exclamaciones, mayúsculas) entre niveles de estrellas, por idioma y categoría, sin mezclar grupos ni sobreinterpretar. Úsala al calcular medianas o porcentajes por estrella, buscar patrones por idioma o categoría, o comprobar si un resultado es robusto.
---

# Comparar grupos por estrellas

## Pasos
1. **Define la medida** tal como está en `question.md`. Si falta, acuérdala con el usuario antes de ver resultados.
2. **Filtra** `split = 'train'` y agrupa siempre por `language` como mínimo. Nunca agregues idiomas.
3. **Calcula con n:** la mediana para longitudes (la cola es muy larga: en alemán, mediana 157 y máximo 3.869, `05_longitudes`) y el % de reseñas para presencia de signos. Pon `count(*)` en la misma fila.
4. **Relativiza:** divide la mediana de cada estrella entre la mediana de su idioma. Así se compara la forma del patrón entre idiomas, no el nivel.
5. **Descarta celdas pequeñas:** con categoría, exige 100 reseñas en las 5 estrellas. Informa de cuántas celdas entran y cuántas no.
6. **Mira el tamaño de la diferencia.** Con 40.000 reseñas por grupo, diferencias mínimas salen «significativas»: no uses valores p como argumento. Da la diferencia en caracteres o en puntos porcentuales.
7. **Comprueba la robustez:** (a) sin textos repetidos, (b) en `validation` + `test` sin textos de `train`. Si la conclusión cambia, dilo.

## Plantilla: mediana por estrella relativa al idioma
```sql
WITH base AS (
    SELECT language, stars, length(review_body) AS longitud
    FROM reviews WHERE split = 'train'
), idioma AS (
    SELECT language, median(longitud) AS mediana_idioma FROM base GROUP BY language
)
SELECT b.language, b.stars, count(*) AS n, median(b.longitud) AS mediana,
       round(median(b.longitud) / any_value(i.mediana_idioma), 3) AS relativa
FROM base b JOIN idioma i USING (language)
GROUP BY b.language, b.stars
ORDER BY b.language, b.stars;
```

## Plantilla: una reseña por texto
```sql
SELECT * FROM reviews WHERE split = 'train'
QUALIFY row_number() OVER (PARTITION BY language, review_body ORDER BY review_id) = 1
```

## Plantilla: palabra de 4+ mayúsculas (solo de, en, es, fr)
```sql
len(list_filter(regexp_extract_all(review_body, '\p{L}{4,}'),
                lambda p: regexp_full_match(p, '\p{Lu}+'))) > 0
```

## Errores frecuentes
- Ordenar categorías mezclando idiomas: el resultado refleja qué idiomas pesan más.
- Decir «las reseñas de 1 estrella son más largas» con una sola medida global.
- Decidir el mínimo de n después de ver qué celdas molestan.
- Comparar el % de exclamaciones entre español y otro idioma.
- Comparar 1 y 5 estrellas sin mirar 2, 3 y 4: el patrón puede subir y bajar.

## Antes de dar un resultado
- ¿Suman las n el total filtrado? En `train`, 40.000 por idioma y estrella.
- ¿Está guardado en `queries/` y `results/`?
- ¿Has recalculado alguna cifra por otro camino (Python sobre una muestra, otra consulta)?
- ¿Qué parte no se ha podido comprobar?
