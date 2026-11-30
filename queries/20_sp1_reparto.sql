-- Subpregunta 1: reparto de train por idioma y celdas que cumplen el mínimo de 100 reseñas por estrella.
WITH niveles AS (
    SELECT language, product_category, stars, count(*) AS n
    FROM reviews WHERE split = 'train' GROUP BY ALL
), celdas AS (
    SELECT language, product_category, sum(n) AS n, count(*) = 5 AND min(n) >= 100 AS entra
    FROM niveles GROUP BY ALL
), estrellas AS (
    SELECT language, stars, sum(n) AS n FROM niveles GROUP BY ALL
)
SELECT c.language, sum(c.n)::BIGINT AS n,
       (SELECT min(e.n)::BIGINT FROM estrellas e WHERE e.language = c.language) AS n_min_por_estrella,
       (SELECT max(e.n)::BIGINT FROM estrellas e WHERE e.language = c.language) AS n_max_por_estrella,
       count(*) FILTER (entra) AS n_categorias_entran,
       31 - count(*) FILTER (entra) AS n_categorias_fuera,
       coalesce(sum(c.n) FILTER (NOT entra), 0)::BIGINT AS n_resenas_fuera
FROM celdas c
GROUP BY c.language
ORDER BY c.language;
