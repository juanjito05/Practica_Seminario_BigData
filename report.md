# Informe: longitud y estilo de las reseñas de Amazon según las estrellas

Cada cifra sale de `results/`; junto a cada tabla se indica el fichero. `scripts/check_report.py` lo comprueba.

## 1. Pregunta y respuesta corta

**¿Se relacionan la longitud y la forma de escribir una reseña con las estrellas que da, y cambia esa relación según el idioma y la categoría del producto?**

En esta muestra, sí. Las exclamaciones son más frecuentes en 1 y 5 estrellas que en 3 en los seis idiomas (n = 40.000 por idioma y estrella). Las reseñas más largas son las de 2 estrellas en alemán, inglés, español, francés y japonés, y las de 1 estrella en chino. El patrón de longitud se repite en la mayoría de categorías en todos los idiomas salvo en japonés. Las palabras en mayúsculas son más frecuentes en 1 estrella, pero no en 5.

## 2. Datos

- **Origen:** `srvmishra832/multilingual-amazon-reviews-6-languages` (Hugging Face), con el commit y el `SHA-256` de cada fichero fijados en `scripts/common.py`.
- **Licencia:** no declarada por el autor. Por eso el repositorio no incluye los datos, y en `results/07_textos_mas_repetidos.csv` los textos están recortados.
- **Filas:** 1.260.000 reseñas: 1.200.000 de train, 30.000 de validation y 30.000 de test (`27_totales`). No se borró ni se cambió ninguna.
- **Uso:** el análisis principal usa train (n = 1.200.000). La réplica usa validation y test (n = 60.000): tras quitar los textos que ya están en train y dejar una reseña por texto, quedan 59.350 (`27_totales`).
- **Nulos:** `review_body`, `stars`, `language` y `product_category` no tienen. `review_title` tiene 46 de 1.260.000 y no se usa en las respuestas (`01_perfil_columnas`).

## 3. Método

Los criterios están en `question.md`. Las consultas 01 a 16 perfilan los datos y las 20 a 27 responden a las subpreguntas. Lo esencial:
- La longitud se mide en caracteres y se compara solo dentro de cada idioma.
- Una exclamación es `!` o `！`. Una palabra en mayúsculas tiene 4 o más letras, todas mayúsculas, y se mide solo en de, en, es y fr.
- Con categorías, se exigen 100 reseñas en cada nivel de estrellas.
- No se usan valores p: con 40.000 reseñas por grupo, diferencias mínimas saldrían «significativas». Se da el tamaño de la diferencia.

## 4. Resultados

### Subpregunta 1. ¿Cómo se reparten las reseñas y qué permite comparar?

Train tiene 40.000 reseñas por idioma y estrella, sin excepción. Es un reparto balanceado, así que **no se puede usar para hablar de notas medias ni para comparar idiomas en satisfacción**. De 186 celdas idioma × categoría entran 171. Las 15 restantes, incluidas las vacías, suman 1.050 de 1.200.000 reseñas (`20_sp1_reparto`, `27_totales`).

| Idioma | n | Categorías que entran | Categorías fuera | Reseñas fuera |
|---|---|---|---|---|
| de | 200.000 | 31 | 0 | 0 |
| en | 200.000 | 30 | 1 | 75 |
| es | 200.000 | 30 | 1 | 0 |
| fr | 200.000 | 30 | 1 | 0 |
| ja | 200.000 | 27 | 4 | 29 |
| zh | 200.000 | 23 | 8 | 946 |

### Subpregunta 2. ¿Cambia la longitud según las estrellas?

Mediana de caracteres por estrella y, entre paréntesis, dividida entre la mediana del idioma. Train, n = 40.000 en cada celda (`21_sp2_longitud_estrellas`). La mediana de cada idioma es sobre n = 200.000 (`20_sp1_reparto`).

| Idioma | Mediana del idioma | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| de | 157 | 153 (0,975) | **182 (1,159)** | 167 (1,064) | 153 (0,975) | 137 (0,873) |
| en | 125 | 123 (0,984) | **140 (1,120)** | 132 (1,056) | 129 (1,032) | 105 (0,840) |
| es | 120 | 121 (1,008) | **131 (1,092)** | 123 (1,025) | 116 (0,967) | 110 (0,917) |
| fr | 126 | 125 (0,992) | **139 (1,103)** | 133 (1,056) | 121 (0,960) | 116 (0,921) |
| ja | 73 | 68 (0,932) | **77 (1,055)** | 71 (0,973) | 73 (1,000) | 74 (1,014) |
| zh | 37 | **42 (1,135)** | 39 (1,054) | 37 (1,000) | 35 (0,946) | 33 (0,892) |

- En los cuatro idiomas europeos el máximo está en 2 estrellas y el mínimo en 5.
- En chino la longitud baja de 1 a 5 estrellas sin excepción.
- En japonés el máximo también está en 2, pero el mínimo está en 1 y las diferencias son las menores.

### Subpregunta 3. ¿Se mantiene en cada categoría?

