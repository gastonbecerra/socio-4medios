# Validación y resumen de respuestas del análisis LLM.
#
# Ejecutar desde la raíz:
#   Rscript src/08_validar_anotaciones_llm.R
#
# Lee las respuestas producidas por src/07_analisis_llm.R, valida su estructura
# y genera data/analisis/llm.json para la aplicación.
# No realiza llamadas a modelos.

suppressPackageStartupMessages({
  library(dplyr)
  library(jsonlite)
  library(purrr)
  library(readr)
  library(tidyr)
})

root <- getwd()

`%||%` <- function(value, fallback) {
  if (is.null(value) || length(value) == 0 ||
      (length(value) == 1 && is.na(value))) {
    fallback
  } else {
    value
  }
}

entity_items <- function(items) {
  if (!is.list(items)) return(list())
  Filter(function(item) is.list(item) && length(item) > 0, items)
}

clean_text <- function(value) {
  value <- as.character(value %||% NA_character_)
  value <- trimws(value)
  if (length(value) == 0 || is.na(value) ||
      tolower(value) %in% c("null", "na", "n/a", "none", "")) {
    NA_character_
  } else {
    value
  }
}

allowed_roles <- c(
  "autor", "experto_consultado", "entrevistado", "persona_citada",
  "protagonista", "persona_mencionada", "otro"
)

normalize_role <- function(value) {
  value <- clean_text(value)
  if (is.na(value) || !value %in% allowed_roles) "otro" else value
}

sample_path <- file.path(root, "data", "llm", "muestra_actual.csv")
responses_path <- file.path(root, "data", "llm", "respuestas_llm.jsonl")
metadata_path <- file.path(root, "data", "llm", "analisis_llm_metadata.json")
output_path <- file.path(root, "data", "analisis", "llm.json")
validation_path <- file.path(root, "data", "llm", "validacion_llm.csv")

required_files <- c(sample_path, responses_path)
if (any(!file.exists(required_files))) {
  stop(
    "Faltan archivos del piloto:\n- ",
    paste(required_files[!file.exists(required_files)], collapse = "\n- "),
    call. = FALSE
  )
}

sample <- read_csv(sample_path, show_col_types = FALSE) %>%
  select(id_url, topic, titulo_revisado, titulo, fuente, fecha, url)

responses <- readLines(responses_path, encoding = "UTF-8", warn = FALSE)

required_top_level <- c(
  "id_url", "sociologos", "instituciones"
)

parse_response <- function(line) {
  envelope <- tryCatch(
    fromJSON(line, simplifyVector = FALSE),
    error = function(...) NULL
  )

  if (is.null(envelope)) {
    return(list(
      id_url = NA_character_,
      estado = "envoltorio_invalido",
      detalle = "La línea no contiene JSON válido.",
      parsed = NULL
    ))
  }

  raw <- envelope$respuesta
  parsed <- tryCatch(
    fromJSON(raw, simplifyVector = FALSE),
    error = function(...) NULL
  )

  if (is.null(parsed)) {
    return(list(
      id_url = as.character(envelope$id_url %||% NA_character_),
      estado = "respuesta_invalida",
      detalle = "La respuesta del modelo no contiene JSON válido.",
      parsed = NULL
    ))
  }

  missing <- setdiff(required_top_level, names(parsed))
  id_matches <- identical(
    as.character(parsed$id_url %||% ""),
    as.character(envelope$id_url %||% "")
  )

  if (length(missing) > 0) {
    estado <- "campos_faltantes"
    detalle <- paste("Faltan:", paste(missing, collapse = ", "))
  } else if (!id_matches) {
    estado <- "id_url_no_coincide"
    detalle <- "El id_url de la respuesta no coincide con el envoltorio."
  } else if (!all(vapply(
    parsed[required_top_level[-1]],
    is.list,
    logical(1)
  ))) {
    estado <- "tipos_invalidos"
    detalle <- "Las listas sociologos e instituciones deben ser arrays."
  } else {
    estado <- "valida"
    detalle <- ""
  }

  list(
    id_url = as.character(envelope$id_url %||% NA_character_),
    estado = estado,
    detalle = detalle,
    parsed = if (estado == "valida") parsed else NULL
  )
}

