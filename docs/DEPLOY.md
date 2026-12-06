# Ejecución y despliegue

## Ejecución local

Los scripts R se ejecutan desde la raíz del proyecto:

```powershell
Rscript src/00_explorar_corpus.R
Rscript src/01_metricas_basicas.R
Rscript src/02_menciones.R
```

Para probar la aplicación, debe usarse un servidor HTTP local. Por ejemplo,
desde la raíz del proyecto:

```powershell
python -m http.server 8000
```

Luego abrir:

```text
http://localhost:8000/app/
```

No se debe abrir `app/index.html` directamente con `file://`, porque el
navegador puede bloquear la carga del JSON.

## Arquitectura de despliegue

La aplicación es estática:

- HTML;
- CSS;
- JavaScript;
- archivos JSON;
- sin backend;
- sin base de datos.

El corpus crudo y los JSON analíticos forman parte del repositorio de trabajo.
La aplicación consume únicamente el JSON preparado en:

```text
data/app/wrapped_data.json
```

## Flujo de publicación

```text
corpus local
    ↓
scripts R
    ↓
data/analisis/*.json
    ↓
preparación del JSON de aplicación
    ↓
data/app/wrapped_data.json
    ↓
servidor estático
```

La plataforma concreta de publicación todavía no está definida. Cuando se
elija, debe documentarse aquí:

- repositorio o sitio publicado;
- carpeta raíz servida;
- comando de generación de datos;
- URL pública;
- procedimiento de actualización.
