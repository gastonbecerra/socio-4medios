# Sociología en los medios

Proyecto para analizar la presencia de referencias a la sociología en noticias
de cuatro medios argentinos y construir una experiencia visual narrativa.

El proyecto describe un corpus recolectado. No representa exhaustivamente toda
la presencia pública de la sociología ni pretende medir “la sociología” en
abstracto.

## Corpus

El corpus activo es un archivo local, fijo y autónomo:

```text
data/raw/corpus_4medios_2024-2026.csv
```

Incluye:

- período: `2024-11-01` a `2026-10-31`;
- 4.145 noticias;
- Infobae, Perfil, La Nación y Clarín;
- una fila por noticia;
- texto completo reconstruido desde los párrafos extraídos;
- solo documentos con mención confirmada en la construcción original.

Este proyecto no depende de `diarios-sociologia` ni se actualiza
automáticamente desde otra fuente.

## Estructura

```text
data/
├── raw/                  corpus de entrada
├── analisis/             JSON de análisis reproducibles
├── diccionarios/         diccionarios activos
└── app/                  JSON final para la aplicación

src/                      scripts R numerados
app/                      aplicación web estática
docs/                     documentación activa
archivo/                  prototipos y resultados heredados
```

## Pipeline actual

Ejecutar desde la raíz del proyecto:

```powershell
Rscript src/00_explorar_corpus.R
Rscript src/01_metricas_basicas.R
Rscript src/02_menciones.R
Rscript src/04_analisis_stm.R
Rscript src/07_analisis_llm.R
Rscript src/08_validar_anotaciones_llm.R
Rscript src/09_preparar_app.R
```

`00_explorar_corpus.R` solo muestra análisis en consola. Los scripts 01–04
generan análisis reproducibles; el 09 combina los resultados para la app.

Los resultados principales se escriben en:

```text
data/analisis/metricas_basicas.json
data/analisis/menciones.json
data/analisis/stm/
data/analisis/llm.json
data/analisis/stm.json
data/app/app_data.json
```

El STM se ajusta localmente como análisis exploratorio. `src/05_explorar_stm.R`
abre una aplicación Shiny para revisar noticias representativas y guardar
etiquetas de trabajo. LLM permanece fuera del análisis.

## Aplicación

La aplicación es un sitio estático en `app/`. Su nombre público es:

> **Sociología en los medios**

El JSON agregado que consume la aplicación se genera en:

```text
data/app/app_data.json
```

La aplicación no tendrá backend ni base de datos. Para probarla localmente
deberá servirse mediante HTTP, no abrirse directamente con `file://`.

## Documentación

- `docs/METODOLOGIA.md`: corpus, filtros, unidades y pipeline.
- `docs/VISUALIZACIONES.md`: pantallas, métricas y contrato visual.
- `src/anotacion_llm.md`: prompt activo y condiciones del análisis LLM.
- `docs/DEPLOY.md`: ejecución local y despliegue estático.
- `src/anotacion_llm.md`: prompt activo para el análisis LLM.

## Reglas

- El corpus de `data/raw/` es la entrada canónica.
- Los JSON derivados se regeneran mediante scripts R.
- Los resultados analíticos no se mezclan con el corpus crudo.
- Las métricas deben indicar su unidad y denominador.
- El STM se presenta únicamente como exploratorio; el LLM no se presenta como
  resultado porque todavía no fue ejecutado.
- No se guardan claves API, credenciales ni datos sensibles en el repositorio.
