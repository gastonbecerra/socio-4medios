# Conteo reproducible de formas léxicas relacionadas con sociología.
#
# Ejecutar desde la raíz del proyecto:
#   Rscript src/05b_analisis_terminos.R
#
# Este análisis cuenta apariciones de términos en las noticias preparadas.
# No equivale a personas distintas ni reemplaza las menciones confirmadas.
# PENDIENTE DE REVISIÓN: validar el vocabulario y las expresiones regulares
# antes de interpretar estos conteos como una medida lingüística definitiva.

suppressPackageStartupMessages({
  library(dplyr)
  library(jsonlite)
  library(readr)
  library(stringr)
  library(tidyr)
})

root <- getwd()
years <- c(2025, 2026)
dictionary_path <- file.path(
  root, "referencias", "diccionarios", "terminos_sociologia.csv"
)

if (!file.exists(dictionary_path)) {
  stop("No existe el diccionario: ", dictionary_path, call. = FALSE)
}

dictionary <- read_csv(dictionary_path, show_col_types = FALSE)
required_dictionary <- c("categoria", "patron")
missing_dictionary <- setdiff(required_dictionary, names(dictionary))
if (length(missing_dictionary) > 0) {
  stop(
    "Faltan columnas en el diccionario: ",
    paste(missing_dictionary, collapse = ", "),
    call. = FALSE
  )
}

normalizar_texto <- function(texto) {
  texto %>%
    replace_na("") %>%
    str_to_lower() %>%
    str_replace_all("&aacute;|&#225;", "á") %>%
    str_replace_all("&eacute;|&#233;", "é") %>%
    str_replace_all("&iacute;|&#237;", "í") %>%
    str_replace_all("&oacute;|&#243;", "ó") %>%
    str_replace_all("&uacute;|&#250;", "ú") %>%
    str_replace_all("&ntilde;|&#241;", "ñ") %>%
    str_replace_all("&nbsp;", " ")
}

as_records <- function(data) {
  lapply(seq_len(nrow(data)), function(i) as.list(data[i, ]))
}

analizar_edicion <- function(year) {
  corpus_path <- file.path(
    root, "exportaciones", as.character(year), "documentos_wrapped.csv"
  )
  if (!file.exists(corpus_path)) {
    stop("No existe el corpus preparado: ", corpus_path, call. = FALSE)
  }

  documentos <- read_csv(corpus_path, show_col_types = FALSE) %>%
    mutate(
      texto_busqueda = normalizar_texto(
        coalesce(texto_documento, texto, titulo)
      )
    )

  if (any(is.na(documentos$texto_busqueda))) {
    stop("Hay textos inválidos en ", corpus_path, call. = FALSE)
  }

  resultados <- tidyr::crossing(
    id_url = documentos$id_url,
    categoria = dictionary$categoria
  ) %>%
    left_join(
      documentos %>% select(id_url, texto_busqueda),
      by = "id_url"
    ) %>%
    left_join(dictionary, by = "categoria") %>%
    rowwise() %>%
    mutate(
      apariciones = str_count(texto_busqueda, regex(patron, ignore_case = TRUE)),
      tiene_aparicion = apariciones > 0
    ) %>%
    ungroup()

  resumen <- resultados %>%
    group_by(categoria) %>%
    summarise(
      noticias_con_aparicion = sum(tiene_aparicion),
      apariciones = sum(apariciones),
      .groups = "drop"
    ) %>%
    mutate(
      edition_year = year,
      porcentaje_noticias = round(
        100 * noticias_con_aparicion / nrow(documentos), 2
      )
    ) %>%
    select(
      edition_year, categoria, noticias_con_aparicion,
      apariciones, porcentaje_noticias
    )

  output <- file.path(
    root, "exportaciones", as.character(year), "terminos_sociologia.json"
  )
  resultado_json <- list(
    schema_version = "1.0.0",
    edition_year = year,
    unit = "noticia",
    method = "coincidencias léxicas por expresión regular en texto disponible",
    dictionary = "referencias/diccionarios/terminos_sociologia.csv",
    interpretation = "No equivale a personas distintas ni a menciones confirmadas.",
    categories = as_records(resumen)
  )
  writeLines(
    toJSON(resultado_json, pretty = TRUE, auto_unbox = TRUE, na = "null"),
    output,
    useBytes = TRUE
  )
  invisible(fromJSON(output))
  cat("Términos analizados:", output, "\n")
}

for (year in years) {
  analizar_edicion(year)
}
