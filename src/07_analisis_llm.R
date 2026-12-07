# Piloto de análisis LLM sobre tópicos seleccionados.
#
# Ejecutar desde la raíz:
#   $env:WRAPPED_LLM_PILOT_N = "5"
#   Rscript src/07_analisis_llm.R
#
# El script selecciona N documentos elegibles y los envía a un único modelo
# mediante ellmer.
# No procesa todos los documentos del corpus.
#
# La salida contiene respuestas crudas y metadatos, pero todavía no es un
# resultado analítico listo para la aplicación. La validación y el resumen
# ocurren en src/08_validar_anotaciones_llm.R.

suppressPackageStartupMessages({
  library(ellmer)
  library(jsonlite)
  library(readr)
  library(dplyr)
})

root <- getwd()

`%||%` <- function(value, fallback) {
  if (is.null(value) || length(value) == 0) {
    fallback
  } else {
    value
  }
}

source_sample_path <- file.path(root, "data", "llm", "muestra_disponible.csv")
sample_path <- file.path(root, "data", "llm", "muestra_actual.csv")
prompt_path <- file.path(root, "src", "anotacion_llm.md")
output_dir <- file.path(root, "data", "llm")
responses_path <- file.path(output_dir, "respuestas_llm.jsonl")
metadata_path <- file.path(output_dir, "analisis_llm_metadata.json")

pilot_n <- as.integer(Sys.getenv("WRAPPED_LLM_PILOT_N", "5"))
sample_mode <- Sys.getenv("WRAPPED_LLM_SAMPLE_MODE", "first")
sample_seed <- as.integer(Sys.getenv("WRAPPED_LLM_SAMPLE_SEED", "20261206"))
retry_only <- tolower(Sys.getenv("WRAPPED_LLM_RETRY_ONLY", "false")) == "true"
model <- Sys.getenv("WRAPPED_LLM_MODEL", "")

if (is.na(pilot_n) || pilot_n < 1) {
  stop("WRAPPED_LLM_PILOT_N debe ser un entero positivo.", call. = FALSE)
}
if (!sample_mode %in% c("first", "random")) {
  stop("WRAPPED_LLM_SAMPLE_MODE debe ser 'first' o 'random'.", call. = FALSE)
}
if (is.na(sample_seed)) {
  stop("WRAPPED_LLM_SAMPLE_SEED debe ser un entero.", call. = FALSE)
}

read_env <- function(path) {
  if (!file.exists(path)) {
    stop("No existe el archivo de configuración: ", path, call. = FALSE)
  }

  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  values <- list()

  for (line in lines) {
    line <- trimws(line)
    if (!nzchar(line) || startsWith(line, "#")) next

    parts <- strsplit(line, "=", fixed = TRUE)[[1]]
    if (length(parts) < 2) next

    key <- trimws(parts[[1]])
    value <- trimws(paste(parts[-1], collapse = "="))
    value <- sub('^"(.*)"$', "\\1", value)
    value <- sub("^'(.*)'$", "\\1", value)
    values[[key]] <- value
  }

  values
}

env <- read_env(file.path(root, ".env"))
api_key <- Sys.getenv("LLM_API_KEY", env$LLM_API_KEY %||% "")
endpoint <- Sys.getenv(
  "LLM_ENDPOINT",
  env$LLM_ENDPOINT %||% "https://openrouter.ai/api/v1"
)
model <- if (nzchar(model)) {
  model
} else {
  Sys.getenv("LLM_MODEL2", env$LLM_MODEL2 %||% "openai/gpt-4o-mini")
}

if (!nzchar(api_key)) {
  stop("No se encontró LLM_API_KEY en .env ni en el entorno.", call. = FALSE)
}

if (!file.exists(source_sample_path)) {
  stop("No existe la muestra base: ", source_sample_path, call. = FALSE)
}
if (!file.exists(prompt_path)) {
  stop("No existe el prompt: ", prompt_path, call. = FALSE)
}

source_sample <- read_csv(source_sample_path, show_col_types = FALSE)
previous_sample <- if (file.exists(sample_path)) {
  read_csv(sample_path, show_col_types = FALSE)
} else {
  source_sample[0, ]
}
previous_sample_ids <- previous_sample$id_url
available_sample <- source_sample %>%
  filter(!id_url %in% previous_sample_ids)

