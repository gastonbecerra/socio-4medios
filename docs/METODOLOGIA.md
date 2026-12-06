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

## Capas futuras

### Diccionarios

Los diccionarios activos se guardan en:

```text
data/diccionarios/
```

Son una capa distinta del análisis de menciones. Permitirán contar
coincidencias de personas, instituciones o autores mediante variantes
normalizadas.

### STM

El modelado de tópicos queda fuera del pipeline actual. Si se incorpora,
deberá leer el corpus local y guardar sus resultados derivados dentro de
`data/`, sin depender del proyecto fuente original.

Las etiquetas STM serán exploratorias y no equivaldrán automáticamente a
categorías sustantivas.

### LLM

La anotación con LLM continúa fuera de alcance hasta completar un piloto
metodológico. Sus condiciones están documentadas en `docs/LLM.md`.

## Limitaciones

- La cobertura depende de la indexación y disponibilidad de los medios.
- Los cuatro medios no tienen necesariamente igual volumen editorial.
- Una mención textual no implica centralidad temática.
- El texto extraído puede conservar elementos editoriales del HTML.
- Las categorías léxicas dependen de sus expresiones regulares.
- Las conclusiones describen este corpus, no la totalidad del campo mediático.
