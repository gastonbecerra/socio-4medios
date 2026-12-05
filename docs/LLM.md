# Anotación con LLM

## Estado

La anotación con LLM está **en fase de pruebas**. Todavía no existe un piloto
metodológico cerrado ni resultados publicables. Sus salidas reales no modifican
las métricas base ni se presentan como resultados en la interfaz. El prototipo
puede incluir pantallas con datos sintéticos para probar la narrativa y la
composición visual; esas pantallas deben estar rotuladas como demostrativas.

Las pruebas exploran si dos modelos pueden codificar de forma reproducible:

- tema de la noticia;
- referencias explícitas a sociología;
- centralidad o tipo de mención;
- rol de personas;
- evidencia textual.

## Reglas

- usar únicamente documentos válidos preparados;
- enviar el mismo texto, instrucciones y esquema a los dos modelos;
- exigir JSON estructurado;
- conservar evidencia literal;
- registrar respuestas inválidas y desacuerdos;
- no resolver diferencias automáticamente;
- no inferir que una persona es socióloga sin evidencia textual;
- no guardar claves API en resultados.

El acuerdo entre modelos no equivale a validez. Antes de ampliar la escala hay
que decidir el codebook, revisar manualmente una muestra y congelar el prompt.

## Artefactos

- `docs/prompts/anotacion_v2.md`: versión histórica de prueba;
- `docs/prompts/anotacion_v3.md`: versión actualmente preparada;
- `src/06_seleccionar_muestra_llm.R`: selección reproducible de casos;
- `src/07_anotar_llm.R`: ejecución con dos modelos;
- `src/08_informe_llm.R`: informe de una ejecución de prueba.

Las tablas existentes deben identificarse por el esquema con el que fueron
generadas. No se mezclan esquemas ni corridas de prueba.

## Próximo criterio de avance

No procesar el corpus completo hasta contar con:

1. codebook aceptado;
2. prompt congelado;
3. muestra pequeña revisada manualmente;
4. validación de evidencia literal;
5. criterio explícito para tratar desacuerdos.
