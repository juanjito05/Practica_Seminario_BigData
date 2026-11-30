-- Totales que cita el informe: filas por partición, celdas, reseñas fuera, réplica y patrones por categoría.
WITH niveles AS (
    SELECT language, product_category, stars, count(*) AS n
    FROM reviews WHERE split = 'train' GROUP BY ALL
), celdas AS (
    SELECT language, product_category, sum(n) AS n, count(*) = 5 AND min(n) >= 100 AS entra
    FROM niveles GROUP BY ALL
), posibles AS (
    SELECT l.language, c.product_category, count(r.review_id) AS n
    FROM (SELECT DISTINCT language FROM reviews) l
    CROSS JOIN (SELECT DISTINCT product_category FROM reviews) c
    LEFT JOIN reviews r ON r.language = l.language AND r.product_category = c.product_category
    GROUP BY ALL
), textos_train AS (
    SELECT DISTINCT language, review_body FROM reviews WHERE split = 'train'
), replica AS (
    SELECT DISTINCT r.language, r.review_body FROM reviews r ANTI JOIN textos_train t
        ON r.language = t.language AND r.review_body = t.review_body
    WHERE r.split <> 'train'
)
SELECT 'celdas idioma x categoría posibles' AS total, count(*) AS n FROM posibles
UNION ALL SELECT 'celdas vacías (todas las particiones)', count(*) FROM posibles WHERE n = 0
UNION ALL SELECT 'celdas con 1 a 29 reseñas (todas las particiones)', count(*) FROM posibles WHERE n BETWEEN 1 AND 29
UNION ALL SELECT 'celdas que entran (train, 100+ por estrella)', count(*) FROM celdas WHERE entra
UNION ALL SELECT 'celdas que no entran, incluidas las vacías',
    (SELECT count(*) FROM posibles) - (SELECT count(*) FROM celdas WHERE entra)
UNION ALL SELECT 'reseñas de train en celdas que no entran', sum(n)::BIGINT FROM celdas WHERE NOT entra
UNION ALL SELECT 'reseñas de train', count(*) FROM reviews WHERE split = 'train'
UNION ALL SELECT 'reseñas de validation', count(*) FROM reviews WHERE split = 'validation'
UNION ALL SELECT 'reseñas de test', count(*) FROM reviews WHERE split = 'test'
UNION ALL SELECT 'reseñas de validation y test', count(*) FROM reviews WHERE split <> 'train'
UNION ALL SELECT 'reseñas en todas las particiones', count(*) FROM reviews
UNION ALL SELECT 'textos distintos de train (idioma+texto)', count(*) FROM textos_train
UNION ALL SELECT 'réplica: textos distintos que no están en train', count(*) FROM replica
UNION ALL SELECT 'reseñas chinas con la plantilla de puntos (todas las particiones)', count(*)
    FROM reviews WHERE language = 'zh' AND contains(review_body, '复制走')
UNION ALL SELECT 'reseñas en español con exclamación (todas las particiones)', count(*)
    FROM reviews WHERE language = 'es' AND regexp_matches(review_body, '[!！]')
ORDER BY total;
