-- Perfil: los 20 textos más repetidos (solo los 40 primeros caracteres) y si sus estrellas varían.
SELECT language, left(review_body, 40) AS inicio_texto, count(*) AS n, min(stars) AS min_estrellas, max(stars) AS max_estrellas
FROM reviews
GROUP BY language, review_body
ORDER BY n DESC, language, review_body
LIMIT 20;
