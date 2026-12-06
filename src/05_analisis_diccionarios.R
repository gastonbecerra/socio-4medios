# Extracción reproducible de entidades mediante diccionarios.
#
# Ejecutar después de 02_preparar_documentos.R y desde la raíz:
#   Rscript src/05_analisis_diccionarios.R
#
# Diccionarios esperados:
#   referencias/diccionarios/personas.csv
#   referencias/diccionarios/instituciones.csv
#   referencias/diccionarios/autores_clasicos.csv
#
# Cada diccionario requiere:
#   entidad_canonica, variante_detectada
#
# La extracción cuenta coincidencias textuales. No identifica entidades que no
# estén incluidas en los diccionarios y no equivale a una validación semántica.
#
# ESTADO ACTUAL: los diccionarios canónicos todavía no están incorporados al
# repositorio. El script falla de forma explícita hasta que existan; no se
# deben crear diccionarios provisorios para producir resultados públicos.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(stringr)
  library(tidyr)
})

root <- getwd()
year <- as.integer(Sys.getenv("WRAPPED_YEAR", "2026"))
corpus_path <- file.path(
  root, "exportaciones", as.character(year), "documentos_wrapped.csv"
)
dictionary_dir <- file.path(root, "referencias", "diccionarios")

if (is.na(year)) {
  stop("WRAPPED_YEAR debe ser un año válido.", call. = FALSE)
}
if (!file.exists(corpus_path)) {
  stop(
    "No existe ", corpus_path,
    ". Ejecutar 02_preparar_documentos.R.",
    call. = FALSE
  )
}

dictionary_files <- c(
  personas = file.path(dictionary_dir, "personas.csv"),
  instituciones = file.path(dictionary_dir, "instituciones.csv"),
  autores_clasicos = file.path(dictionary_dir, "autores_clasicos.csv")
)
missing_files <- dictionary_files[!file.exists(dictionary_files)]
if (length(missing_files) > 0) {
  stop(
    "Faltan diccionarios canónicos:\n- ",
    paste(missing_files, collapse = "\n- "),
    call. = FALSE
  )
}

documents <- read_csv(corpus_path, show_col_types = FALSE)

required_documents <- c(
  "id_url", "titulo", "texto", "texto_documento", "fuente", "fecha"
)
missing_documents <- setdiff(required_documents, names(documents))
if (length(missing_documents) > 0) {
  stop(
    "Faltan columnas del corpus: ",
    paste(missing_documents, collapse = ", "),
    call. = FALSE
  )
}

documents <- documents %>%
  mutate(
    titulo = replace_na(titulo, ""),
    texto_busqueda = str_to_lower(coalesce(
      na_if(texto_documento, ""),
      na_if(texto, ""),
      titulo
    )),
    titulo_busqueda = str_to_lower(titulo)
  )

read_dictionary <- function(path, type) {
  dictionary <- read_csv(path, show_col_types = FALSE)
  required <- c("entidad_canonica", "variante_detectada")
  missing <- setdiff(required, names(dictionary))
  if (length(missing) > 0) {
    stop(
      "Faltan columnas en ", path, ": ",
      paste(missing, collapse = ", "),
      call. = FALSE
    )
  }

  dictionary %>%
    transmute(
      tipo_entidad = type,
      entidad_canonica = as.character(entidad_canonica),
      variante_detectada = str_to_lower(as.character(variante_detectada))
    ) %>%
    distinct()
}

dictionaries <- bind_rows(lapply(
  names(dictionary_files),
  function(type) read_dictionary(dictionary_files[[type]], type)
))

count_occurrences <- function(text, pattern) {
  if (is.na(text) || !nzchar(pattern)) {
    return(0L)
  }
  str_count(text, fixed(pattern, ignore_case = TRUE))
}

matches <- crossing(
  documents %>% select(
    id_url, fuente, fecha, titulo, texto_busqueda, titulo_busqueda
  ),
  dictionaries
) %>%
  rowwise() %>%
  mutate(
    cantidad_apariciones = count_occurrences(
      texto_busqueda, variante_detectada
    ),
    aparece_en_titulo = str_detect(
      titulo_busqueda, fixed(variante_detectada, ignore_case = TRUE)
    )
  ) %>%
  ungroup() %>%
  filter(cantidad_apariciones > 0) %>%
  mutate(edicion = year) %>%
  select(
    id_url, edicion, tipo_entidad, entidad_canonica,
    variante_detectada, cantidad_apariciones, aparece_en_titulo,
    fuente, fecha, titulo
  )

output_dir <- file.path(root, "exportaciones", as.character(year))
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
output <- file.path(output_dir, "diccionario_entidades.csv")

write_csv(matches, output, na = "")
cat("Extracciones por diccionario:", output, "\n")
cat("Coincidencias documento-entidad:", nrow(matches), "\n")
