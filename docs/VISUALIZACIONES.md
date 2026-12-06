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
data/app/wrapped_data.json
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

## Pantallas previstas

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

### 3. Distribución temporal

Noticias por mes y año, con posibilidad de mostrar:

- volumen mensual;
- palabras mensuales;
- párrafos mensuales.

### 4. Los cuatro medios

Noticias y proporción por:

- Infobae;
- Perfil;
- La Nación;
- Clarín.

Debe aclararse que la proporción describe la composición del corpus, no la
importancia de cada medio.

### 5. ¿Cómo aparece la sociología?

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
      data/app/wrapped_data.json
              │
              ▼
          app/index.html
```

La aplicación será HTML, CSS y JavaScript sin backend ni base de datos.
