# Análisis descriptivo de una edición.
#
# Ejecutar después de 02_preparar_documentos.R y desde la raíz:
#   Rscript src/03_analisis_descriptivo.R
#
# La unidad de análisis es el documento válido preparado. Este script no
# vuelve a filtrar el corpus ni incorpora datos LLM.

suppressPackageStartupMessages({
  library(dplyr)
  library(jsonlite)
  library(readr)
  library(tidyr)
})

root <- getwd()
year <- as.integer(Sys.getenv("WRAPPED_YEAR", "2026"))
input <- file.path(
  root, "exportaciones", as.character(year), "documentos_wrapped.csv"
)

if (is.na(year)) {
  stop("WRAPPED_YEAR debe ser un año válido.", call. = FALSE)
}
if (!file.exists(input)) {
  stop("No existe ", input, ". Ejecutar 02_preparar_documentos.R.", call. = FALSE)
}

documents <- read_csv(input, show_col_types = FALSE) %>%
  mutate(
    fecha = as.Date(fecha),
    mes = format(fecha, "%Y-%m")
  )

required <- c(
  "id_url", "fuente", "fecha", "n_parrafos",
  "n_parrafos_mencion", "n_menciones"
)
missing <- setdiff(required, names(documents))
if (length(missing) > 0) {
  stop("Faltan columnas: ", paste(missing, collapse = ", "), call. = FALSE)
}
if (any(is.na(documents$fecha))) {
  stop("Hay fechas inválidas en ", input, call. = FALSE)
}

number_or_zero <- function(x) {
  replace(as.numeric(x), is.na(x), 0)
}

as_records <- function(data) {
  lapply(seq_len(nrow(data)), function(i) as.list(data[i, ]))
}

monthly <- documents %>%
  group_by(mes) %>%
  summarise(
    noticias = n(),
    parrafos = sum(number_or_zero(n_parrafos)),
    parrafos_mencion = sum(number_or_zero(n_parrafos_mencion)),
    menciones = sum(number_or_zero(n_menciones)),
    .groups = "drop"
  ) %>%
  arrange(mes)

media <- documents %>%
  group_by(fuente) %>%
  summarise(
    noticias = n(),
    menciones = sum(number_or_zero(n_menciones)),
    .groups = "drop"
  ) %>%
  arrange(desc(noticias), fuente)

result <- list(
  edition_year = year,
  unit = "documento",
  total = list(
    noticias = nrow(documents),
    medios = n_distinct(documents$fuente),
    parrafos = sum(number_or_zero(documents$n_parrafos)),
    parrafos_mencion = sum(number_or_zero(documents$n_parrafos_mencion)),
    menciones = sum(number_or_zero(documents$n_menciones))
  ),
  monthly = as_records(monthly),
  media = as_records(media),
  denominators = list(
    noticias = nrow(documents),
    medios = n_distinct(documents$fuente)
  )
)

output_dir <- file.path(root, "informes")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
output <- file.path(
  output_dir, paste0("analisis_descriptivo_", year, ".json")
)

writeLines(
  toJSON(result, pretty = TRUE, auto_unbox = TRUE, na = "null"),
  output,
  useBytes = TRUE
)

# Validación inmediata de la salida.
invisible(fromJSON(output))
cat("Análisis descriptivo:", output, "\n")