if (retry_only) {
  new_sample <- source_sample[0, ]
} else if (sample_mode == "random") {
  set.seed(sample_seed)
  new_sample <- available_sample %>%
    slice_sample(n = min(pilot_n, nrow(available_sample)))
} else {
  new_sample <- available_sample %>%
    arrange(topic, rank) %>%
    slice_head(n = min(pilot_n, nrow(available_sample)))
}
sample <- bind_rows(previous_sample, new_sample) %>%
  distinct(id_url, .keep_all = TRUE) %>%
  arrange(topic, rank)

prompt <- paste(readLines(prompt_path, encoding = "UTF-8"), collapse = "\n")

read_previous <- function(path) {
  if (!file.exists(path)) return(list())

  lines <- readLines(path, encoding = "UTF-8", warn = FALSE)
  previous <- lapply(lines, function(line) {
    tryCatch(
      fromJSON(line, simplifyVector = FALSE),
      error = function(...) NULL
    )
  })

  Filter(function(result) {
    !is.null(result) &&
      identical(result$estado, "recibido") &&
      !is.null(result$id_url)
  }, previous)
}

make_chat <- function() {
  ellmer::chat_openai_compatible(
    base_url = endpoint,
    name = "OpenRouter",
    system_prompt = prompt,
    credentials = function() paste0("Bearer ", api_key),
    model = model,
    api_headers = c(
      Authorization = paste0("Bearer ", api_key),
      `HTTP-Referer` = "https://recursossociologicos.ar",
      `X-Title` = "Sociología en los medios"
    ),
    echo = "none"
  )
}

request_text <- function(row) {
  paste0(
    "id_url: ", row$id_url, "\n\n",
    "TÍTULO:\n", row$titulo, "\n\n",
    "TEXTO:\n", row$texto
  )
}

run_one <- function(row) {
  started_at <- format(Sys.time(), "%Y-%m-%dT%H:%M:%S%z")

  result <- tryCatch({
    chat <- make_chat()
    response <- chat$chat(request_text(row))
    list(
      estado = "recibido",
      respuesta = as.character(response),
      error = NULL
    )
  }, error = function(error) {
    list(
      estado = "error",
      respuesta = NULL,
      error = conditionMessage(error)
    )
  })

  c(
    list(
      id_url = row$id_url,
      topic = row$topic,
      rank = row$rank,
      modelo = model,
      iniciado = started_at
    ),
    result
  )
}

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
write_csv(sample, sample_path, na = "")
previous <- read_previous(responses_path)
previous_ids <- vapply(previous, `[[`, character(1), "id_url")
pending <- sample %>%
  filter(!id_url %in% previous_ids)

new_results <- if (nrow(pending) > 0) {
  lapply(seq_len(nrow(pending)), function(i) run_one(pending[i, ]))
} else {
  list()
}
results <- c(previous, new_results)

writeLines(
  vapply(
    results,
    function(result) toJSON(result, auto_unbox = TRUE, na = "null"),
    character(1)
  ),
  responses_path,
  useBytes = TRUE
)

write_json(
  list(
    modelo = model,
    endpoint = endpoint,
    prompt = "src/anotacion_llm.md",
    prompt_version = "anotacion_llm_v3",
    limite_solicitudes = pilot_n,
    modo_muestra = sample_mode,
    semilla_muestra = sample_seed,
    solicitudes_enviadas = nrow(sample),
    solicitudes_ejecutadas = nrow(pending),
    respuestas_recibidas = sum(vapply(results, function(x) x$estado == "recibido", logical(1))),
    respuestas_con_error = sum(vapply(results, function(x) x$estado == "error", logical(1))),
    muestra = "data/llm/muestra_actual.csv"
  ),
  metadata_path,
  pretty = TRUE,
  auto_unbox = TRUE,
  na = "null"
)

cat(
  "Solicitudes:", nrow(sample), "\n",
  "Modelo:", model, "\n",
  "Respuestas:", responses_path, "\n"
)
