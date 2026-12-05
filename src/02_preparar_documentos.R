# Preparación de documentos válidos para una edición.
#
# Ejecutar después de src/01_validar_fuente.R y desde la raíz del proyecto:
#   Rscript src/02_preparar_documentos.R
#
# Variables requeridas:
#   WRAPPED_YEAR
#   WRAPPED_PERIOD_TO
#   WRAPPED_CUTOFF_DATE
#
# Variable opcional:
#   WRAPPED_SOURCE_PATH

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
if (!nzchar(period_to) || !nzchar(cutoff_date)) {
  fail("WRAPPED_PERIOD_TO y WRAPPED_CUTOFF_DATE son obligatorias.")
}

from_date <- as.Date(period_from)
to_date <- as.Date(period_to)
cut_date <- as.Date(cutoff_date)

if (any(is.na(c(from_date, to_date, cut_date)))) {
  fail("Las fechas de la edición deben usar el formato YYYY-MM-DD.")
}
if (from_date > to_date || to_date > cut_date) {
  fail("El orden de fechas debe ser period_from <= period_to <= cutoff_date.")
}

validation_file <- file.path(
  project_root,
  "informes",
  sprintf("validacion_%s.json", edition_year)
)
if (!file.exists(validation_file)) {
  fail(
    "No existe ", validation_file,
    ". Ejecutar primero src/01_validar_fuente.R."
  )
}

read_source <- function(relative_path) {
  path <- file.path(source_root, relative_path)
  if (!file.exists(path)) {
    fail("No existe el insumo: ", relative_path)
  }
  fread(path, na.strings = c("NA", ""), encoding = "UTF-8")
}

entradas <- read_source("data/entradas.csv")
parrafos_filtrados <- read_source("data/parrafos_filtrados.csv")
documentos <- read_source("data/documentos_sociologia.csv")
documentos_topicos <- read_source(
  file.path("data", "modelos", model_id, "documentos_topicos.csv")
)

required <- list(
  entradas = c(
    "id_url", "tipo", "fuente", "fecha", "titulo", "url",
    "status_parseo", "texto", "n_palabras"
  ),
  parrafos_filtrados = c(
    "id_url", "n_menciones"
  ),
  documentos = c(
    "id_url", "n_parrafos", "n_parrafos_mencion",
    "texto_documento", "n_palabras_documento"
  ),
  documentos_topicos = c(
    "id_url", "topic_dominante", "peso_dominante",
    "label_topic_dominante", sprintf("topic_%d", 1:15)
  )
)

tables <- list(
  entradas = entradas,
  parrafos_filtrados = parrafos_filtrados,
  documentos = documentos,
  documentos_topicos = documentos_topicos
)

missing <- unlist(lapply(names(required), function(name) {
  absent <- setdiff(required[[name]], names(tables[[name]]))
  if (length(absent) == 0) {
    return(character())
  }
  paste0(name, ": ", paste(absent, collapse = ", "))
}))

if (length(missing) > 0) {
  fail("Faltan columnas requeridas:\n- ", paste(missing, collapse = "\n- "))
}

entradas[, fecha_date := as.Date(as.character(fecha))]
ids_mencion <- unique(parrafos_filtrados$id_url)
entradas_periodo <- entradas[
  !is.na(fecha_date) &
    fecha_date >= from_date &
    fecha_date <= to_date &
    tipo == "noticia" &
    status_parseo == "ok" &
    !is.na(texto) &
    nzchar(trimws(as.character(texto))) &
    id_url %in% ids_mencion
]

entradas_periodo <- entradas_periodo[!duplicated(id_url)]

if (nrow(entradas_periodo) == 0) {
  fail("No hay documentos válidos para el período seleccionado.")
}

ids_validos <- entradas_periodo$id_url

menciones <- parrafos_filtrados[
  id_url %in% ids_validos,
  .(
    n_parrafos_mencion = .N,
    n_menciones = sum(ifelse(is.na(n_menciones), 0, n_menciones))
  ),
  by = id_url
]

