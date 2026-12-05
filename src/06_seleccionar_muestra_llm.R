# Selección reproducible de una muestra para pruebas de codificación LLM.
#
# Ejecutar desde la raíz del proyecto, después de 02_preparar_documentos.R:
#   Rscript src/06_seleccionar_muestra_llm.R
#
# Variable opcional:
#   WRAPPED_LLM_SAMPLE_SIZE (por defecto: 300)

suppressPackageStartupMessages(library(data.table))

fail <- function(...) {
  stop(paste0(...), call. = FALSE)
}

project_root <- getwd()
edition_year <- as.integer(Sys.getenv("WRAPPED_YEAR", "2026"))
sample_size <- as.integer(Sys.getenv("WRAPPED_LLM_SAMPLE_SIZE", "300"))

if (is.na(edition_year)) {
  fail("WRAPPED_YEAR debe ser un año válido.")
}
if (is.na(sample_size) || sample_size < 1) {
  fail("WRAPPED_LLM_SAMPLE_SIZE debe ser un entero positivo.")
}

input_file <- file.path(
  project_root,
  "exportaciones",
  as.character(edition_year),
  "documentos_wrapped.csv"
)

if (!file.exists(input_file)) {
  fail("No existe ", input_file, ". Ejecutar primero 02_preparar_documentos.R.")
}

documents <- fread(input_file, na.strings = c("NA", ""), encoding = "UTF-8")
required <- c(
  "id_url", "fuente", "fecha", "titulo", "url",
  "n_parrafos", "n_parrafos_mencion", "n_menciones",
  "topic_dominante", "texto_documento", "texto"
)
missing <- setdiff(required, names(documents))
if (length(missing) > 0) {
  fail("Faltan columnas en documentos_wrapped.csv: ", paste(missing, collapse = ", "))
}

# La unidad de muestreo es el documento; no se permiten id_url duplicados.
documents <- documents[!duplicated(id_url)]
sample_size <- min(sample_size, nrow(documents))
set.seed(edition_year + 300)

documents[, mes := substr(as.character(fecha), 1, 7)]
documents[, sin_topic := is.na(topic_dominante)]
documents[, mencion_simple := n_menciones <= 1 & n_parrafos_mencion <= 1]

selected <- data.table(
  id_url = character(),
  motivo_muestra = character()
)

add_candidates <- function(candidates, n, reason) {
  candidates <- candidates[!id_url %in% selected$id_url]
  if (nrow(candidates) == 0 || n <= 0) {
    return(invisible(NULL))
  }

  chosen <- candidates[sample.int(nrow(candidates), min(n, nrow(candidates)))]
  new_ids <- setdiff(chosen$id_url, selected$id_url)
  if (length(new_ids) == 0) {
    return(invisible(NULL))
  }

  selected <<- rbind(
    selected,
    data.table(id_url = new_ids, motivo_muestra = reason),
    fill = TRUE
  )
  invisible(NULL)
}

# Casos sin asignación STM: todos si son pocos, o una muestra parcial.
add_candidates(
  documents[sin_topic == TRUE],
  min(30, ceiling(sample_size * 0.10)),
  "sin_topic"
)

# Casos con muchas menciones: útiles para detectar documentos centrales.
high_mentions <- documents[
  order(-n_menciones, -n_parrafos_mencion, -n_parrafos)
]
add_candidates(
  high_mentions,
  ceiling(sample_size * 0.10),
  "alta_mencion"
)

# Casos candidatos a mención incidental o formación biográfica.
add_candidates(
  documents[mencion_simple == TRUE],
  ceiling(sample_size * 0.10),
  "mencion_simple"
)

# Cobertura mínima de tópicos dominantes.
topic_candidates <- documents[
  !is.na(topic_dominante),
  .SD[sample.int(.N, min(.N, 2))],
  by = topic_dominante
]
add_candidates(topic_candidates, nrow(topic_candidates), "cobertura_topic")

# Completar con muestreo round-robin por medio y mes.
remaining <- documents[!id_url %in% selected$id_url]
strata <- split(
  seq_len(nrow(remaining)),
  interaction(remaining$fuente, remaining$mes, drop = TRUE)
)

while (nrow(selected) < sample_size && length(strata) > 0) {
  changed <- FALSE
  for (stratum in names(strata)) {
    if (nrow(selected) >= sample_size) {
      break
    }
    indices <- strata[[stratum]]
    if (length(indices) == 0) {
      next
    }
    chosen_index <- sample(indices, 1)
    chosen_id <- remaining$id_url[chosen_index]
    selected <- rbind(
      selected,
      data.table(
        id_url = chosen_id,
        motivo_muestra = "cobertura_fuente_mes"
      )
    )
    strata[[stratum]] <- setdiff(indices, chosen_index)
    changed <- TRUE
  }
  if (!changed) {
    break
  }
}

selected <- unique(selected, by = "id_url")
if (nrow(selected) < sample_size) {
  available <- documents[!id_url %in% selected$id_url]
  additional <- available[
    seq_len(min(sample_size - nrow(selected), nrow(available)))
  ]
  selected <- rbind(
    selected,
    additional[, .(id_url, motivo_muestra = "cobertura_fuente_mes")],
    fill = TRUE
  )
}
selected <- selected[seq_len(min(nrow(selected), sample_size))]

sample <- merge(
  selected,
  documents,
  by = "id_url",
  all.x = TRUE,
  sort = FALSE
)
sample <- unique(sample, by = "id_url")

sample[, texto_analisis := ifelse(
  !is.na(texto_documento) & nzchar(trimws(as.character(texto_documento))),
  texto_documento,
  texto
)]
sample[, muestra_schema_version := "1.0"]
sample[, sample_seed := edition_year + 300]
setorder(sample, fuente, fecha, id_url)

output_dir <- file.path(
  project_root,
  "exportaciones",
  as.character(edition_year)
)
output_file <- file.path(output_dir, "muestra_llm.csv")
fwrite(sample, output_file, bom = TRUE)

cat("Muestra LLM:", nrow(sample), "documentos\n")
cat("Archivo:", output_file, "\n")
