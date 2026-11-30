-- Perfil: filas sobrantes si se deja una por texto / por texto+título+estrellas / por autor+producto.
SELECT language, count(*) AS n,
       count(*) - count(DISTINCT review_body) AS n_texto_repetido,
       count(*) - count(DISTINCT (review_body, review_title, stars)) AS n_texto_titulo_estrellas_repetido,
       count(*) - count(DISTINCT (reviewer_id, product_id)) AS n_autor_producto_repetido
FROM reviews
GROUP BY language
ORDER BY language;
