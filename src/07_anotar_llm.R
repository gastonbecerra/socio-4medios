# Pruebas de anotación con dos modelos de OpenRouter.
#
# Ejecutar desde la raíz del proyecto:
#   $env:WRAPPED_YEAR = "2026"
#   $env:WRAPPED_LLM_N = "10"
#   Rscript src/07_anotar_llm.R
#
# La API key se lee de .env y nunca se escribe en las salidas.

suppressPackageStartupMessages({
  library(data.table)
  library(jsonlite)
  library(httr2)
})

fail <- function(...) {
  stop(paste0(...), call. = FALSE)
}

`%||%` <- function(value, fallback) {
  if (is.null(value)) fallback else value
}

load_env_file <- function(path) {
  if (!file.exists(path)) {
    fail("No existe ", path)
  }

  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  values <- character()

  for (line in lines) {
    line <- trimws(line)
    if (!nzchar(line) || startsWith(line, "#")) {
      next
    }
    match <- regexec("^([^=[:space:]]+)[[:space:]]*=(.*)$", line)
    parts <- regmatches(line, match)[[1]]
    if (length(parts) != 3) {
      next
    }
    value <- trimws(parts[3])
    if (nchar(value) >= 2) {
      first <- substr(value, 1, 1)
      last <- substr(value, nchar(value), nchar(value))
      if ((first == "\"" && last == "\"") ||
          (first == "'" && last == "'")) {
        value <- substr(value, 2, nchar(value) - 1)
      }
    }
    values[parts[2]] <- value
  }
  values
}

env_file <- file.path(getwd(), ".env")
env_values <- load_env_file(env_file)

get_env <- function(name, default = "") {
  override <- Sys.getenv(name, unset = "")
  if (nzchar(override)) {
    return(override)
  }
  if (name %in% names(env_values) &&
      !is.null(env_values[[name]]) &&
      !is.na(env_values[[name]])) {
    return(env_values[[name]])
  }
  default
}

api_key <- get_env("LLM_API_KEY")
endpoint <- sub("/+$", "", get_env("LLM_ENDPOINT"))
models_override <- get_env("WRAPPED_LLM_MODELS")
if (nzchar(models_override)) {
  models <- unique(trimws(strsplit(models_override, ",", fixed = TRUE)[[1]]))
} else {
  models <- c(get_env("LLM_MODEL1"), get_env("LLM_MODEL2"))
  models <- unique(trimws(models))
}
models <- models[nzchar(models)]

if (!nzchar(api_key)) {
  fail("No se encontró LLM_API_KEY en .env.")
}
if (!nzchar(endpoint)) {
  fail("No se encontró LLM_ENDPOINT en .env.")
}
if (length(models) != 2) {
  fail(
    "La prueba requiere exactamente dos modelos. ",
    "Configurados: ", paste(models, collapse = ", ")
  )
}

edition_year <- as.integer(get_env("WRAPPED_YEAR", "2026"))
pilot_n <- as.integer(get_env("WRAPPED_LLM_N", "10"))
max_chars <- as.integer(get_env("WRAPPED_LLM_MAX_CHARS", "30000"))
delay_seconds <- as.numeric(get_env("WRAPPED_LLM_DELAY_SECONDS", "0.5"))
coherence_threshold <- as.numeric(get_env("WRAPPED_LLM_COHERENCE_THRESHOLD", "0.75"))

if (is.na(edition_year) || is.na(pilot_n) || pilot_n < 1 ||
    is.na(coherence_threshold) || coherence_threshold < 0 ||
    coherence_threshold > 1) {
  fail("WRAPPED_YEAR, WRAPPED_LLM_N y WRAPPED_LLM_COHERENCE_THRESHOLD deben ser válidos.")
}

input_file <- file.path(
  getwd(),
  "exportaciones",
  as.character(edition_year),
  "muestra_llm.csv"
)
prompt_file <- file.path(getwd(), "docs", "prompts", "anotacion_v3.md")

