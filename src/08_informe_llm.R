# Genera un informe Markdown legible de pruebas de anotación LLM.
#
# Ejecutar desde la raíz del proyecto:
#   $env:WRAPPED_YEAR = "2026"
#   Rscript src/08_informe_llm.R

suppressPackageStartupMessages(library(data.table))

fail <- function(...) stop(paste0(...), call. = FALSE)
year <- as.integer(Sys.getenv("WRAPPED_YEAR", "2026"))
if (is.na(year)) fail("WRAPPED_YEAR debe ser un año válido.")

export_dir <- file.path(getwd(), "exportaciones", as.character(year))
report_dir <- file.path(getwd(), "informes")
coherence_file <- file.path(export_dir, "coherencia_llm.csv")
annotations_file <- file.path(export_dir, "anotaciones_llm.csv")
sample_file <- file.path(export_dir, "muestra_llm.csv")
required_files <- c(coherence_file, annotations_file, sample_file)
if (!all(file.exists(required_files))) {
  fail("Faltan salidas de pruebas en ", export_dir)
}

coherence <- fread(coherence_file, encoding = "UTF-8")
annotations <- fread(annotations_file, encoding = "UTF-8")
sample <- fread(sample_file, encoding = "UTF-8")
dir.create(report_dir, recursive = TRUE, showWarnings = FALSE)

schema_v2 <- all(c(
  "centralidad_sociologia",
  "tipo_mencion",
  "rol_persona",
  "tema_noticia"
) %in% names(annotations))
schema_v3 <- all(c(
  "temas",
  "referencias_tipo",
  "referencias_rol"
) %in% names(annotations))
if (!schema_v2 && !schema_v3) {
  fail("No se reconoce el esquema de anotaciones LLM.")
}

if (schema_v2) {
  setnames(
    coherence,
    old = c(
      "acuerdo_centralidad",
      "acuerdo_tipo_mencion",
      "acuerdo_rol_persona",
      "acuerdo_tema_noticia"
    ),
    new = c(
      "acuerdo_temas",
      "acuerdo_referencias_tipo",
      "acuerdo_referencias_rol",
      "acuerdo_tema_noticia"
    ),
    skip_absent = TRUE
  )
  schema_label <- "anotacion_v2"
} else {
  schema_label <- "anotacion_v3"
}

escape_md <- function(value) {
  value <- as.character(value)
  value[is.na(value)] <- ""
  gsub("\\|", "\\\\|", gsub("[\r\n]+", " ", value))
}

fmt_pct <- function(value) {
  if (is.na(value)) return("n/d")
  if (abs(value) <= 1) value <- value * 100
  paste0(format(round(value, 1), nsmall = 1), "%")
}

core_fields <- if (schema_v2) {
  c(
    "centralidad_sociologia",
    "tipo_mencion",
    "rol_persona",
    "tema_noticia"
  )
} else {
  c("temas", "referencias_tipo", "referencias_rol")
}
agreement <- rbindlist(lapply(core_fields, function(field) {
  wide <- dcast(
    annotations[estado == "ok"],
    id_url ~ modelo,
    value.var = field,
    fun.aggregate = function(value) paste(value, collapse = " || ")
  )
  comparable <- if (ncol(wide) == 3L) {
    !is.na(wide[[2]]) & !is.na(wide[[3]]) &
      nzchar(wide[[2]]) & nzchar(wide[[3]])
  } else {
    rep(FALSE, nrow(wide))
  }
  agreed <- if (ncol(wide) == 3L) {
    mapply(
      function(first, second) {
        !is.na(first) && !is.na(second) &&
          nzchar(first) && nzchar(second) &&
          identical(first, second)
      },
      wide[[2]], wide[[3]]
    )
  } else {
    rep(FALSE, nrow(wide))
  }
  data.table(
    variable = field,
    documentos = sum(comparable),
    acuerdos_automaticos = sum(agreed),
    desacuerdos_o_faltantes = sum(comparable & !agreed),
    porcentaje_acuerdo = if (sum(comparable)) {
      round(100 * sum(agreed) / sum(comparable), 1)
    } else {
      NA_real_
    }
  )
}))

total_documents <- uniqueN(annotations$id_url)
total_responses <- nrow(annotations)
valid_responses <- sum(annotations$estado == "ok", na.rm = TRUE)
invalid_responses <- sum(
  annotations$estado %in% c("respuesta_invalida", "json_invalido"),
  na.rm = TRUE
)
consensus_documents <- sum(coherence$usar_analisis_consensual, na.rm = TRUE)
threshold <- as.numeric(Sys.getenv("WRAPPED_LLM_COHERENCE_THRESHOLD", "0.75"))
truncated_documents <- uniqueN(annotations[texto_truncado == TRUE, id_url])

