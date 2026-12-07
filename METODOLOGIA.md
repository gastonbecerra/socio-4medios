# Metodología

## Objeto y alcance

**Sociología en los medios** analiza referencias textuales a la sociología en
noticias de cuatro medios argentinos. El corpus permite describir un conjunto
recolectado de noticias; no representa exhaustivamente la cobertura mediática
argentina.

El proyecto trabaja con un único corpus bienal:

```text
2024-11-01 a 2026-10-31
```

## Corpus activo

La fuente canónica local es:

```text
data/raw/corpus_4medios_2024-2026.csv
```

Características:

- 4.145 documentos;
- 4 medios: Infobae, Perfil, La Nación y Clarín;
- una fila por `id_url`;
- texto completo en la columna `texto`;
- cobertura mensual entre noviembre de 2024 y octubre de 2026.

El corpus fue desacoplado del proyecto de recolección original. No se debe
actualizar automáticamente desde otra carpeta o repositorio.

## Construcción del corpus

La exportación original aplicó estos criterios:

1. período dentro del intervalo declarado;
2. `tipo == "noticia"`;
3. texto no vacío;
4. estado de parseo exitoso;
5. mención confirmada en al menos un párrafo;
6. deduplicación por `id_url`;
7. medio perteneciente al conjunto de cuatro medios seleccionados.

La columna `texto` contiene el texto reconstruido a partir de los párrafos
extraídos del HTML. No es el `snippet` del buscador.

## Unidad de análisis

La unidad principal es la noticia identificada por `id_url`.

Se distinguen:

- noticias;
- medios;
- fechas;
- palabras;
- párrafos;
- apariciones textuales;
- noticias con al menos una aparición.

Una aparición textual no equivale a una persona, una referencia conceptual ni
a una mención central. Es una coincidencia léxica según una regla explícita.

## Pipeline activo

```text
00_explorar_corpus.R
    ↓
01_metricas_basicas.R
    ↓
02_menciones.R
    ↓
04_analisis_stm.R
    ↓
09_preparar_app.R
```

### Exploración

`src/00_explorar_corpus.R` inspecciona estructura, fechas, distribución,
faltantes y longitud textual. No escribe archivos.

### Métricas básicas

`src/01_metricas_basicas.R` calcula noticias, medios, palabras, párrafos y
distribuciones temporales. Escribe:

```text
data/analisis/metricas_basicas.json
```

El conteo de párrafos utiliza los saltos de línea dobles conservados en el
texto reconstruido.

### Menciones léxicas

`src/02_menciones.R` cuenta cuatro categorías:

- `sociología`;
- `sociólogo`;
- `socióloga`;
- `sociológico/a`.

Para cada categoría distingue:

- cantidad de apariciones;
- cantidad de noticias con aparición;
- proporción sobre el total correspondiente;
- distribución mensual;
- distribución por medio.

Las categorías pueden superponerse. Sus cantidades no deben sumarse como si
fueran conjuntos disjuntos.

### STM exploratorio

`src/04_analisis_stm.R` ajusta directamente sobre noticias completas —título y
texto— un STM de 15 tópicos con semilla `123`. El modelo elimina las formas
léxicas de Sociología antes de modelar, pero no excluye párrafos ni noticias
completas.
Sus salidas son:

```text
data/analisis/stm/
data/analisis/stm.json
```

También genera `documentos_representativos.csv`, con las 20 noticias de mayor
peso para cada tópico.

`src/05_explorar_stm.R` abre un explorador Shiny para revisar esas noticias.
Muestra los tópicos ordenados por predominancia —cantidad de noticias cuyo
tópico dominante es cada uno— y permite guardar:

- títulos de trabajo;
- notas de revisión;
- la decisión de omitir o incluir cada tópico en la pantalla 5.

Estos datos se guardan en `data/analisis/stm/etiquetas_revisadas.csv`.

El STM es exploratorio. Sus tópicos y etiquetas no son categorías sustantivas
definitivas.

#### Decisiones ad hoc para la pantalla 5

- El tópico 1 quedó marcado como excluido (`omitir = TRUE`) porque no resultaba
  pertinente para la narrativa de la Sociología en este corpus.
- La aplicación muestra hasta 10 noticias representativas por tópico.
- Solo se consideran noticias con `peso_topic >= 0,5`, para evitar asignaciones
  débiles y no basar la explicación en casos extremos.
- Las noticias se ordenan por representatividad y conservan su enlace original.

### Preparación de la aplicación

`src/09_preparar_app.R` combina los JSON disponibles y escribe:

```text
data/app/app_data.json
```

El script no ejecuta STM ni LLM: solo empaqueta resultados ya calculados.

### Análisis LLM

`src/07_analisis_llm.R` selecciona una submuestra aleatoria reproducible y
ejecuta el análisis con `ellmer`. La corrida actualmente conservada contiene
415 documentos válidos, aproximadamente el 10% del corpus, y excluye el tópico
1. La muestra usa la semilla `20261210` y se guarda en
`data/llm/muestra_actual.csv`.

`src/08_validar_anotaciones_llm.R` valida las respuestas y genera
`data/analisis/llm.json`, con frecuencias de:

- sociólogos y sociólogas;
- roles;
- instituciones;

Estas dimensiones se calculan sobre la submuestra válida, no sobre todo el
corpus. Los valores `null` y los elementos vacíos se omiten.

Decisiones de validación y normalización:

- Los roles solo admiten los tokens definidos en `src/anotacion_llm.md`.
- Variantes no permitidas, como `autora` o `sociologo`, se normalizan como
  `otro`, que la aplicación muestra como “Otro rol / No es claro”.
- Las instituciones `UBA`, `Universidad de Buenos Aires` y
  `Universidad de Buenos Aires (UBA)` se combinan en la app.
- Las etiquetas genéricas `sociología`, `sociólogo/a`, `null` y vacías se
  excluyen de las dimensiones visibles.
- Estas normalizaciones se aplican al empaquetar la app y no modifican las
  respuestas crudas.
- No se ejecutarán nuevas consultas LLM sin autorización explícita.

### Diccionarios

`src/10_analisis_diccionarios.R` ejecuta búsquedas locales sobre el corpus
completo. No usa LLM.

El diccionario inicial es `data/diccionarios/autores_clasicos.csv` y contiene
10 autores. El script realiza dos búsquedas independientes:

1. variantes de nombre completo;
2. apellido aislado.

Para cada autor calcula cantidad total de menciones y cantidad de documentos
con al menos una coincidencia. Escribe:

```text
data/analisis/autores_clasicos.json
```

La pantalla 8 ofrece las cinco opciones con más menciones por nombre completo,
las muestra en orden alfabético y da feedback inmediato. La pantalla 9 permite
alternar el gráfico entre nombre completo y apellido.

### LLM

La anotación con LLM se mantiene como una capa exploratoria sobre una
submuestra, separada de las métricas generales del corpus. Requiere revisión
sustantiva adicional antes de generalizar sus resultados.

## Limitaciones

- La cobertura depende de la indexación y disponibilidad de los medios.
- Los cuatro medios no tienen necesariamente igual volumen editorial.
- Una mención textual no implica centralidad temática.
- El texto extraído puede conservar elementos editoriales del HTML.
- Las categorías léxicas dependen de sus expresiones regulares.
- Las conclusiones describen este corpus, no la totalidad del campo mediático.