if (!file.exists(input_file)) {
  fail("No existe ", input_file, ". Ejecutar primero 06_seleccionar_muestra_llm.R.")
}
if (!file.exists(prompt_file)) {
  fail("No existe el prompt versionado: ", prompt_file)
}

sample <- fread(input_file, na.strings = c("NA", ""), encoding = "UTF-8")
required <- c(
  "id_url", "fuente", "fecha", "titulo", "url",
  "motivo_muestra", "texto_analisis", "es_noticia_valida",
  "tiene_texto", "tiene_mencion"
)
missing <- setdiff(required, names(sample))
if (length(missing) > 0) {
  fail("Faltan columnas en la muestra: ", paste(missing, collapse = ", "))
}

truthy <- function(value) {
  tolower(trimws(as.character(value))) %in% c("true", "1", "si", "sí")
}

invalid_documents <- sample[
  !truthy(es_noticia_valida) | !truthy(tiene_texto) | !truthy(tiene_mencion) |
    is.na(texto_analisis) | !nzchar(trimws(as.character(texto_analisis)))
]
if (nrow(invalid_documents) > 0) {
  fail(
    "La muestra contiene documentos no válidos o sin texto/mención: ",
    paste(invalid_documents$id_url, collapse = ", ")
  )
}

pilot_n <- min(pilot_n, nrow(sample))
set.seed(edition_year + 4000)

# Se intenta cubrir motivos de selección antes de completar aleatoriamente.
by_reason <- split(sample, sample$motivo_muestra)
first_cases <- rbindlist(
  lapply(by_reason, function(group) {
    group[sample.int(nrow(group), 1)]
  }),
  fill = TRUE
)
remaining <- sample[!id_url %in% first_cases$id_url]
if (nrow(first_cases) < pilot_n && nrow(remaining) > 0) {
  extra <- remaining[sample.int(
    nrow(remaining),
    min(pilot_n - nrow(first_cases), nrow(remaining))
  )]
  pilot <- rbind(first_cases, extra, fill = TRUE)
} else {
  pilot <- first_cases
}
pilot <- pilot[seq_len(min(pilot_n, nrow(pilot)))]

