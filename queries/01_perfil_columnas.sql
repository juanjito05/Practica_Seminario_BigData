-- Perfil: nulos, vacíos y valores distintos de cada columna.
SELECT 'review_id' AS columna, count(*) AS n, count(*) FILTER (review_id IS NULL) AS n_null,
       count(*) FILTER (trim(review_id::VARCHAR) = '') AS n_vacio, count(DISTINCT review_id) AS n_distintos
FROM reviews
UNION ALL
SELECT 'product_id' AS columna, count(*) AS n, count(*) FILTER (product_id IS NULL) AS n_null,
       count(*) FILTER (trim(product_id::VARCHAR) = '') AS n_vacio, count(DISTINCT product_id) AS n_distintos
FROM reviews
UNION ALL
SELECT 'reviewer_id' AS columna, count(*) AS n, count(*) FILTER (reviewer_id IS NULL) AS n_null,
       count(*) FILTER (trim(reviewer_id::VARCHAR) = '') AS n_vacio, count(DISTINCT reviewer_id) AS n_distintos
FROM reviews
UNION ALL
SELECT 'stars' AS columna, count(*) AS n, count(*) FILTER (stars IS NULL) AS n_null,
       count(*) FILTER (trim(stars::VARCHAR) = '') AS n_vacio, count(DISTINCT stars) AS n_distintos
FROM reviews
UNION ALL
SELECT 'review_body' AS columna, count(*) AS n, count(*) FILTER (review_body IS NULL) AS n_null,
       count(*) FILTER (trim(review_body::VARCHAR) = '') AS n_vacio, count(DISTINCT review_body) AS n_distintos
FROM reviews
UNION ALL
SELECT 'review_title' AS columna, count(*) AS n, count(*) FILTER (review_title IS NULL) AS n_null,
       count(*) FILTER (trim(review_title::VARCHAR) = '') AS n_vacio, count(DISTINCT review_title) AS n_distintos
FROM reviews
UNION ALL
SELECT 'language' AS columna, count(*) AS n, count(*) FILTER (language IS NULL) AS n_null,
       count(*) FILTER (trim(language::VARCHAR) = '') AS n_vacio, count(DISTINCT language) AS n_distintos
FROM reviews
UNION ALL
SELECT 'product_category' AS columna, count(*) AS n, count(*) FILTER (product_category IS NULL) AS n_null,
       count(*) FILTER (trim(product_category::VARCHAR) = '') AS n_vacio, count(DISTINCT product_category) AS n_distintos
FROM reviews
UNION ALL
SELECT 'split' AS columna, count(*) AS n, count(*) FILTER (split IS NULL) AS n_null,
       count(*) FILTER (trim(split::VARCHAR) = '') AS n_vacio, count(DISTINCT split) AS n_distintos
FROM reviews
ORDER BY columna;
