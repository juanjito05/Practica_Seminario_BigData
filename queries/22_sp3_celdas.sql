-- Subpregunta 3: medianas por estrella en cada celda idioma x categoría con 100+ reseñas por estrella (train).
-- estrellas_max lista todas las estrellas que empatan en la mediana mayor.
WITH niveles AS (
    SELECT language, product_category, stars, count(*) AS n, median(length(review_body)) AS mediana
    FROM reviews WHERE split = 'train' GROUP BY ALL
), celdas AS (
    SELECT *, max(mediana) OVER w AS mayor, count(*) OVER w AS n_niveles, min(n) OVER w AS n_min
    FROM niveles WINDOW w AS (PARTITION BY language, product_category)
)
SELECT language, product_category, sum(n)::BIGINT AS n, any_value(n_min) AS n_min_por_estrella,
       max(mediana) FILTER (stars = 1) AS mediana_1, max(mediana) FILTER (stars = 2) AS mediana_2,
       max(mediana) FILTER (stars = 3) AS mediana_3, max(mediana) FILTER (stars = 4) AS mediana_4,
       max(mediana) FILTER (stars = 5) AS mediana_5,
       string_agg(stars::VARCHAR, '+' ORDER BY stars) FILTER (mediana = mayor) AS estrellas_max
FROM celdas
WHERE n_niveles = 5 AND n_min >= 100
GROUP BY language, product_category
ORDER BY language, product_category;