prompt <- paste(readLines(prompt_file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")

json_schema <- list(
  type = "object",
  properties = list(
    temas = list(
      type = "array",
      minItems = 2,
      maxItems = 2,
      items = list(type = "string", minLength = 1)
    ),
    referencias_sociologicas = list(
      type = "array",
      items = list(
        type = "object",
        properties = list(
          tipo = list(
            type = "string",
            enum = c(
              "persona_sociologa", "carrera_formacion",
              "disciplina_sociologia", "area_conocimiento",
              "institucion", "autor_clasico_obra", "otro",
              "indeterminado"
            )
          ),
          nombre = list(type = c("string", "null")),
          rol = list(
            type = "string",
            enum = c(
              "experto_a", "entrevistado_a", "persona_citada",
              "autor_a", "protagonista", "autor_a_de_estudio",
              "referencia_historica", "otro", "no_aplica",
              "indeterminado"
            )
          ),
          evidencia = list(
            type = "array",
            minItems = 1,
            items = list(type = "string", minLength = 1)
          )
        ),
        required = c("tipo", "nombre", "rol", "evidencia"),
        additionalProperties = FALSE
      )
    ),
    observacion = list(
      type = c("string", "null")
    )
  ),
  required = c("temas", "referencias_sociologicas", "observacion"),
  additionalProperties = FALSE
)

parse_json_content <- function(content) {
  content <- trimws(content)
  direct <- tryCatch(
    fromJSON(content, simplifyVector = FALSE),
    error = function(...) NULL
  )
  if (is.list(direct)) {
    return(direct)
  }

  # Busca objetos balanceados sin cortar evidencia que contenga llaves.
  starts <- gregexpr("\\{", content, fixed = FALSE)[[1]]
  if (length(starts) == 1 && starts[1] == -1) return(NULL)
  chars <- strsplit(content, "", fixed = TRUE)[[1]]
  for (start in starts) {
    depth <- 0L
    quoted <- FALSE
    escaped <- FALSE
    for (position in seq.int(start, length(chars))) {
      char <- chars[position]
      if (quoted) {
        if (escaped) escaped <- FALSE
        else if (char == "\\") escaped <- TRUE
        else if (char == "\"") quoted <- FALSE
        next
      }
      if (char == "\"") quoted <- TRUE
      else if (char == "{") depth <- depth + 1L
      else if (char == "}") {
        depth <- depth - 1L
        if (depth == 0L) {
          candidate <- substr(content, start, position)
          parsed <- tryCatch(
            fromJSON(candidate, simplifyVector = FALSE),
            error = function(...) NULL
          )
          if (is.list(parsed)) return(parsed)
          break
        }
      }
    }
  }
  NULL
}

as_scalar <- function(value) {
  if (is.null(value) || length(value) == 0) {
    return(NA_character_)
  }
  tryCatch(as.character(value[[1]]), error = function(...) NA_character_)
}

evidence_text <- function(value) {
  if (is.null(value) || length(value) == 0) {
    return(NA_character_)
  }
  fragments <- vapply(value, function(item) {
    if (is.list(item) && !is.null(item$fragmento)) {
      return(as.character(item$fragmento))
    }
    if (is.atomic(item) && length(item) == 1L) {
      return(as.character(item))
    }
    NA_character_
  }, character(1))
  paste(fragments, collapse = " || ")
}

allowed <- list(
  tipo = c(
    "persona_sociologa", "carrera_formacion", "disciplina_sociologia",
    "area_conocimiento", "institucion", "autor_clasico_obra", "otro",
    "indeterminado"
  ),
  rol = c(
    "experto_a", "entrevistado_a", "persona_citada", "autor_a",
    "protagonista", "autor_a_de_estudio", "referencia_historica", "otro",
    "no_aplica", "indeterminado"
  )
)

validate_annotation <- function(parsed, source_text, truncated) {
  required_fields <- c("temas", "referencias_sociologicas", "observacion")
  problems <- character()
  if (!is.list(parsed)) {
    return("respuesta_no_objeto")
  }
  problems <- c(problems, setdiff(required_fields, names(parsed)))
  problems <- c(
    problems,
    ifelse(
      length(setdiff(names(parsed), required_fields)) > 0,
      paste0("campos_extra:", paste(setdiff(names(parsed), required_fields), collapse = ",")),
      character()
    )
  )
  if (!is.list(parsed$temas) || length(parsed$temas) != 2L ||
      any(!vapply(parsed$temas, function(item) {
        is.character(item) && length(item) == 1L && nzchar(trimws(item))
      }, logical(1)))) {
    problems <- c(problems, "temas_invalidos")
  }
  references <- parsed$referencias_sociologicas
  if (!is.list(references)) {
    problems <- c(problems, "referencias_invalidas")
    references <- list()
  }
  for (reference in references) {
    if (!is.list(reference)) {
      problems <- c(problems, "referencia_no_objeto")
      next
    }
    for (field in c("tipo", "rol")) {
      value <- as_scalar(reference[[field]])
      if (is.na(value) || !value %in% allowed[[field]]) {
        problems <- c(problems, paste0(field, "_no_permitido"))
      }
    }
    tipo <- as_scalar(reference$tipo)
    rol <- as_scalar(reference$rol)
    if (tipo == "persona_sociologa" && rol == "no_aplica") {
      problems <- c(problems, "rol_persona_no_aplica")
    }
    if (tipo != "persona_sociologa" && rol != "no_aplica") {
      problems <- c(problems, "rol_no_aplica_incorrecto")
    }
    evidence <- reference$evidencia
    if (!is.list(evidence) || length(evidence) == 0L ||
        any(!vapply(evidence, function(item) {
          is.character(item) && length(item) == 1L && nzchar(trimws(item)) &&
            grepl(item, source_text, fixed = TRUE)
        }, logical(1)))) {
      problems <- c(problems, "evidencia_invalida_o_no_literal")
    }
  }
  if (length(problems) == 0L) "ok" else paste(unique(problems), collapse = ";")
}

topics_text <- function(value) {
  if (is.null(value) || length(value) == 0) return(NA_character_)
  paste(vapply(value, as.character, character(1)), collapse = " | ")
}

references_text <- function(value, field) {
  if (is.null(value) || length(value) == 0) return(NA_character_)
  result <- vapply(value, function(item) {
    value <- item[[field]]
    if (is.null(value) || length(value) == 0) return(NA_character_)
    if (is.list(value)) return(paste(vapply(value, as.character, character(1)), collapse = " || "))
    as.character(value[[1]])
  }, character(1))
  paste(result, collapse = " | ")
}

call_model <- function(model_id, document) {
  text <- as.character(document$texto_analisis)
  if (is.na(text)) {
    text <- ""
  }
  truncated <- nchar(text) > max_chars
  if (truncated) {
    text <- substr(text, 1, max_chars)
  }

  user_message <- paste0(
    "Metadatos del documento:\n",
    "id_url: ", document$id_url, "\n",
    "medio: ", document$fuente, "\n",
    "fecha: ", document$fecha, "\n",
    "título: ", document$titulo, "\n",
    "URL: ", document$url, "\n\n",
    "Texto del documento:\n",
    text
  )

  body <- list(
    model = model_id,
    messages = list(
      list(role = "system", content = prompt),
      list(role = "user", content = user_message)
    ),
    temperature = 0,
    max_tokens = 1200,
    response_format = list(
      type = "json_schema",
      json_schema = list(
        name = "sociologia_anotacion",
        strict = TRUE,
        schema = json_schema
      )
    ),
    provider = list(require_parameters = TRUE)
  )

  request <- request(paste0(endpoint, "/chat/completions")) |>
    req_headers(
      Authorization = paste("Bearer", api_key),
      `HTTP-Referer` = "https://www.recursossociologicos.ar/",
      `X-Title` = "Sociología en los medios"
    ) |>
    req_body_json(body, auto_unbox = TRUE) |>
    req_error(is_error = function(...) FALSE)

  response <- tryCatch(
    req_perform(request),
    error = function(error) error
  )

  if (inherits(response, "error")) {
    return(list(
      estado = "error_request",
      respuesta_raw = NA_character_,
      error = conditionMessage(response),
      texto_truncado = truncated
    ))
  }

  raw_body <- resp_body_string(response)
  if (resp_status(response) < 200 || resp_status(response) >= 300) {
    return(list(
      estado = paste0("http_", resp_status(response)),
      respuesta_raw = raw_body,
      error = paste0(
        "Respuesta HTTP ", resp_status(response), ": ",
        substr(gsub("[\r\n]+", " ", raw_body), 1, 1000)
      ),
      texto_truncado = truncated
    ))
  }

  payload <- tryCatch(
    resp_body_json(response, simplifyVector = FALSE),
    error = function(...) NULL
  )
  content <- NA_character_
  if (!is.null(payload) &&
      !is.null(payload$choices) &&
      length(payload$choices) > 0 &&
      !is.null(payload$choices[[1]]$message) &&
      !is.null(payload$choices[[1]]$message$content)) {
    content <- payload$choices[[1]]$message$content
  }
  parsed <- if (!is.na(content)) parse_json_content(content) else NULL

  if (is.null(parsed)) {
    return(list(
      estado = "json_invalido",
      respuesta_raw = as.character(content),
      error = "No se pudo interpretar la respuesta como JSON.",
      texto_truncado = truncated
    ))
  }

  validation <- validate_annotation(parsed, text, truncated)
  estado <- if (identical(validation, "ok")) "ok" else "respuesta_invalida"
  list(
    estado = estado,
    respuesta_raw = as.character(content),
    error = NA_character_,
    texto_truncado = truncated,
    temas = topics_text(parsed$temas),
    referencias_tipo = references_text(parsed$referencias_sociologicas, "tipo"),
    referencias_nombre = references_text(parsed$referencias_sociologicas, "nombre"),
    referencias_rol = references_text(parsed$referencias_sociologicas, "rol"),
    evidencia = references_text(parsed$referencias_sociologicas, "evidencia"),
    observacion = as_scalar(parsed$observacion),
    validacion = validation
  )
}

output_dir <- file.path(
  getwd(),
  "exportaciones",
  as.character(edition_year)
)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
annotations_file <- file.path(output_dir, "anotaciones_llm.csv")

existing <- if (file.exists(annotations_file)) {
  fread(annotations_file, encoding = "UTF-8")
} else {
  data.table()
}
existing_done <- if (nrow(existing) > 0) {
  existing[
    id_url %in% pilot$id_url &
      modelo %in% models
  ]
} else {
  data.table()
}
if (nrow(existing_done) > 0) {
  existing_done <- existing_done[
    !duplicated(existing_done[, .(id_url, modelo)])
  ]
}
annotations <- if (nrow(existing_done) > 0) {
  lapply(seq_len(nrow(existing_done)), function(row) existing_done[row])
} else {
  list()
}
counter <- length(annotations) + 1L

save_checkpoint <- function(rows) {
  fwrite(
    rbindlist(rows, fill = TRUE),
    annotations_file,
    bom = TRUE
  )
}

for (i in seq_len(nrow(pilot))) {
  document <- pilot[i]
  cat(sprintf("[%d/%d] %s\n", i, nrow(pilot), document$id_url))

  for (model_id in models) {
    already_done <- nrow(existing_done) > 0 &&
      any(existing_done$id_url == document$id_url &
        existing_done$modelo == model_id)
    if (already_done) {
      next
    }
    result <- call_model(model_id, document)
    annotations[[counter]] <- data.table(
      id_url = document$id_url,
      fuente = document$fuente,
      fecha = document$fecha,
      titulo = document$titulo,
      modelo = model_id,
      estado = result$estado,
      texto_truncado = result$texto_truncado,
       temas = result$temas %||% NA_character_,
       referencias_tipo = result$referencias_tipo %||% NA_character_,
       referencias_nombre = result$referencias_nombre %||% NA_character_,
       referencias_rol = result$referencias_rol %||% NA_character_,
       evidencia = result$evidencia %||% NA_character_,
      observacion = result$observacion %||% NA_character_,
      validacion = result$validacion %||% NA_character_,
      error = result$error %||% NA_character_,
      respuesta_raw = result$respuesta_raw %||% NA_character_
    )
    counter <- counter + 1L
    if (delay_seconds > 0) {
      Sys.sleep(delay_seconds)
    }
  }
  if (i %% 5 == 0 || i == nrow(pilot)) {
    save_checkpoint(annotations)
  }
}

annotations_dt <- rbindlist(annotations, fill = TRUE)

agree <- function(values) {
  values <- values[!is.na(values) & nzchar(values)]
  length(values) == 2 && identical(values[[1]], values[[2]])
}

coherence <- annotations_dt[
  ,
  .(
    modelos_ok = sum(estado == "ok"),
    acuerdo_temas =
      sum(estado == "ok") == 2 &&
      agree(temas[estado == "ok"]),
    acuerdo_referencias_tipo =
      sum(estado == "ok") == 2 &&
      agree(referencias_tipo[estado == "ok"]),
    acuerdo_referencias_rol =
      sum(estado == "ok") == 2 &&
      agree(referencias_rol[estado == "ok"])
  ),
  by = id_url
]
coherence[
  ,
  acuerdos_principales :=
    as.integer(acuerdo_temas) +
    as.integer(acuerdo_referencias_tipo) +
    as.integer(acuerdo_referencias_rol)
]
coherence[
  ,
  coherencia_documento := acuerdos_principales / 3
]
coherence[
  ,
  usar_analisis_consensual :=
    modelos_ok == 2 & coherencia_documento >= coherence_threshold
]

fwrite(annotations_dt, annotations_file, bom = TRUE)
fwrite(coherence, file.path(output_dir, "coherencia_llm.csv"), bom = TRUE)

cat("Anotaciones:", nrow(annotations_dt), "\n")
cat(
  "Documentos utilizables para análisis consensual:",
  sum(coherence$usar_analisis_consensual),
  "de", nrow(coherence), "\n"
)
