# Anotación con LLM

## Estado

La anotación con LLM está fuera del pipeline actual y continúa en fase de
prueba técnica. Todavía no existe un piloto metodológico cerrado ni resultados
publicables.

Las salidas futuras no deben modificar las métricas básicas ni las menciones
léxicas. La capa LLM será una dimensión analítica independiente.

## Posibles dimensiones

El piloto podría explorar:

- centralidad de la referencia a la sociología;
- rol de una persona mencionada;
- tipo de aparición;
- tema o función de la referencia;
- evidencia textual.

Estas dimensiones requieren un codebook explícito y no deben inferirse
automáticamente a partir del acuerdo entre modelos.

## Reglas del futuro piloto

- usar el texto del corpus local;
- enviar las mismas instrucciones y esquema a todos los modelos;
- exigir una salida estructurada;
- conservar evidencia literal;
- registrar respuestas inválidas;
- registrar desacuerdos;
- no resolver diferencias automáticamente;
- no inferir identidades sin evidencia textual;
- no guardar claves API ni datos sensibles.

El acuerdo entre modelos no equivale a validez. Debe existir revisión manual
antes de procesar el corpus completo.

## Prompts

Los prompts versionados se guardan en:

```text
docs/prompts/
```

Cada prompt debe documentar:

- propósito;
- versión;
- variables de entrada;
- esquema de salida;
- instrucciones;
- ejemplos;
- criterios de revisión.

Las versiones actuales son antecedentes de prueba técnica. No implican que el
codebook esté aprobado.

## Datos futuros

Si el piloto avanza, sus datos derivados deberán guardarse en `data/`, por
ejemplo:

```text
data/llm/
├── muestra.csv
├── anotaciones.csv
└── coherencia.csv
```

No se guardarán respuestas con claves, credenciales ni información sensible.

## Condiciones para avanzar

1. codebook aceptado;
2. prompt congelado;
3. muestra pequeña revisada manualmente;
4. evidencia textual validada;
5. criterio explícito para desacuerdos;
6. esquema de datos documentado;
7. separación entre resultados experimentales y resultados públicos.
