# Visualizaciones

## Producto

La aplicación será una experiencia web estática titulada:

> **Sociología en los medios**

El directorio activo de la aplicación es:

```text
app/
```

El JSON agregado que consumirá la interfaz se guardará en:

```text
data/app/app_data.json
```

La interfaz no leerá el CSV directamente. Los scripts R prepararán los
agregados y la aplicación solo presentará esos datos.

## Principios de presentación

- indicar siempre el período analizado;
- indicar la unidad de cada cifra;
- indicar el denominador de los porcentajes;
- distinguir cantidad de noticias de cantidad de apariciones;
- no presentar un ranking como medida de importancia objetiva;
- identificar como exploratorios los resultados STM;
- identificar como provisionales los resultados LLM;
- no mostrar datos sintéticos como si fueran resultados.

## Pantallas iniciales

### 1. Apertura

Presentación del proyecto, corpus y período:

```text
noviembre de 2024 – octubre de 2026
```

### 2. El corpus en cifras

Métricas básicas:

- noticias;
- medios;
- palabras;
- párrafos;
- período.

Fuente:

```text
data/analisis/metricas_basicas.json
```

La primera versión implementa cuatro pantallas: apertura, corpus en cifras,
menciones específicas y presencia temporal.

La composición por medio se integra en la pantalla del corpus.

### 3. Sociólogo es la forma más representada

Comparación de:

- sociología;
- sociólogo;
- socióloga;
- sociológico/a.

La pantalla debe distinguir:

- noticias con aparición;
- apariciones totales;
- porcentaje de noticias.

Fuente:

```text
data/analisis/menciones.json
```

### 4. Una presencia estable en los medios

Heatmap mensual con:

- años en filas;
- meses en columnas;
- cantidad de noticias por celda;
- intensidad relativa dentro del período.

Fuente:

```text
data/analisis/metricas_basicas.json
```

La composición por medio describe la estructura del corpus, no la importancia
objetiva de cada medio.

## Capas futuras

STM, diccionarios de entidades y LLM podrán incorporarse como pantallas
separadas. Cada capa debe conservar su propio origen y estado metodológico.

No se incorporará una capa a la aplicación hasta que exista un JSON
reproducible y una definición clara de sus unidades.

## Arquitectura

```text
data/raw/corpus_4medios_2024-2026.csv
              │
              ▼
       scripts R de análisis
              │
              ▼
       data/analisis/*.json
              │
              ▼
   script de preparación de la app
              │
              ▼
      data/app/app_data.json
              │
              ▼
          app/index.html
```

La aplicación será HTML, CSS y JavaScript sin backend ni base de datos.
