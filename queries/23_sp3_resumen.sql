-- Subpregunta 3: en cuántas categorías de cada idioma la mediana mayor está en cada estrella,
-- y en cuántas la mediana de 5 estrellas es menor que la de 1 y que la de 3 (train, celdas con 100+ por estrella).
WITH niveles AS (
    SELECT language, product_category, stars, count(*) AS n, median(length(review_body)) AS mediana
    FROM reviews WHERE split = 'train' GROUP BY ALL
), celdas AS (
    SELECT language, product_category,
           max(mediana) FILTER (stars = 1) AS m1, max(mediana) FILTER (stars = 2) AS m2,
           max(mediana) FILTER (stars = 3) AS m3, max(mediana) FILTER (stars = 4) AS m4,
           max(mediana) FILTER (stars = 5) AS m5
    FROM niveles GROUP BY ALL HAVING count(*) = 5 AND min(n) >= 100
), maximos AS (
    SELECT *, greatest(m1, m2, m3, m4, m5) AS mayor,
           (m1 = mayor)::INT + (m2 = mayor)::INT + (m3 = mayor)::INT + (m4 = mayor)::INT + (m5 = mayor)::INT AS n_empatan
    FROM celdas
)
SELECT language, count(*) AS n_categorias,
       count(*) FILTER (n_empatan = 1 AND m1 = mayor) AS max_en_1,
       count(*) FILTER (n_empatan = 1 AND m2 = mayor) AS max_en_2,
       count(*) FILTER (n_empatan = 1 AND m3 = mayor) AS max_en_3,
       count(*) FILTER (n_empatan = 1 AND m4 = mayor) AS max_en_4,
       count(*) FILTER (n_empatan = 1 AND m5 = mayor) AS max_en_5,
       count(*) FILTER (n_empatan > 1) AS n_empates,
       count(*) FILTER (m5 < m1) AS n_m5_menor_m1,
       count(*) FILTER (m5 < m3) AS n_m5_menor_m3
FROM maximos
GROUP BY language
ORDER BY language;
