-- Perfil: longitud del texto en caracteres, por idioma.
SELECT language, count(review_body) AS n, min(length(review_body)) AS minimo,
       quantile_cont(length(review_body), 0.01) AS p01,
       quantile_cont(length(review_body), 0.25) AS p25,
       median(length(review_body)) AS mediana,
       quantile_cont(length(review_body), 0.75) AS p75,
       quantile_cont(length(review_body), 0.99) AS p99,
       max(length(review_body)) AS maximo,
       count(*) FILTER (length(review_body) < 20) AS n_menos_20
FROM reviews
GROUP BY language
ORDER BY language;