Número de categorías cuya mediana mayor está en cada estrella. Train, celdas con 100 o más reseñas por estrella (`23_sp3_resumen`; las medianas y la n de cada celda están en `22_sp3_celdas`).

| Idioma | n (categorías) | Máx. en 1 | en 2 | en 3 | en 4 | en 5 | Empates |
|---|---|---|---|---|---|---|---|
| de | 31 | 0 | **29** | 2 | 0 | 0 | 0 |
| en | 30 | 2 | **22** | 2 | 2 | 0 | 2 |
| es | 30 | 2 | **26** | 2 | 0 | 0 | 0 |
| fr | 30 | 0 | **25** | 3 | 0 | 1 | 1 |
| ja | 27 | 1 | **14** | 0 | 1 | 10 | 1 |
| zh | 23 | **22** | 1 | 0 | 0 | 0 | 0 |

El patrón es general en alemán, inglés, español, francés y chino. **En japonés no lo es:** en 10 de 27 categorías las más largas son las de 5 estrellas.

### Subpregunta 4. ¿Exclamaciones y mayúsculas, más en los extremos?

% de reseñas que contienen el signo. Train, n = 40.000 en cada celda (`24_sp4_signos_estrellas`).

| Exclamaciones | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| de | 26,10 | 15,28 | 11,65 | 13,94 | 22,75 |
| en | 16,81 | 9,27 | 8,30 | 15,20 | 30,89 |
| es | 5,10 | 2,35 | 2,09 | 3,04 | 6,81 |
| fr | 23,60 | 16,09 | 12,74 | 12,93 | 18,93 |
| ja | 9,34 | 6,98 | 7,82 | 12,01 | 20,65 |
| zh | 27,42 | 16,74 | 12,10 | 11,50 | 18,82 |

| Mayúsculas | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| de | 3,97 | 2,88 | 2,38 | 1,56 | 1,73 |
| en | 6,82 | 4,28 | 3,61 | 2,81 | 3,50 |
| es | 4,77 | 2,63 | 2,10 | 1,89 | 1,79 |
| fr | 4,25 | 2,85 | 2,40 | 1,69 | 1,95 |

- **Exclamaciones: sí.** En los seis idiomas hay más en 1 y en 5 estrellas que en 3. El mínimo está en 3 en de, en, es y fr, en 2 en ja y en 4 en zh.
- **Mayúsculas: solo en parte.** En los cuatro idiomas hay más en 1 que en 3, pero en 5 hay **menos** que en 3. La hipótesis de los dos extremos no se cumple.
- Los porcentajes no se comparan entre idiomas (ver limitaciones).

### Subpregunta 5. ¿Son robustas las conclusiones?

Se repitió todo en tres escenarios más: train con una reseña por texto, lo mismo sin la plantilla china para ganar puntos, y la réplica (`25_sp5_longitud_escenarios`, `26_sp5_signos_escenarios`, con n por celda).

| Conclusión | Sin repetidos | Sin repetidos ni plantilla | Réplica |
|---|---|---|---|
| Máximo de longitud en 2 estrellas (de, en, es, fr, ja) | Se mantiene | Se mantiene | Se mantiene |
| Longitud decreciente en zh | Se mantiene | Se mantiene | Se mantiene |
| Más exclamaciones en 1 y 5 que en 3 (6 idiomas) | Se mantiene | Se mantiene | Se mantiene |
| Más mayúsculas en 1 que en 3 (4 idiomas) | Se mantiene | Se mantiene | Se mantiene |
| Menos mayúsculas en 5 que en 3 (4 idiomas) | Se mantiene | Se mantiene | **Falla en fr** |

En francés, en la réplica, las mayúsculas aparecen en el 1,85 % de las reseñas de 5 estrellas (n = 1.951) y en el 1,76 % de las de 3 (n = 1.988). La diferencia es pequeña y la n baja, así que en francés ese detalle no queda confirmado.

## 5. Cómo se ha comprobado cada resultado

| Resultado | Comprobación |
|---|---|
| Datos de partida | `SHA-256` de cada fichero y filas por partición (`download_data.py`, `prepare_data.py`) |
| Subpregunta 1 | Totales cuadrados y recálculo en Python: 40.000 por idioma y estrella, 200.000 por idioma (`20_sp1_reparto`) |
| Subpreguntas 2 a 5 | `scripts/verify.py` recalcula en Python puro, sin el SQL del análisis: 2.019 cifras comprobadas y 0 discrepancias (`verificacion.csv`) |
| Repetibilidad | `scripts/reproduce.py --check` repite todas las consultas y compara sus huellas |
| Cifras del informe | `scripts/check_report.py` busca cada una en los CSV que cita su sección y compara celda a celda las tablas de las subpreguntas 1 a 4 |
| MCP | `scripts/check_mcp.py`: lee, y rechaza escribir, exportar ficheros y leer otros ficheros |

