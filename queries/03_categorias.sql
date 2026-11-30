-- Perfil: tamaño y estrellas medias por categoría. La media depende del balanceo de la muestra.
SELECT product_category, count(*) AS n, count(DISTINCT language) AS n_idiomas,
       round(sum(stars) / count(*), 3) AS media_estrellas
FROM reviews
GROUP BY product_category
ORDER BY n DESC, product_category;
