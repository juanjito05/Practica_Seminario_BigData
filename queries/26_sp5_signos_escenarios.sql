-- Subpregunta 5: las medidas de la subpregunta 4 en los mismos cuatro escenarios.
WITH train AS (
    SELECT * FROM reviews WHERE split = 'train'
), textos_train AS (
    SELECT DISTINCT language, review_body FROM train
), replica AS (
    SELECT r.* FROM reviews r ANTI JOIN textos_train t
        ON r.language = t.language AND r.review_body = t.review_body
    WHERE r.split <> 'train'
), escenarios AS (
    SELECT '1_train' AS escenario, * FROM train
    UNION ALL
    SELECT '2_train_sin_repetidos', * FROM (
        SELECT * FROM train
        QUALIFY row_number() OVER (PARTITION BY language, review_body ORDER BY review_id) = 1)
    UNION ALL
    SELECT '3_train_sin_repetidos_ni_plantilla', * FROM (
        SELECT * FROM train WHERE NOT (language = 'zh' AND contains(review_body, '复制走'))
        QUALIFY row_number() OVER (PARTITION BY language, review_body ORDER BY review_id) = 1)
    UNION ALL
    SELECT '4_replica_val_test', * FROM (
        SELECT * FROM replica
        QUALIFY row_number() OVER (PARTITION BY language, review_body ORDER BY review_id) = 1)
)
SELECT escenario, language, stars, count(*) AS n,
       count(*) FILTER (regexp_matches(review_body, '[!！]')) AS n_excl,
       round(100.0 * count(*) FILTER (regexp_matches(review_body, '[!！]')) / count(*), 2) AS pct_excl,
       CASE WHEN language IN ('de', 'en', 'es', 'fr') THEN count(*) FILTER (
           len(list_filter(regexp_extract_all(review_body, '\p{L}{4,}'), lambda p: regexp_full_match(p, '\p{Lu}+'))) > 0
       ) END AS n_mayus,
       CASE WHEN language IN ('de', 'en', 'es', 'fr') THEN round(100.0 * count(*) FILTER (
           len(list_filter(regexp_extract_all(review_body, '\p{L}{4,}'), lambda p: regexp_full_match(p, '\p{Lu}+'))) > 0
       ) / count(*), 2) END AS pct_mayus
FROM escenarios
GROUP BY escenario, language, stars
ORDER BY escenario, language, stars;
