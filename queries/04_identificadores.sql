-- Perfil: entidades por idioma, y prefijo de idioma en los ids.
SELECT language, count(*) AS n,
       count(DISTINCT review_id) AS n_review_id,
       count(DISTINCT product_id) AS n_product_id,
       count(DISTINCT reviewer_id) AS n_reviewer_id,
       count(*) FILTER (NOT starts_with(review_id, language || '_')) AS n_review_id_otro_prefijo,
       count(*) FILTER (NOT starts_with(product_id, 'product_' || language || '_')) AS n_product_id_otro_prefijo
FROM reviews
GROUP BY language
ORDER BY language;