sample_lookup <- unique(sample[, .(id_url, fuente, fecha, titulo)])
document_table <- merge(
  coherence,
  sample_lookup,
  by = "id_url",
  all.x = TRUE,
  sort = FALSE
)
setorder(document_table, -usar_analisis_consensual, fuente, fecha, id_url)

report <- c(
  paste0("# Informe de pruebas de anotación LLM — ", year),
  "",
  paste0(
    "**Proyecto:** Sociología en los medios  \n",
    "**Unidad de análisis:** documento periodístico  \n",
     "**Modelos:** dos modelos independientes con el mismo prompt y esquema  \n",
     "**Esquema detectado:** ", schema_label, "  \n",
     "**Estado:** prueba técnica; no es un piloto metodológico ni un resultado final"
  ),
  "",
  "## Resumen ejecutivo",
  "",
  paste0(
    "Se analizaron **", total_documents, " documentos** con **",
    total_responses, " respuestas** (dos por documento). Las respuestas ",
    "registradas como válidas fueron **", valid_responses, "/",
    total_responses, "**; las restantes (", invalid_responses,
    ") requieren corrección del prompt o quedan excluidas del análisis consensual."
  ),
  "",
  paste0(
    "Con el umbral de coherencia configurado, **", consensus_documents,
    " de ", total_documents,
    " documentos** quedan habilitados para análisis consensual automático."
  ),
  "",
  "## Acuerdo automático por variable",
  "",
  "| Variable | Acuerdos | Desacuerdos o faltantes | Acuerdo |",
  "|---|---:|---:|---:|"
)

for (row in seq_len(nrow(agreement))) {
  item <- agreement[row]
  report <- c(
    report,
    paste0(
      "| ", item$variable, " | ", item$acuerdos_automaticos, " de ",
      item$documentos, " | ", item$desacuerdos_o_faltantes, " | ",
      fmt_pct(item$porcentaje_acuerdo), " |"
    )
  )
}

report <- c(
  report,
  "",
  "### Lectura del acuerdo",
  "",
   "- El acuerdo se calcula por variable y solo entre pares válidos.",
  "- Los porcentajes por variable usan únicamente pares donde ambos modelos produjeron respuestas válidas.",
  "- Los desacuerdos se conservan: no se promedian ni se resuelven automáticamente.",
  "- El acuerdo entre modelos indica una condición de uso analítico, no una verdad.",
  "",
  "## Estado de los documentos",
  "",
   "| Documento | Medio | Fecha | Análisis consensual | Variables principales |",
   "|---|---|---|---|---|"
)

for (row in seq_len(nrow(document_table))) {
  item <- document_table[row]
  report <- c(
    report,
    paste0(
      "| ", escape_md(item$id_url), " | ", escape_md(item$fuente), " | ",
      escape_md(item$fecha), " | ",
      ifelse(isTRUE(item$usar_analisis_consensual), "Sí", "No"), " | ",
       ifelse(isTRUE(item$usar_analisis_consensual), "Acuerdo suficiente", "Revisar"),
       " |"
    )
  )
}

report <- c(
  report,
  "",
  "## Criterio de uso",
  "",
  paste0(
   "- `coherencia_documento` es la proporción de acuerdo en las variables principales definidas por el esquema detectado.",
    " El umbral configurado es ", ifelse(
      is.na(threshold),
      "el valor definido en la ejecución",
      paste0(format(threshold, nsmall = 2), " (", fmt_pct(threshold), ")")
    ), "."
  ),
  "- Los análisis consensuales deben usar únicamente documentos con `usar_analisis_consensual == TRUE`.",
  "- Para análisis específicos puede usarse el acuerdo de la variable correspondiente, sin exigir acuerdo total del documento.",
  "- Las referencias que no son personas no reciben un rol.",
  "- No se infiere que una persona sea socióloga si el texto no lo permite.",
  "- La fecha de corte 2026 todavía no está confirmada metodológicamente.",
  if (truncated_documents == 0) {
    "No se registraron documentos truncados."
  } else {
    paste0("Se registraron ", truncated_documents, " documentos truncados; deben interpretarse con cautela.")
  },
  "",
  "## Archivos de trabajo",
  "",
  "- `exportaciones/2026/muestra_llm.csv`: documentos válidos seleccionados.",
  "- `exportaciones/2026/anotaciones_llm.csv`: respuestas individuales de ambos modelos.",
  "- `exportaciones/2026/coherencia_llm.csv`: acuerdos y elegibilidad analítica.",
  "",
  "## Próximo paso",
  "",
  "Congelar el prompt y aplicar la codificación automática al corpus. Informar siempre la cobertura del subconjunto consensual y, cuando sea relevante, comparar con el total de documentos válidos."
)

writeLines(
  report,
  file.path(report_dir, paste0("pruebas_llm_", year, ".md")),
  useBytes = TRUE
)
cat("Informe:", file.path(report_dir, paste0("pruebas_llm_", year, ".md")), "\n")
