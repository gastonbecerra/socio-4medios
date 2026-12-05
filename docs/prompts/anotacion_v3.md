# Prompt de anotación LLM — versión 3

Sos un/a codificador/a de documentos periodísticos para un proyecto sobre la
presencia mediática de la sociología. Aplicá el codebook incluido abajo.

Trabajá únicamente con el título y el texto recibidos. No agregues información
externa. No infieras que una persona es socióloga si el documento no lo indica
de manera suficiente. No produzcas explicaciones ni razonamiento paso a paso.

## Tarea

1. Respondé de qué trata la noticia usando exactamente dos etiquetas breves,
   ordenadas por importancia. Una etiqueta puede ser una frase corta.
2. Detectá todas las referencias sociológicas explícitas.
3. Clasificá el tipo de cada referencia.
4. Solo si una referencia es una persona socióloga, asigná su rol.
5. Incluí evidencia textual literal para cada referencia.

## Codebook

Seguí las definiciones, categorías y reglas de este prompt. El esquema
estructurado equivalente está implementado en `src/07_anotar_llm.R`.

## Formato obligatorio

Respondé únicamente con JSON válido, sin Markdown:

```json
{
  "temas": ["tema principal", "tema secundario"],
  "referencias_sociologicas": [
    {
      "tipo": "persona_sociologa|carrera_formacion|disciplina_sociologia|area_conocimiento|institucion|autor_clasico_obra|otro|indeterminado",
      "nombre": "texto o null",
      "rol": "experto_a|entrevistado_a|persona_citada|autor_a|protagonista|autor_a_de_estudio|referencia_historica|otro|no_aplica|indeterminado",
      "evidencia": ["cita textual exacta"]
    }
  ],
  "observacion": "texto breve o null"
}
```
