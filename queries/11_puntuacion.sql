-- Perfil: ¿se ha limpiado la puntuación en algún idioma? Cada cifra cuenta reseñas, no apariciones.
SELECT language, stars, count(*) AS n,
       count(*) FILTER (regexp_matches(review_body, '[!！]')) AS n_excl,
       count(*) FILTER (regexp_matches(review_body, '[!！]{2,}')) AS n_excl_seguidas,
       count(*) FILTER (regexp_matches(review_title, '[!！]')) AS n_excl_titulo,
       count(*) FILTER (regexp_matches(review_body, '[?？]')) AS n_interrogacion,
       count(*) FILTER (contains(review_body, '¿')) AS n_interr_apertura,
       count(*) FILTER (regexp_matches(review_body, '[.。]')) AS n_punto,
       count(*) FILTER (regexp_matches(review_body, '[,，、]')) AS n_coma,
       count(*) FILTER (regexp_matches(review_body, '[áéíóúñÁÉÍÓÚÑ]')) AS n_tilde_o_enie
FROM reviews
GROUP BY language, stars
ORDER BY language, stars;
