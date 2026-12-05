# Sociología en los medios

Proyecto para construir una experiencia narrativa sobre la presencia de la
sociología en noticias de medios argentinos. Se integrará posteriormente en
Recursos Sociológicos.

La experiencia visual se presenta públicamente con el título **Sociología en
los Diarios Argentinos**.

El proyecto describe un corpus recolectado; no representa exhaustivamente toda
la presencia de la sociología en los medios. **Sociología UFLO Wrapped** queda
fuera de alcance.

## Documentación

- `docs/METODOLOGIA.md`: alcance, datos, filtros y pipeline.
- `docs/VISUALIZACIONES.md`: interfaz y reglas de presentación.
- `docs/LLM.md`: estado experimental de la anotación.
- `BACKLOG.md`: decisiones pendientes y próximos pasos.

Los prompts versionados se conservan en `docs/prompts/`.

## Estructura

```text
exportaciones/     snapshots y resultados por edición
informes/          validaciones y análisis regenerables
src/               scripts R numerados
visualizaciones/   prototipo HTML/CSS/JavaScript estático
referencias/       insumos y prototipos de referencia
```

## Fuente y ejecución

El corpus canónico pertenece a otro proyecto. Su ubicación se configura con:

```powershell
$env:WRAPPED_SOURCE_PATH = "<ruta-al-proyecto-fuente>"
```

La fecha de corte se declara explícitamente. El snapshot actual de 2026 llega a
`2026-11-10` y sigue siendo provisional.

```powershell
$env:WRAPPED_YEAR = "2026"
$env:WRAPPED_PERIOD_TO = "2026-11-10"
$env:WRAPPED_CUTOFF_DATE = "2026-12-04"
Rscript src/01_validar_fuente.R
Rscript src/02_preparar_documentos.R
Rscript src/03_analisis_descriptivo.R
Rscript src/04_analisis_stm.R
Rscript src/09_preparar_visualizaciones.R
```

La interfaz debe servirse mediante HTTP local desde la raíz del proyecto.

La interfaz no utiliza Angular, React ni backend: es HTML5, CSS y JavaScript
vanilla, y carga los JSON generados por `src/09_preparar_visualizaciones.R`.

## Reglas

- `.env` es local y nunca se incluye en resultados.
- El corpus completo no se duplica aquí.
- Las exportaciones son snapshots; no se actualizan silenciosamente.
- Las salidas regenerables se producen mediante scripts R.
- La capa LLM sigue en pruebas: la interfaz puede mostrar pantallas
  demostrativas con datos sintéticos, pero nunca presenta sus salidas reales
  como resultados publicados.
