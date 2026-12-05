# Visualizaciones

La interfaz es un prototipo narrativo autocontenido de **Sociología en los
Diarios Argentinos**. Está pensado como una secuencia de tarjetas o
infografías, similar a un Wrapped o Recap, y no como una página web tradicional
con encabezado, contenido y pie.

El vínculo con Recursos Sociológicos se resuelve mediante un enlace discreto.
La estética propia utiliza el violeta institucional como color principal
(`#6b1bcf`) sin copiar la identidad de otras experiencias Wrapped.

## Fuente

`src/09_preparar_visualizaciones.R` genera:

```text
exportaciones/2025/wrapped_data.json
exportaciones/2026/wrapped_data.json
```

Estos archivos son regenerables y no contienen el texto completo de las
noticias. La interfaz está en `visualizaciones/index.html`.

## Contenido actual

La versión actual contiene quince pantallas:

1. apertura;
2. objetivo;
3. volumen general;
4. evolución mensual;
5. tópicos STM;
6. heatmap de tópicos;
7. comparación 2025–2026;
8. centralidad LLM;
9. roles LLM;
10. instituciones;
11. personas;
12. interacción sobre autores clásicos;
13. autores clásicos;
14. autores clásicos asociados con tópicos;
15. información del proyecto.

Las pantallas de centralidad y roles utilizan datos sintéticos para probar la
narrativa. Las pantallas de instituciones, personas y autores clásicos también
son demostrativas hasta que se ejecuten los diccionarios canónicos. Ninguno de
esos valores debe interpretarse como resultado.

Las pantallas que sí consumen datos actuales son las descriptivas, STM y la
comparación. La interfaz no consume las tablas reales LLM para producir
resultados públicos.

## Capas y fuentes

| Capa | Fuente | Estado en la interfaz |
|---|---|---|
| Descriptiva | `metricas.json`, `documentos_wrapped.csv`, `wrapped_data.json` | datos actuales |
| STM | `topic_dominante`, `label_topic_dominante`, `topic_1`–`topic_15` | datos actuales |
| Diccionarios | `src/05_analisis_diccionarios.R` y diccionarios canónicos | pantallas sintéticas |
| LLM | `anotaciones_llm.csv`, `coherencia_llm.csv` | pantallas sintéticas |

Los JSON visuales no contienen el texto completo de las noticias. Las pantallas
de diccionarios y LLM serán reemplazadas por agregados reproducibles cuando los
procesamientos correspondientes estén cerrados.

## Tecnología y arquitectura

### Interfaz

La interfaz actual es un sitio estático construido con:

- HTML5;
- CSS escrito en el propio archivo de la interfaz;
- JavaScript vanilla, sin Angular, React, Vue ni otro framework;
- `fetch()` para cargar los JSON generados;
- sin base de datos;
- sin backend;
- sin bundler ni proceso de compilación frontend;
- sin dependencia de `npm` para ejecutarse.

El archivo principal es:

```text
visualizaciones/index.html
```

La interfaz carga de forma relativa:

```text
exportaciones/2025/wrapped_data.json
exportaciones/2026/wrapped_data.json
```

Por eso debe servirse mediante HTTP local o desde un servidor web. No se debe
abrir directamente como archivo `file://`, porque el navegador puede bloquear
la carga de los JSON por restricciones de origen.

La navegación narrativa, las tarjetas, los gráficos de barras y el heatmap se
generan en el navegador mediante JavaScript. Las pantallas LLM y de
diccionarios usan valores sintéticos definidos en el prototipo hasta que los
agregados reproducibles estén disponibles.

### Preparación de datos

La capa de datos visuales se prepara con R mediante:

- `dplyr`;
- `tidyr`;
- `readr`;
- `jsonlite`.

El script es:

```text
src/09_preparar_visualizaciones.R
```

Lee los snapshots anuales y sus informes de validación, verifica las columnas
STM requeridas y escribe los JSON agregados. No lee `.env`, no accede
directamente al proyecto fuente y no copia el texto completo de las noticias.

La arquitectura es deliberadamente simple:

```text
CSV + JSON de la edición
          │
          ▼
src/09_preparar_visualizaciones.R
          │
          ▼
wrapped_data.json
          │
          ▼
visualizaciones/index.html
```

No hay una aplicación Angular ni una API separada. Si en el futuro se adopta
un framework, deberá conservarse el mismo contrato de `wrapped_data.json` y la
separación entre datos descriptivos, STM, diccionarios y LLM.

## Reglas de presentación

- 2026 debe mostrar siempre su período y estado provisional.
- No comparar totales como si 2025 y 2026 tuvieran igual duración.
- Los rankings describen el corpus, no importancia objetiva.
- Los tópicos STM deben identificarse como exploratorios.
- Toda cifra debe indicar unidad y denominador.
- No usar keywords para reemplazar el STM.
- Los datos sintéticos deben identificarse de forma visible.
- Las capas LLM y diccionarios no deben presentarse como resultados hasta
  contar con procesamientos reproducibles y revisados.

## Ejecución

Desde la raíz:

```powershell
Rscript src/09_preparar_visualizaciones.R
```

La interfaz debe servirse mediante HTTP local para cargar los JSON.
