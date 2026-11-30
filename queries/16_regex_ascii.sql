-- Perfil: cuántas reseñas con palabra de 4+ mayúsculas se pierden o aparecen mal al usar \b[A-Z]{4,}\b.
WITH marcas AS (
    SELECT language, regexp_matches(review_body, '\b[A-Z]{4,}\b') AS ascii,
           len(list_filter(regexp_extract_all(review_body, '\p{L}{4,}'), lambda p: regexp_full_match(p, '\p{Lu}+'))) > 0 AS unicode
    FROM reviews
    WHERE language IN ('de', 'en', 'es', 'fr')
)
SELECT language, count(*) AS n, count(*) FILTER (ascii) AS n_ascii, count(*) FILTER (unicode) AS n_unicode,
       count(*) FILTER (unicode AND NOT ascii) AS n_solo_unicode, count(*) FILTER (ascii AND NOT unicode) AS n_solo_ascii
FROM marcas
GROUP BY language
ORDER BY language;
