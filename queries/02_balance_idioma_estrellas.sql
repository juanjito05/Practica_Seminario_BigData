-- Perfil: ¿están balanceadas las estrellas en cada partición e idioma?
SELECT split, language, stars, count(*) AS n
FROM reviews
GROUP BY ALL
ORDER BY split, language, stars;
