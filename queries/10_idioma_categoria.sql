-- Perfil: tamaño de cada celda idioma x categoría, incluidas las vacías.
SELECT l.language, c.product_category, count(r.review_id) AS n
FROM (SELECT DISTINCT language FROM reviews) l
CROSS JOIN (SELECT DISTINCT product_category FROM reviews) c
LEFT JOIN reviews r ON r.language = l.language AND r.product_category = c.product_category
GROUP BY ALL
ORDER BY l.language, c.product_category;
