# Metodología

## Objeto y alcance

**Sociología en los medios** analiza referencias textuales a la sociología en
noticias de cuatro medios argentinos. El corpus permite describir un conjunto
recolectado de noticias; no representa exhaustivamente la cobertura mediática
argentina.

El proyecto forma parte de las investigaciones de la Licenciatura en Sociología
de UFLO, orientadas a comprender el rol de la Sociología argentina y a explorar
nuevas formas de comunicación pública de la ciencia.

El proyecto integra el repositorio de recursos sociológicos elaborados en la
Licenciatura en Sociología de UFLO:
<https://www.recursossociologicos.ar>

Contacto: <gaston.becerra@uflouniversidad.edu.ar>

## Corpus

El criterio de búsqueda fue `Sociolog*`, que alcanza las formas
`Sociología`, `Sociólogo/a` y `Sociológico/a`.

El proyecto trabaja con un único corpus bienal:

```text
2024-11-01 a 2026-10-31
```
La fuente canónica local es:

```text
data/raw/corpus_4medios_2024-2026.csv
```

Características:

- 4.145 documentos;
- 4 medios: Infobae, Perfil, La Nación y Clarín;
- una fila por `id_url`;
- texto completo en la columna `texto`;
- cobertura mensual entre noviembre de 2024 y octubre de 2026;
- al menos una mención a `sociolog*` confirmada en cada noticia.

## Análisis

Se calcularon:

1. métricas básicas de composición del corpus;
2. menciones puntuales a cuatro formas léxicas: `sociología`, `sociólogo`,
   `socióloga` y `sociológico/a`;
3. un modelado de tópicos con STM para explorar de qué hablan las noticias;
4. un análisis con LLM sobre una submuestra del corpus para extraer
   información sobre sociólogos, sociólogas e instituciones;
5. búsquedas mediante expresiones regulares y diccionarios sobre el corpus
   completo.

### STM exploratorio

`src/04_analisis_stm.R` ajusta directamente sobre noticias completas —título y
texto— un STM de 15 tópicos con semilla `123`. El modelo elimina las formas
léxicas de Sociología antes de modelar, pero no excluye párrafos ni noticias
completas.

También genera `documentos_representativos.csv`, con las 20 noticias de mayor
peso para cada tópico.

Se incluyó un explorador Shiny para revisar los tópicos y las noticias. Permite
guardar:

- títulos de los tópicos;
- notas de revisión;
- la decisión de omitir o incluir cada tópico en la pantalla 5.

Estos datos se guardan en `data/analisis/stm/etiquetas_revisadas.csv`.

Sobre la base de esta exploración, se tomaron las siguientes decisiones:

- El tópico 1 quedó marcado como excluido (`omitir = TRUE`) porque no resultaba
  pertinente para la narrativa de la Sociología en este corpus. Su composición
  era básicamente de noticias tipo efemérides publicadas por Infobae.
- La aplicación muestra hasta 10 noticias representativas por tópico.
- Solo se consideran noticias con `peso_topic >= 0,5`, para evitar asignaciones
  débiles y no basar la explicación en casos extremos.
- Las noticias se ordenan por representatividad y conservan su enlace original.

### Análisis LLM

Los análisis se realizaron sobre una submuestra aleatoria reproducible de
aproximadamente el 30% del corpus total. Se excluyeron las noticias cuyo tópico
principal fue excluido en los análisis de STM.

Particularmente, se buscó extraer:

- nombres y apellidos de sociólogos y sociólogas;
- roles en la noticia (autor, experto, etcétera);
- instituciones;

Los análisis se ejecutaron desde R, con `ellmer`, utilizando el modelo
`openai/gpt-4o-mini`.

El prompt se detalla en `src/anotacion_llm.md`.

Decisiones de validación y normalización:

- Los roles solo admiten los tokens definidos en `src/anotacion_llm.md`.
- Variantes no permitidas, como `autora` o `sociologo`, se normalizan como
  `otro`, que la aplicación muestra como “Otro rol / No es claro”.
- Las instituciones `UBA`, `Universidad de Buenos Aires` y
  `Universidad de Buenos Aires (UBA)` se combinan en la app.
- Las instituciones `CONICET` y `Conicet` se combinan como `CONICET`.
- Las instituciones `UCA` y `Universidad Católica Argentina` se combinan como
  `Universidad Católica Argentina (UCA)`.
- Las etiquetas genéricas `sociología`, `sociólogo/a`, `null` y vacías se
  excluyen de las dimensiones visibles.
- Estas normalizaciones se aplican al empaquetar la app y no modifican las
  respuestas crudas.

### Diccionarios

Las búsquedas con diccionarios comprenden autores clásicos y contemporáneos
conocidos.

El diccionario inicial es `data/diccionarios/autores_clasicos.csv` y contiene
10 autores. El script realiza dos búsquedas independientes:

1. variantes de nombre completo;
2. apellido aislado.

Para cada autor se calcula la cantidad total de menciones y la cantidad de
documentos con al menos una coincidencia.

## Limitaciones

- La cobertura depende de la indexación y disponibilidad de los medios.
- Los cuatro medios no tienen necesariamente igual volumen editorial.
- Una mención textual no implica centralidad temática.
- El texto extraído puede conservar elementos editoriales del HTML.
- Las categorías léxicas dependen de sus expresiones regulares.
- Las conclusiones describen este corpus, no la totalidad del campo mediático.
