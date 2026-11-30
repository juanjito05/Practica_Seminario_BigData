-- Perfil: signos y artefactos en el texto, por idioma. Cada cifra cuenta reseñas, no apariciones.
SELECT language, count(*) AS n,
       count(*) FILTER (contains(review_body, '!')) AS n_excl_ascii,
       count(*) FILTER (contains(review_body, '！')) AS n_excl_ancha,
       count(*) FILTER (contains(review_body, '¡')) AS n_excl_apertura,
       count(*) FILTER (regexp_matches(review_body, '<[a-zA-Z/][^>]*>')) AS n_html,
       count(*) FILTER (regexp_matches(review_body, '&[a-zA-Z]+;|&#[0-9]+;')) AS n_entidad_html,
       count(*) FILTER (contains(review_body, chr(10))) AS n_salto_linea,
       count(*) FILTER (contains(review_body, chr(65533))) AS n_caracter_roto,
       count(*) FILTER (review_body <> trim(review_body)) AS n_espacios_extremos,
       count(*) FILTER (regexp_matches(review_body, '[A-Za-z]')) AS n_letra_latina,
       count(*) FILTER (regexp_matches(review_body, '[\x{4e00}-\x{9fff}]')) AS n_han,
       count(*) FILTER (regexp_matches(review_body, '[\x{3040}-\x{30ff}]')) AS n_kana,
       count(*) FILTER (contains(review_body, ' ')) AS n_con_espacio
FROM reviews
GROUP BY language
ORDER BY language;
