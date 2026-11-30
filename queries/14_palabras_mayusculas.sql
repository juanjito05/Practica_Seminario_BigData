-- Perfil: palabras de 4+ mayúsculas más frecuentes en los idiomas latinos. ¿Énfasis o siglas/marcas?
-- Se extraen palabras completas con \p{L} porque \b y [A-Z] en DuckDB (RE2) solo entienden ASCII.
WITH palabras AS (
    SELECT DISTINCT language, review_id, unnest(regexp_extract_all(review_body, '\p{L}{4,}')) AS palabra
    FROM reviews
    WHERE language IN ('de', 'en', 'es', 'fr')
), conteo AS (
    SELECT language, palabra, count(*) AS n_resenas,
           row_number() OVER (PARTITION BY language ORDER BY count(*) DESC, palabra) AS puesto
    FROM palabras
    WHERE regexp_full_match(palabra, '\p{Lu}+')
    GROUP BY language, palabra
)
SELECT language, puesto, palabra, n_resenas
FROM conteo
WHERE puesto <= 10
ORDER BY language, puesto;
