-- Subpregunta 2: longitud mediana por estrella dentro de cada idioma (train).
WITH base AS (
    SELECT language, stars, length(review_body) AS longitud FROM reviews WHERE split = 'train'
), idioma AS (
    SELECT language, median(longitud) AS mediana_idioma FROM base GROUP BY language
)
SELECT b.language, b.stars, count(*) AS n,
       quantile_cont(b.longitud, 0.25) AS p25, median(b.longitud) AS mediana,
       quantile_cont(b.longitud, 0.75) AS p75,
       any_value(i.mediana_idioma) AS mediana_idioma,
       round(median(b.longitud) / any_value(i.mediana_idioma), 3) AS relativa
FROM base b JOIN idioma i USING (language)
GROUP BY b.language, b.stars
ORDER BY b.language, b.stars;
