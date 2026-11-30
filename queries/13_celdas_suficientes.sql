-- Perfil: en train, celdas idioma x categoría por su nivel de estrellas con menos reseñas.
WITH celdas AS (
    SELECT language, product_category, count(*) AS n, count(DISTINCT stars) AS niveles
    FROM reviews WHERE split = 'train' GROUP BY ALL
), por_estrella AS (
    SELECT language, product_category, stars, count(*) AS n
    FROM reviews WHERE split = 'train' GROUP BY ALL
), minimos AS (
    SELECT c.language, c.product_category, c.n,
           CASE WHEN c.niveles = 5 THEN min(e.n) ELSE 0 END AS n_minimo_por_estrella
    FROM celdas c JOIN por_estrella e USING (language, product_category)
    GROUP BY c.language, c.product_category, c.n, c.niveles
)
SELECT language, count(*) AS n_categorias_presentes,
       count(*) FILTER (n_minimo_por_estrella >= 30) AS n_categorias_min_30,
       count(*) FILTER (n_minimo_por_estrella >= 100) AS n_categorias_min_100,
       sum(n) AS n_resenas,
       sum(n) FILTER (n_minimo_por_estrella >= 100) AS n_resenas_min_100
FROM minimos
GROUP BY language
ORDER BY language;
