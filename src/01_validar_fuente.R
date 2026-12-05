# Validación e informe inicial de una edición de Sociología en los medios.
#
# Ejecutar desde la raíz del proyecto:
#   $env:WRAPPED_PERIOD_TO = "2026-11-10"
#   $env:WRAPPED_CUTOFF_DATE = "2026-12-04"
#   Rscript src/01_validar_fuente.R
#
# La fuente se resuelve mediante WRAPPED_SOURCE_PATH. Si no está definida,
# se usa ../diarios-sociologia como ruta relativa al directorio de ejecución.

suppressPackageStartupMessages({
  library(data.table)
  library(jsonlite)
})

fail <- function(...) {
  stop(paste0(...), call. = FALSE)
}

project_root <- getwd()
source_root <- Sys.getenv(
  "WRAPPED_SOURCE_PATH",
  unset = file.path("..", "diarios-sociologia")
)

edition_year <- as.integer(Sys.getenv("WRAPPED_YEAR", "2026"))
period_from <- Sys.getenv(
  "WRAPPED_PERIOD_FROM",
  unset = sprintf("%04d-01-01", edition_year)
)
period_to <- Sys.getenv("WRAPPED_PERIOD_TO", unset = "")
cutoff_date <- Sys.getenv("WRAPPED_CUTOFF_DATE", unset = "")
model_id <- Sys.getenv("WRAPPED_TOPIC_MODEL", "sin_parrafos_mencion")

if (is.na(edition_year)) {
  fail("WRAPPED_YEAR debe ser un año válido.")
}
if (!nzchar(period_to)) {
  fail("Falta WRAPPED_PERIOD_TO. La fecha de corte no debe inferirse.")
}
if (!nzchar(cutoff_date)) {
  fail("Falta WRAPPED_CUTOFF_DATE. La fecha de corte debe ser explícita.")
}

parse_date <- function(value, label) {
  result <- as.Date(value)
  if (is.na(result)) {
    fail(label, " no es una fecha válida: ", value)
  }
  result
}

from_date <- parse_date(period_from, "WRAPPED_PERIOD_FROM")
to_date <- parse_date(period_to, "WRAPPED_PERIOD_TO")
cut_date <- parse_date(cutoff_date, "WRAPPED_CUTOFF_DATE")

if (from_date > to_date) {
  fail("WRAPPED_PERIOD_FROM no puede ser posterior a WRAPPED_PERIOD_TO.")
}
if (to_date > cut_date) {
  fail("WRAPPED_PERIOD_TO no puede ser posterior a WRAPPED_CUTOFF_DATE.")
}

relative_inputs <- c(
  "data/entradas.csv",
  "data/parrafos.csv",
  "data/parrafos_filtrados.csv",
  "data/documentos_sociologia.csv",
  file.path("data", "modelos", model_id, "documentos_topicos.csv"),
  file.path("data", "modelos", model_id, "topicos.csv"),
  file.path("data", "modelos", model_id, "topicos_labels.csv")
)
absolute_inputs <- file.path(source_root, relative_inputs)
missing_inputs <- relative_inputs[!file.exists(absolute_inputs)]

if (length(missing_inputs) > 0) {
  fail(
    "Faltan insumos en el proyecto fuente:\n- ",
    paste(missing_inputs, collapse = "\n- ")
  )
}

read_csv <- function(relative_path) {
  fread(
    file.path(source_root, relative_path),
    na.strings = c("NA", ""),
    encoding = "UTF-8"
  )
}

entradas <- read_csv("data/entradas.csv")
parrafos <- read_csv("data/parrafos.csv")
parrafos_filtrados <- read_csv("data/parrafos_filtrados.csv")
documentos <- read_csv("data/documentos_sociologia.csv")
documentos_topicos <- read_csv(
  file.path("data", "modelos", model_id, "documentos_topicos.csv")
)
topicos <- read_csv(file.path("data", "modelos", model_id, "topicos.csv"))
topicos_labels <- read_csv(
  file.path("data", "modelos", model_id, "topicos_labels.csv")
)

required_columns <- list(
  entradas = c(
    "id_url", "tipo", "fuente", "titulo", "url", "fecha",
    "status_parseo", "texto", "n_palabras"
  ),
  parrafos = c(
    "id_url", "fuente", "fecha", "orden_parrafo", "parrafo"
  ),
  parrafos_filtrados = c(
    "id_url", "id_parrafo", "fuente", "fecha", "orden_parrafo",
    "parrafo", "n_menciones"
  ),
  documentos = c(
    "id_url", "fuente", "fecha", "titulo", "url", "n_parrafos",
    "n_parrafos_mencion", "texto_documento", "n_palabras_documento"
  ),
  documentos_topicos = c(
      "id_url", "fuente", "fecha", "topic_dominante",
      "peso_dominante", "label_topic_dominante", "titulo", "url",
      sprintf("topic_%d", 1:15)
  ),
  topicos = c("topic", "term", "beta"),
  topicos_labels = c("topic", "label")
)

