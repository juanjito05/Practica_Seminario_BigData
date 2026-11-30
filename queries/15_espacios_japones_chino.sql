-- Perfil: en ja y zh, ¿los espacios separan palabras? Caracteres por espacio en las reseñas que los tienen.
SELECT language, count(*) AS n,
       count(*) FILTER (contains(review_body, ' ')) AS n_con_espacio,
       round(median(length(review_body) / (length(review_body) - length(replace(review_body, ' ', ''))))
           FILTER (contains(review_body, ' ')), 1) AS mediana_caracteres_por_espacio
FROM reviews
GROUP BY language
ORDER BY language;
