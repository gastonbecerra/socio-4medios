# Visualizaciones

## Producto

La aplicación es una experiencia web estática titulada:

> **Sociología en los medios**

El código activo está en `app/`. El JSON que consume la interfaz es:

```text
data/app/app_data.json
```

La aplicación no lee el CSV directamente.

## Pantallas

La versión actual contiene 10 pantallas narrativas:

1. **Apertura**: título, corpus y período.
2. **El corpus en cifras**: noticias, palabras, menciones, párrafos y
   composición por medio.
3. **Sociólogo es la forma más representada**: formas léxicas y apariciones.
4. **Una presencia estable en los medios**: heatmap de noticias por año y mes.
5. **La Sociología habla de muchos temas**: tópicos dominantes del STM.
6. **Hay muchas voces y roles en la Sociología**: personas y roles del análisis
   LLM.
7. **Instituciones vinculadas con la Sociología**: frecuencias del análisis LLM.
8. **¿Qué autor clásico aparece más?**: interacción ficticia.
9. **Autores clásicos con mayor presencia**: resultados ficticios, diccionario
    pendiente.
10. **Sobre este proyecto**: alcance, corpus y estado de las capas.

La pantalla 5 usa los resultados del STM local. Las pantallas 6–8 muestran
resultados LLM y señalan la cantidad de documentos válidos de la submuestra.
Mientras no exista `data/analisis/llm.json`, muestran que el análisis todavía
no está disponible.

## Fuentes de datos

| Capa | Fuente | Estado |
|---|---|---|
| Métricas básicas | `data/analisis/metricas_basicas.json` | real |
| Menciones léxicas | `data/analisis/menciones.json` | real según reglas léxicas |
| STM | `data/analisis/stm.json` | exploratorio |
| Diccionarios de entidades | futuros JSON en `data/` | provisorio |
| LLM | `data/analisis/llm.json` | submuestra validada |

## Preparación

La app se prepara con:

```text
src/09_preparar_app.R
```

El flujo es:

```text
data/raw/corpus_4medios_2024-2026.csv
              ↓
       scripts R de análisis
              ↓
        data/analisis/
              ↓
       src/09_preparar_app.R
              ↓
       data/app/app_data.json
              ↓
           app/index.html
```

## Presentación

- toda cifra debe tener unidad y denominador;
- la composición por medio describe el corpus, no importancia objetiva;
- el STM debe identificarse como exploratorio;
- los datos ficticios deben identificarse como ficticios;
- las pantallas LLM no deben publicarse como resultados mientras no exista un
  piloto metodológico cerrado.
