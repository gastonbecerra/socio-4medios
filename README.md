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
```

`00_explorar_corpus.R` solo muestra análisis en consola.

Los scripts 01 y 02 escriben:

```text
data/analisis/metricas_basicas.json
data/analisis/menciones.json
```

STM y LLM están fuera del pipeline actual.

## Aplicación

La aplicación será un sitio estático en `app/`. Su nombre público es:

> **Sociología en los medios**

El JSON agregado que consumirá la aplicación se generará posteriormente en:

```text
data/app/wrapped_data.json
```

La aplicación no tendrá backend ni base de datos. Para probarla localmente
deberá servirse mediante HTTP, no abrirse directamente con `file://`.

## Documentación

- `docs/METODOLOGIA.md`: corpus, filtros, unidades y pipeline.
- `docs/VISUALIZACIONES.md`: pantallas, métricas y contrato visual.
- `docs/LLM.md`: estado y condiciones de un futuro piloto LLM.
- `docs/DEPLOY.md`: ejecución local y despliegue estático.
- `docs/prompts/`: prompts versionados para futuras pruebas.

## Reglas

- El corpus de `data/raw/` es la entrada canónica.
- Los JSON derivados se regeneran mediante scripts R.
- Los resultados analíticos no se mezclan con el corpus crudo.
- Las métricas deben indicar su unidad y denominador.
- STM y LLM no se presentan como resultados hasta contar con un diseño
  metodológico revisado.
- No se guardan claves API, credenciales ni datos sensibles en el repositorio.
