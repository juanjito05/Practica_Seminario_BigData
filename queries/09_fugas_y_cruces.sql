-- Perfil: comprobaciones globales de una cifra.
SELECT 'review_id repetidos' AS comprobacion, count(*) AS n
FROM (SELECT review_id FROM reviews GROUP BY 1 HAVING count(*) > 1)
UNION ALL
SELECT 'product_id en más de un idioma', count(*)
FROM (SELECT product_id FROM reviews GROUP BY 1 HAVING count(DISTINCT language) > 1)
UNION ALL
SELECT 'product_id en más de una categoría', count(*)
FROM (SELECT product_id FROM reviews GROUP BY 1 HAVING count(DISTINCT product_category) > 1)
UNION ALL
SELECT 'reviewer_id en más de un idioma', count(*)
FROM (SELECT reviewer_id FROM reviews GROUP BY 1 HAVING count(DISTINCT language) > 1)
UNION ALL
SELECT 'textos (idioma+texto) en más de una partición', count(*)
FROM (SELECT language, review_body FROM reviews GROUP BY ALL HAVING count(DISTINCT split) > 1)
UNION ALL
SELECT 'estrellas fuera de 1-5 o nulas', count(*)
FROM reviews WHERE stars IS NULL OR stars NOT BETWEEN 1 AND 5
ORDER BY comprobacion;