**Sin segunda comprobación:** las columnas `p25` y `p75` de `21_sp2_longitud_estrellas`, y la mayoría de las cifras de perfilado (01 a 16), que solo se revisaron por coherencia.

**Revisión manual: no se hizo.** Las comprobaciones son por recálculo independiente, no por lectura humana. `verify.py` deja preparada una muestra fija de 150 reseñas en `data/muestra_manual.csv` para quien quiera revisarla (instrucciones en `README.md`). `results/revision_manual_resumen.csv` registra 0 correctas, 0 incorrectas y 150 sin revisar.

## 6. Limitaciones

- **Muestra balanceada:** no representa a Amazon. No se puede decir nada de la nota media, del volumen ni de la satisfacción.
- **Sin causas:** la misma persona elige el texto y las estrellas. No hay fecha ni país.
- **Posible filtro de longitud:** casi no hay textos de menos de 20 caracteres (entre 11 y 762 por idioma, de 210.000; `05_longitudes`). Puede afectar a las medianas, sobre todo en chino, donde el carácter lleva más información.
- **Diferencias moderadas:** en japonés las medianas van de 68 a 77 caracteres (n = 40.000 por estrella) y en chino de 42 a 33 (`21_sp2_longitud_estrellas`). Al ser enteros pequeños, uno o dos caracteres deciden el orden, y las diferencias entre categorías pueden ser ruido.
- **Exclamaciones en español:** solo las llevan 8.169 de 210.000 reseñas (`27_totales`), mucho menos que en de, en y fr. No se conoce la causa. No se comparan niveles entre idiomas.
- **Mayúsculas no es énfasis:** incluyen siglas y marcas como HDMI, WLAN y AMAZON (`14_palabras_mayusculas`).
- **Más texto, más signos:** una reseña larga tiene más ocasiones de contener una exclamación. No se ha ajustado por longitud. Pero las de 2 estrellas, las más largas en los idiomas europeos, no son las que más tienen.
- **Categorías:** el reparto por categoría no es igual en cada estrella. La subpregunta 3 lo controla para la longitud, pero no para los signos.
- **Plantillas:** hay 884 reseñas chinas con la plantilla de puntos (`27_totales`). Pueden quedar otras plantillas sin detectar.
- **Réplica del mismo origen:** validation y test vienen del mismo dataset. Confirman que el resultado no es casual, no que valga para otros datos.
- **Sin lectura humana de las reseñas:** el recálculo en Python usa las mismas definiciones que el SQL. Confirma que el cálculo es correcto, no que la definición capte lo que se pretende. Por ejemplo, no se ha comprobado leyendo cuántas mayúsculas son énfasis y cuántas siglas.
- **Reglas y Skills sin prueba en una sesión de Claude Code:** el MCP se probó con `scripts/check_mcp.py`, pero no se comprobó en una sesión interactiva que Claude cargue y respete `CLAUDE.md` y las Skills.
- **Subpregunta 4 no a ciegas:** sus recuentos se vieron al perfilar, antes de fijar los criterios. El mínimo de reseñas por celda se fijó tras ver cuántas celdas lo cumplían, pero antes de ver las longitudes por estrella.

## 7. Errores de la IA: detección y cambios

| Qué hizo mal | Cómo se detectó | Qué se cambió |
|---|---|---|
| Contó mayúsculas con `[A-Z]` y `\b`, que en DuckDB son solo ASCII. Perdía 61 reseñas en francés y 39 en alemán de n = 210.000 cada uno, y daba 7 falsas | Revisando la consulta, y midiendo las dos formas (`16_regex_ascii`) | Regla 5 de `CLAUDE.md`, plantilla en la Skill de método y consulta 14 corregida |
| Incluyó en la consulta 11 una columna de mayúsculas que también contaba trozos de palabra | Al corregir lo anterior | Columna eliminada |
| Supuso que el japonés apenas lleva espacios. Hay 121.061 de 210.000 reseñas que los tienen | Al contar (`08_caracteres`). Después se midió que hay 42,5 caracteres por espacio, así que no separan palabras (`15_espacios_japones_chino`) | Regla 3: medir en caracteres |
| Propuso medir mayúsculas en todos los idiomas, cuando ni el japonés ni el chino las tienen | Al definir la medida | Criterio limitado a de, en, es y fr |
| Usó `nulls`, palabra reservada, como alias en SQL | La consulta falló | Alias `n_null` |
| Dejó textos completos de reseñas en `results/07_textos_mas_repetidos.csv`, con datos sin licencia | Al revisar qué se iba a subir | Se recortan a 40 caracteres |
| `verify.py` borraba la muestra de revisión manual en cada ejecución | Al revisar el script | Solo la crea si no existe |
| La primera versión de `check_report.py` buscaba cada cifra en todos los CSV, así que aceptaba cifras falsas que existían en otro sitio | Cambiando a propósito un `182` por `183`: no lo detectó | Cada sección solo admite los CSV que cita y las tablas se comparan celda a celda |

## 8. Cómo reproducirlo

Los comandos están en `README.md`.
