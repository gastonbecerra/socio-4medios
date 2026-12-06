# Preparación de datos para la aplicación.
#
# Ejecutar desde la raíz del proyecto:
#   Rscript src/09_preparar_app.R
#
# Combina los resultados analíticos disponibles y genera:
#   data/app/app_data.json

suppressPackageStartupMessages({
  library(jsonlite)
})

root <- getwd()

metricas_path <- file.path(
  root,
  "data",
  "analisis",
  "metricas_basicas.json"
)

menciones_path <- file.path(
  root,
  "data",
  "analisis",
  "menciones.json"
)

output_path <- file.path(
  root,
  "data",
  "app",
  "app_data.json"
)

inputs <- c(metricas_path, menciones_path)

if (any(!file.exists(inputs))) {
  stop(
    "Faltan resultados analíticos:\n- ",
    paste(inputs[!file.exists(inputs)], collapse = "\n- "),
    call. = FALSE
  )
}

metricas <- read_json(metricas_path, simplifyVector = FALSE)
menciones <- read_json(menciones_path, simplifyVector = FALSE)

app_data <- list(
  version = 1,
  corpus = "corpus_4medios_2024-2026",
  periodo = metricas$periodo,
  metricas = metricas,
  menciones = menciones
)

dir.create(dirname(output_path), recursive = TRUE, showWarnings = FALSE)
write_json(
  app_data,
  output_path,
  pretty = TRUE,
  auto_unbox = TRUE,
  na = "null"
)
