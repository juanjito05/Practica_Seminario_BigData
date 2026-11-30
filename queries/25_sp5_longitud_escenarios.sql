-- Subpregunta 5: la medida de la subpregunta 2 en cuatro escenarios.
-- La réplica es validation + test, sin textos de train y con una reseña por texto.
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
), idioma AS (
    SELECT escenario, language, median(length(review_body)) AS mediana_idioma
    FROM escenarios GROUP BY ALL
)
SELECT e.escenario, e.language, e.stars, count(*) AS n, median(length(e.review_body)) AS mediana,
       round(median(length(e.review_body)) / any_value(i.mediana_idioma), 3) AS relativa
FROM escenarios e JOIN idioma i USING (escenario, language)
GROUP BY e.escenario, e.language, e.stars
ORDER BY e.escenario, e.language, e.stars;