parsed_responses <- lapply(responses, parse_response)

validation <- tibble(
  id_url = vapply(parsed_responses, `[[`, character(1), "id_url"),
  estado = vapply(parsed_responses, `[[`, character(1), "estado"),
  detalle = vapply(parsed_responses, `[[`, character(1), "detalle")
) %>%
  left_join(sample %>% select(id_url), by = "id_url") %>%
  mutate(
    estado = if_else(
      is.na(id_url),
      "id_url_ausente",
      estado
    )
  )

valid_ids <- validation %>%
  filter(estado == "valida") %>%
  pull(id_url)

valid_parsed <- map(valid_ids, function(id_url) {
  candidates <- which(vapply(
    parsed_responses,
    function(result) {
      result$estado == "valida" && identical(result$id_url, id_url)
    },
    logical(1)
  ))
  if (length(candidates) == 0) NULL else parsed_responses[[candidates[[1]]]]
}) %>%
  compact()

valid_ids <- valid_ids[vapply(valid_ids, function(id_url) {
  any(vapply(valid_parsed, function(result) {
    identical(result$id_url, id_url)
  }, logical(1)))
}, logical(1))]

if (length(valid_parsed) == 0) {
  stop(
    "No hay respuestas válidas. Se escribió igualmente la validación en ",
    validation_path,
    call. = FALSE
  )
}

sociologos <- map2_dfr(valid_parsed, valid_ids, function(result, id_url) {
  items <- entity_items(result$parsed$sociologos)
  if (length(items) == 0) {
    return(tibble(
      id_url = character(),
      nombre = character(),
      roles = character()
    ))
  }
  map_dfr(items, function(item) {
    tibble(
      id_url = id_url,
      nombre = clean_text(item$nombre),
      roles = paste(
        unique(vapply(
          unlist(item$roles %||% list()),
          normalize_role,
          character(1)
        )),
        collapse = " | "
      )
    )
  })
}) %>%
  filter(!is.na(nombre), nzchar(trimws(nombre)))

roles <- sociologos %>%
  separate_rows(roles, sep = " \\| ") %>%
  filter(!is.na(roles), nzchar(trimws(roles))) %>%
  distinct(id_url, rol = roles) %>%
  count(rol, name = "frecuencia", sort = TRUE)

sociologos_frecuencia <- sociologos %>%
  distinct(id_url, nombre) %>%
  count(nombre, name = "frecuencia", sort = TRUE)

instituciones <- map2_dfr(valid_parsed, valid_ids, function(result, id_url) {
  items <- entity_items(result$parsed$instituciones)
  if (length(items) == 0) {
    return(tibble(
      id_url = character(),
      nombre = character(),
      vinculo = character()
    ))
  }
  map_dfr(items, function(item) {
    tibble(
      id_url = id_url,
      nombre = clean_text(item$nombre),
      vinculo = clean_text(item$vinculo)
    )
  })
}) %>%
  filter(!is.na(nombre), nzchar(trimws(nombre))) %>%
  distinct(id_url, nombre) %>%
  count(nombre, name = "frecuencia", sort = TRUE)

metadata <- if (file.exists(metadata_path)) {
  fromJSON(metadata_path, simplifyVector = FALSE)
} else {
  list()
}

llm_result <- list(
  estado = "analisis_parseado",
  modelo = metadata$modelo %||% NA_character_,
  prompt_version = metadata$prompt_version %||% "anotacion_llm_v3",
  documentos_muestra = nrow(sample),
  documentos_validos = length(valid_parsed),
  respuestas_validas = length(valid_parsed),
  documentos = sample %>%
    filter(id_url %in% valid_ids) %>%
    transmute(
      id_url,
      topic,
      titulo_revisado,
      titulo,
      fuente,
      fecha = as.character(fecha),
      url
    ),
  dimensiones = list(
    sociologos = sociologos_frecuencia,
    roles = roles,
    instituciones = instituciones
  )
)

dir.create(dirname(output_path), recursive = TRUE, showWarnings = FALSE)
write_csv(validation, validation_path, na = "")
write_json(
  llm_result,
  output_path,
  pretty = TRUE,
  auto_unbox = TRUE,
  na = "null"
)
