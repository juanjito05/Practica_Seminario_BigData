-- Subpregunta 4: % de reseñas con exclamación y con palabra de 4+ mayúsculas, por estrella (train).
-- Las mayúsculas quedan vacías en ja y zh: ahí no existen.
SELECT language, stars, count(*) AS n,
       count(*) FILTER (regexp_matches(review_body, '[!！]')) AS n_excl,
       round(100.0 * count(*) FILTER (regexp_matches(review_body, '[!！]')) / count(*), 2) AS pct_excl,
       CASE WHEN language IN ('de', 'en', 'es', 'fr') THEN count(*) FILTER (
           len(list_filter(regexp_extract_all(review_body, '\p{L}{4,}'), lambda p: regexp_full_match(p, '\p{Lu}+'))) > 0
       ) END AS n_mayus,
       CASE WHEN language IN ('de', 'en', 'es', 'fr') THEN round(100.0 * count(*) FILTER (
           len(list_filter(regexp_extract_all(review_body, '\p{L}{4,}'), lambda p: regexp_full_match(p, '\p{Lu}+'))) > 0
       ) / count(*), 2) END AS pct_mayus
FROM reviews
WHERE split = 'train'
GROUP BY language, stars
ORDER BY language, stars;