tables <- list(
  entradas = entradas,
  parrafos = parrafos,
  parrafos_filtrados = parrafos_filtrados,
  documentos = documentos,
  documentos_topicos = documentos_topicos,
  topicos = topicos,
  topicos_labels = topicos_labels
)

missing_columns <- unlist(
  lapply(names(required_columns), function(table_name) {
    absent <- setdiff(required_columns[[table_name]], names(tables[[table_name]]))
    if (length(absent) == 0) {
      return(character())
    }
    paste0(table_name, ": ", paste(absent, collapse = ", "))
  })
)

if (length(missing_columns) > 0) {
  fail(
    "Faltan columnas requeridas:\n- ",
    paste(missing_columns, collapse = "\n- ")
  )
}

entradas[, fecha_date := as.Date(as.character(fecha))]
entradas_periodo <- entradas[
  !is.na(fecha_date) &
    fecha_date >= from_date &
    fecha_date <= to_date
]

ids_mencion <- unique(parrafos_filtrados$id_url)
ids_topicos <- unique(documentos_topicos$id_url)

texto_disponible <- !is.na(entradas_periodo$texto) &
  nzchar(trimws(as.character(entradas_periodo$texto)))
estado_ok <- !is.na(entradas_periodo$status_parseo) &
  entradas_periodo$status_parseo == "ok"
tipo_noticia <- !is.na(entradas_periodo$tipo) &
  entradas_periodo$tipo == "noticia"
con_mencion <- entradas_periodo$id_url %in% ids_mencion
duplicado <- duplicated(entradas_periodo$id_url)

valida <- tipo_noticia &
  texto_disponible &
  estado_ok &
  con_mencion &
  !duplicado
ids_validos <- entradas_periodo$id_url[valida]

count_by <- function(table, column) {
  values <- table[, .N, by = c(column)][order(-N)]
  lapply(seq_len(nrow(values)), function(i) {
    list(
      valor = as.character(values[[column]][i]),
      cantidad = as.integer(values$N[i])
    )
  })
}

quality <- list(
  entradas_total = nrow(entradas),
  entradas_periodo = nrow(entradas_periodo),
  entradas_periodo_por_tipo = count_by(entradas_periodo, "tipo"),
  entradas_periodo_por_status = count_by(entradas_periodo, "status_parseo"),
  entradas_periodo_con_texto = sum(texto_disponible),
  entradas_periodo_status_ok = sum(estado_ok),
  entradas_periodo_tipo_noticia = sum(tipo_noticia),
  entradas_periodo_con_mencion = sum(con_mencion),
  entradas_periodo_duplicadas = sum(duplicado),
  documentos_mencion_fuera_indice = sum(!ids_mencion %in% entradas$id_url),
  documentos_sociologia_total = nrow(documentos),
  documentos_topicos_total = nrow(documentos_topicos),
  parrafos_total = nrow(parrafos),
  parrafos_mencion = nrow(parrafos_filtrados),
  documentos_validos = sum(valida),
  documentos_excluidos_periodo = sum(!valida),
  rango_fechas_entradas = list(
    desde = as.character(min(entradas$fecha_date, na.rm = TRUE)),
    hasta = as.character(max(entradas$fecha_date, na.rm = TRUE))
  ),
  cobertura_topic_model = list(
    documentos_validos = length(ids_validos),
    documentos_con_topicos = sum(ids_validos %in% ids_topicos),
    documentos_sin_topicos = sum(!ids_validos %in% ids_topicos)
  )
)

metadata <- list(
  edition_year = edition_year,
  period_from = as.character(from_date),
  period_to = as.character(to_date),
  cutoff_date = as.character(cut_date),
  topic_model = model_id,
  source_inputs = relative_inputs,
  validation_script = "src/01_validar_fuente.R",
  quality = quality
)

output_dir <- file.path(project_root, "informes")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
output_file <- file.path(
  output_dir,
  sprintf("validacion_%s.json", edition_year)
)

writeLines(
  toJSON(metadata, pretty = TRUE, auto_unbox = TRUE, na = "null"),
  output_file,
  useBytes = TRUE
)

cat("Validación completada.\n")
cat("Documentos válidos:", quality$documentos_validos, "\n")
cat("Informe:", output_file, "\n")
