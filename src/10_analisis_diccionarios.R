# Búsqueda de autores y otros diccionarios en el corpus completo.
#
# Este script está preparado para revisión metodológica.
# No se ejecuta automáticamente desde el pipeline LLM.
#
# Ejecutar desde la raíz:
#   Rscript src/10_analisis_diccionarios.R

suppressPackageStartupMessages({
  library(dplyr)
  library(jsonlite)
  library(readr)
  library(stringr)
  library(tidyr)
})

root <- getwd()
corpus_path <- file.path(
  root, "data", "raw", "corpus_4medios_2024-2026.csv"
)
dictionary_path <- file.path(
  root, "data", "diccionarios", "autores_clasicos.csv"
)
output_path <- file.path(
  root, "data", "analisis", "autores_clasicos.json"
)

required_files <- c(corpus_path, dictionary_path)
if (any(!file.exists(required_files))) {
  stop(
    "Faltan archivos:\n- ",
    paste(required_files[!file.exists(required_files)], collapse = "\n- "),
    call. = FALSE
  )
}

escape_regex <- function(value) {
  str_replace_all(value, "([\\\\.^$|()\\[\\]{}*+?])", "\\\\\\1")
}

corpus <- read_csv(corpus_path, show_col_types = FALSE) %>%
  mutate(
    texto_busqueda = paste(coalesce(titulo, ""), coalesce(texto, ""))
  )

dictionary <- read_csv(dictionary_path, show_col_types = FALSE)

search_dictionary <- function(dictionary, variant_column) {
  variants <- dictionary %>%
    transmute(
      nombre,
      variantes = .data[[variant_column]]
    ) %>%
    separate_rows(variantes, sep = ";") %>%
    mutate(
      variantes = str_squish(variantes),
      patron = paste0(
        "(?<![[:alnum:]])",
        escape_regex(variantes),
        "(?![[:alnum:]])"
      )
    )

  variants %>%
    group_by(nombre) %>%
    summarise(
      patron = paste(patron, collapse = "|"),
      variantes = paste(variantes, collapse = " | "),
      .groups = "drop"
    ) %>%
    rowwise() %>%
    mutate(
      frecuencia = sum(
        str_count(
          string = corpus$texto_busqueda,
          pattern = regex(patron, ignore_case = TRUE)
        )
      ),
      documentos = sum(
        str_detect(corpus$texto_busqueda, regex(patron, ignore_case = TRUE))
      )
    ) %>%
    ungroup() %>%
    arrange(desc(frecuencia), desc(documentos), nombre) %>%
    transmute(
      nombre,
      frecuencia = as.integer(frecuencia),
      documentos = as.integer(documentos),
      variantes
    )
}

results_full_name <- search_dictionary(dictionary, "variantes_nombre")
results_surname <- search_dictionary(dictionary, "apellido")

output <- list(
  estado = "analisis_local",
  corpus = "data/raw/corpus_4medios_2024-2026.csv",
  documentos_corpus = nrow(corpus),
  diccionario = "data/diccionarios/autores_clasicos.csv",
  autores = results_full_name,
  autores_apellido = results_surname
)

dir.create(dirname(output_path), recursive = TRUE, showWarnings = FALSE)
write_json(
  output,
  output_path,
  pretty = TRUE,
  auto_unbox = TRUE,
  na = "null"
)

cat("Documentos del corpus:", nrow(corpus), "\n")
cat("Autores del diccionario:", nrow(results_full_name), "\n")
cat("Búsqueda por apellido:", nrow(results_surname), "\n")
cat("Resultado:", output_path, "\n")
