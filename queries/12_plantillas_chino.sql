-- Perfil: reseñas que contienen «copiar» (复制) y la frase de la plantilla para ganar puntos.
SELECT language, stars, count(*) AS n,
       count(*) FILTER (contains(review_body, '复制')) AS n_copiar,
       count(*) FILTER (contains(review_body, '复制走')) AS n_copie_este_parrafo,
       count(DISTINCT review_body) FILTER (contains(review_body, '复制走')) AS n_textos_distintos_plantilla
FROM reviews
WHERE language = 'zh'
GROUP BY language, stars
ORDER BY language, stars;
