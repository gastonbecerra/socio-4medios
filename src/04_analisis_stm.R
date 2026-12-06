# Ajuste y resumen del modelo STM de una edición.
#
# Ejecutar desde la raíz del proyecto:
#   Rscript src/04_analisis_stm.R
#
# A diferencia de los scripts de visualización, este script SÍ ajusta el
# modelo. Usa los párrafos y la configuración del proyecto fuente, guarda allí
# las salidas del modelo y luego genera un informe local para la edición.
#
# Después de ejecutarlo hay que volver a ejecutar:
#   Rscript src/02_preparar_documentos.R
# porque ese script incorpora las nuevas asignaciones STM al snapshot local.

suppressPackageStartupMessages({
  library(dplyr)
  library(jsonlite)
  library(readr)
  library(stringr)
})

root <- getwd()
year <- as.integer(Sys.getenv("WRAPPED_YEAR", "2026"))
model_id <- Sys.getenv("WRAPPED_TOPIC_MODEL", "sin_parrafos_mencion")
source_root <- Sys.getenv(
  "WRAPPED_SOURCE_PATH",
  unset = file.path("..", "diarios-sociologia")
)

fail <- function(...) {
  stop(paste0(...), call. = FALSE)
}

if (is.na(year)) {
  fail("WRAPPED_YEAR debe ser un año válido.")
}

config_path <- file.path(source_root, "config.R")
model_function_path <- file.path(source_root, "R", "topic_model.R")

if (!file.exists(config_path)) {
  fail("No existe la configuración del proyecto fuente: ", config_path)
}
if (!file.exists(model_function_path)) {
  fail("No existe la función STM del proyecto fuente: ", model_function_path)
}

# La configuración y la función se ejecutan desde el proyecto fuente para
# conservar exactamente sus stopwords, semilla, K y reglas de modelado.
source(config_path, local = .GlobalEnv)
source(model_function_path, local = .GlobalEnv)

# config.R usa rutas relativas al directorio de trabajo del proyecto fuente.
# Como este script se ejecuta desde socio-medios-wrapped, las convertimos a
# rutas absolutas para no depender del directorio de ejecución.
OUTPUT_DIR <- file.path(source_root, OUTPUT_DIR)

if (!model_id %in% names(MODELOS_STM)) {
  fail(
    "WRAPPED_TOPIC_MODEL no está definido en MODELOS_STM: ",
    model_id
  )
}

model_config <- MODELOS_STM[[model_id]]
parrafos_path <- file.path(OUTPUT_DIR, "parrafos.csv")
parrafos_filtrados_path <- file.path(OUTPUT_DIR, "parrafos_filtrados.csv")
model_output_dir <- file.path(
  OUTPUT_DIR,
  model_config$directorio
)

if (!file.exists(parrafos_path)) {
  fail("No existe el corpus de párrafos: ", parrafos_path)
}
if (!file.exists(parrafos_filtrados_path)) {
  fail("No existe el corpus filtrado: ", parrafos_filtrados_path)
}

ajustar_stm(
  parrafos_path = parrafos_path,
  parrafos_filtrados_path = parrafos_filtrados_path,
  output_dir = model_output_dir,
  k = TOPIC_MODEL_K,
  seed = TOPIC_MODEL_SEED,
  stopwords_custom = TOPIC_STOPWORDS,
  excluir_parrafos_mencion = model_config$excluir_parrafos_mencion
)

assignments_path <- file.path(model_output_dir, "documentos_topicos.csv")
terms_path <- file.path(model_output_dir, "topicos.csv")
labels_path <- file.path(model_output_dir, "topicos_labels.csv")

required_outputs <- c(assignments_path, terms_path, labels_path)
if (any(!file.exists(required_outputs))) {
  fail(
    "El ajuste STM no produjo todas las salidas requeridas:\n- ",
    paste(required_outputs[!file.exists(required_outputs)], collapse = "\n- ")
  )
}

assignments <- read_csv(assignments_path, show_col_types = FALSE)
terms <- read_csv(terms_path, show_col_types = FALSE)

required_assignments <- c(
  "id_url", "topic_dominante", "label_topic_dominante"
)
required_terms <- c("topic", "term", "beta")

missing_assignments <- setdiff(required_assignments, names(assignments))
missing_terms <- setdiff(required_terms, names(terms))

if (length(missing_assignments) > 0) {
  fail(
    "Faltan columnas en documentos_topicos.csv: ",
    paste(missing_assignments, collapse = ", ")
  )
}
if (length(missing_terms) > 0) {
  fail(
    "Faltan columnas en topicos.csv: ",
    paste(missing_terms, collapse = ", ")
  )
}

terms <- terms %>%
  transmute(
    topic = as.integer(topic),
    term = as.character(term),
    beta = as.numeric(beta)
  ) %>%
  filter(!is.na(topic), !is.na(term), nzchar(term), !is.na(beta)) %>%
  arrange(topic, desc(beta), term)

top_terms <- terms %>%
  group_by(topic) %>%
  slice_head(n = 5) %>%
  ungroup()

terms_by_topic <- top_terms %>%
  group_by(topic) %>%
  summarise(
    terms_5 = paste(term, collapse = ", "),
    .groups = "drop"
  )

with_topic <- assignments %>%
  filter(!is.na(topic_dominante))

topics <- with_topic %>%
  count(
    topic = as.integer(topic_dominante),
    label = as.character(label_topic_dominante),
    name = "noticias"
  ) %>%
  mutate(porcentaje = round(100 * noticias / sum(noticias), 2)) %>%
  left_join(terms_by_topic, by = "topic") %>%
  arrange(desc(noticias), topic)

as_records <- function(data) {
  lapply(seq_len(nrow(data)), function(i) as.list(data[i, ]))
}

result <- list(
  edition_year = year,
  model = model_id,
  unit = "documento",
  denominator = nrow(with_topic),
  documentos_sin_topic = nrow(assignments) - nrow(with_topic),
  model_output_dir = model_output_dir,
  dominant_topics = as_records(topics),
  topic_terms = as_records(top_terms)
)

output_dir <- file.path(root, "informes")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
output <- file.path(output_dir, paste0("analisis_stm_", year, ".json"))

writeLines(
  toJSON(result, pretty = TRUE, auto_unbox = TRUE, na = "null"),
  output,
  useBytes = TRUE
)

invisible(fromJSON(output))
cat("Modelo STM ajustado.\n")
cat("Salida del modelo:", model_output_dir, "\n")
cat("Informe STM:", output, "\n")