doc_fields <- documentos[
  id_url %in% ids_validos,
  .(
    id_url,
    n_parrafos_documento = n_parrafos,
    n_parrafos_mencion_documento = n_parrafos_mencion,
    texto_documento,
    n_palabras_documento
  )
]

topic_cols <- grep("^topic_[0-9]+$", names(documentos_topicos), value = TRUE)
topic_fields <- documentos_topicos[
  id_url %in% ids_validos,
  c(
    "id_url",
    "topic_dominante",
    "peso_dominante",
    "label_topic_dominante",
    topic_cols
  ),
  with = FALSE
]

wrapped <- entradas_periodo[
  ,
  .(
    id_url,
    tipo,
    fuente,
    fecha = as.character(fecha_date),
    titulo,
    url,
    status_parseo,
    n_palabras = as.numeric(n_palabras),
    texto
  )
]

wrapped <- merge(wrapped, doc_fields, by = "id_url", all.x = TRUE)
wrapped <- merge(wrapped, menciones, by = "id_url", all.x = TRUE)
wrapped <- merge(wrapped, topic_fields, by = "id_url", all.x = TRUE)

wrapped[, n_parrafos := n_parrafos_documento]
wrapped[
  is.na(n_parrafos_mencion),
  n_parrafos_mencion := n_parrafos_mencion_documento
]
wrapped[
  is.na(n_parrafos_mencion),
  n_parrafos_mencion := 0L
]
wrapped[is.na(n_menciones), n_menciones := 0L]
wrapped[
  !is.na(n_palabras_documento),
  n_palabras := as.numeric(n_palabras_documento)
]
wrapped[, `:=`(
  es_noticia_valida = TRUE,
  tiene_texto = TRUE,
  tiene_mencion = TRUE,
  tema_stm = label_topic_dominante
)]

setorder(wrapped, fecha, fuente, id_url)

output_dir <- file.path(
  project_root,
  "exportaciones",
  as.character(edition_year)
)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

output_columns <- c(
  "id_url", "tipo", "fuente", "fecha", "titulo", "url",
  "status_parseo", "n_palabras", "n_parrafos", "n_parrafos_mencion",
  "n_menciones", "es_noticia_valida", "tiene_texto", "tiene_mencion",
  "tema_stm", "topic_dominante", "peso_dominante",
  "label_topic_dominante", topic_cols, "texto", "texto_documento"
)
output_columns <- unique(output_columns[output_columns %in% names(wrapped)])

fwrite(
  wrapped[, ..output_columns],
  file.path(output_dir, "documentos_wrapped.csv"),
  bom = TRUE
)

metrics <- list(
  edition_year = edition_year,
  period_from = as.character(from_date),
  period_to = as.character(to_date),
  cutoff_date = as.character(cut_date),
  generated_by = "src/02_preparar_documentos.R",
  source_inputs = c(
    "data/entradas.csv",
    "data/parrafos_filtrados.csv",
    "data/documentos_sociologia.csv",
    paste0("data/modelos/", model_id, "/documentos_topicos.csv")
  ),
  filters = list(
    tipo = "noticia",
    status_parseo = "ok",
    require_text = TRUE,
    require_mention = TRUE
  ),
  topic_model = model_id,
  total_noticias = nrow(wrapped),
  total_medios = uniqueN(wrapped$fuente),
  total_parrafos = sum(wrapped$n_parrafos, na.rm = TRUE),
  total_parrafos_mencion = sum(wrapped$n_parrafos_mencion, na.rm = TRUE),
  total_menciones = sum(wrapped$n_menciones, na.rm = TRUE),
  documentos_con_topic = sum(!is.na(wrapped$topic_dominante)),
  documentos_sin_topic = sum(is.na(wrapped$topic_dominante)),
  rango_fechas = list(
    desde = min(wrapped$fecha),
    hasta = max(wrapped$fecha)
  )
)

writeLines(
  toJSON(metrics, pretty = TRUE, auto_unbox = TRUE, na = "null"),
  file.path(output_dir, "metricas.json"),
  useBytes = TRUE
)

cat("Documentos preparados:", nrow(wrapped), "\n")
cat("Exportación:", output_dir, "\n")
