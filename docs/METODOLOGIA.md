# Metodología

## Objeto y alcance

**Sociología en los medios** describe la presencia de referencias a la
sociología en un corpus de noticias de medios argentinos. No mide “la
sociología” en abstracto ni representa exhaustivamente su presencia pública.

Se trabajan dos ediciones con el mismo pipeline:

- **2026:** período hasta una fecha de corte explícita; el snapshot actual llega
  a `2026-11-10` y sigue marcado como provisional.
- **2025:** reconstrucción comparable de un período completo.

Queda fuera de alcance **Sociología UFLO Wrapped**.

## Fuente y no duplicación

El corpus canónico vive en otro proyecto. La ruta se configura mediante
`WRAPPED_SOURCE_PATH`. Este proyecto conserva únicamente snapshots y resultados
derivados necesarios para reproducir cada edición.

## Filtro base

Una noticia válida debe:

1. pertenecer al período declarado;
2. tener `tipo == "noticia"`;
3. tener texto no vacío;
4. tener `status_parseo == "ok"`;
5. contar con una mención confirmada;
6. estar deduplicada por `id_url`.

Las exclusiones se registran en los informes de validación.

## Unidad y métricas

La unidad principal es el documento identificado por `id_url`. Se distinguen:

- noticias;
- párrafos totales;
- párrafos con mención;
- menciones;
- medios;
- fechas.

Las menciones incidentales se conservan. La centralidad, el tipo de mención,
el rol de una persona y el tema de la noticia son dimensiones diferentes.

## Temas STM

El análisis temático utiliza las asignaciones reales del modelo
`sin_parrafos_mencion`, con 15 tópicos. No se reemplazan por búsquedas manuales
de palabras clave.

Las etiquetas STM son exploratorias. Para visualizaciones se usan:

- `topic_dominante`;
- `peso_dominante`;
- `label_topic_dominante`;
- `topic_1` a `topic_15`.

### Diccionarios

Se prevén extracciones reproducibles de personas, instituciones y autores
clásicos mediante diccionarios versionados. Estas extracciones serán una capa
distinta del STM y del LLM: permiten contar noticias únicas con coincidencias
normalizadas, pero dependen de las variantes y reglas de exclusión incluidas en
cada diccionario.

El script correspondiente es `src/05_analisis_diccionarios.R`. Hasta que los
diccionarios canónicos estén disponibles, las pantallas de esta capa en el
prototipo visual usan únicamente datos sintéticos de demostración.

## Pipeline

Los scripts se ejecutan desde la raíz:

```text
01_validar_fuente.R
02_preparar_documentos.R
03_analisis_descriptivo.R
04_analisis_stm.R
05_analisis_diccionarios.R
06_seleccionar_muestra_llm.R
07_anotar_llm.R
08_informe_llm.R
09_preparar_visualizaciones.R
```

Los primeros cuatro scripts producen validación, documentos derivados y
análisis base. El script 05 queda preparado para diccionarios canónicos cuando
estos estén disponibles. Los scripts 06–08 son experimentales. El script 09
genera los JSON consumidos por la interfaz.

## Reproducibilidad

Cada edición debe conservar período, fecha de corte, filtros, insumos, modelo
STM, scripts ejecutados y cantidades por etapa. Las salidas principales son:

```text
exportaciones/<edicion>/
├── documentos_wrapped.csv
├── metricas.json
├── wrapped_data.json
└── muestra_llm.csv              # solo si se usa la prueba LLM
```

Las tablas LLM de prueba, cuando existan, son `anotaciones_llm.csv` y
`coherencia_llm.csv`. Los informes se guardan en `informes/`.

## Limitaciones

- `sociolog*` no identifica todas las noticias relevantes.
- Una mención no implica centralidad temática.
- La cobertura depende de la disponibilidad e indexación de cada medio.
- Los medios pueden estar desigualmente representados.
- Puede haber textos incompletos o documentos sin tópico.
- STM y LLM son herramientas analíticas, no clasificaciones naturales.
