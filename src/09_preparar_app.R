# Preparación de datos para la aplicación.
#
# Ejecutar desde la raíz del proyecto:
#   Rscript src/09_preparar_app.R
#
# Combina los resultados analíticos disponibles y genera:
#   data/app/app_data.json

suppressPackageStartupMessages({
  library(dplyr)
  library(jsonlite)
  library(readr)
})

root <- getwd()

`%||%` <- function(value, fallback) {
  if (is.null(value) || length(value) == 0) fallback else value
}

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

stm_path <- file.path(root, "data", "analisis", "stm.json")
stm_annotations_path <- file.path(
  root,
  "data",
  "analisis",
  "stm",
  "etiquetas_revisadas.csv"
)
stm_representativos_path <- file.path(
  root,
  "data",
  "analisis",
  "stm",
  "documentos_representativos.csv"
)
llm_path <- file.path(root, "data", "analisis", "llm.json")
autores_clasicos_path <- file.path(
  root, "data", "analisis", "autores_clasicos.json"
)
stm <- if (file.exists(stm_path)) {
  read_json(stm_path, simplifyVector = FALSE)
} else {
  NULL
}
stm_annotations <- if (file.exists(stm_annotations_path)) {
  read_csv(stm_annotations_path, show_col_types = FALSE)
} else {
  data.frame()
}
stm_representativos <- if (file.exists(stm_representativos_path)) {
  read_csv(stm_representativos_path, show_col_types = FALSE) %>%
    transmute(
      topic = as.integer(topic),
      rank = as.integer(rank),
      peso_topic = as.numeric(peso_topic),
      fuente = as.character(fuente),
      fecha = as.character(fecha),
      titulo = as.character(titulo),
      url = as.character(url)
    )
} else {
  data.frame()
}
llm <- if (file.exists(llm_path)) {
  read_json(llm_path, simplifyVector = FALSE)
} else {
  NULL
}
autores_clasicos <- if (file.exists(autores_clasicos_path)) {
  read_json(autores_clasicos_path, simplifyVector = FALSE)
} else {
  NULL
}

clean_llm_dimension <- function(items, label_key) {
  if (!is.list(items)) return(list())

  generic_labels <- c(
    "", "null", "na", "n/a", "none",
    "sociologia", "sociología",
    "sociologo", "sociólogo",
    "sociologos", "sociólogos",
    "sociologa", "socióloga",
    "sociologas", "sociólogas"
  )

  Filter(function(item) {
    if (!is.list(item) || is.null(item[[label_key]])) return(FALSE)
    value <- trimws(as.character(item[[label_key]]))
    length(value) == 1 && !tolower(value) %in% generic_labels
  }, items)
}

normalize_institution_name <- function(value) {
  key <- tolower(trimws(value))
  if (key %in% c(
    "uba",
    "universidad de buenos aires",
    "universidad de buenos aires (uba)"
  )) {
    "Universidad de Buenos Aires (UBA)"
  } else if (key %in% c("conicet", "conicet ")) {
    "CONICET"
  } else if (key %in% c(
    "uca",
    "universidad católica argentina",
    "universidad católica argentina (uca)"
  )) {
    "Universidad Católica Argentina (UCA)"
  } else {
    value
  }
}

combine_institutions <- function(items) {
  if (length(items) == 0) return(items)

  combined <- list()
  for (item in items) {
    name <- normalize_institution_name(item$nombre)
    index <- match(name, names(combined))
    frequency <- as.numeric(item$frecuencia %||% 0)

    if (is.na(index)) {
      item$nombre <- name
      item$frecuencia <- frequency
      combined[[name]] <- item
    } else {
      combined[[index]]$frecuencia <-
        as.numeric(combined[[index]]$frecuencia) + frequency
    }
  }

  unname(combined)
}

if (!is.null(llm) && !is.null(llm$dimensiones)) {
  llm$dimensiones$sociologos <- clean_llm_dimension(
    llm$dimensiones$sociologos,
    "nombre"
  )
  llm$dimensiones$roles <- clean_llm_dimension(
    llm$dimensiones$roles,
    "rol"
  )
  llm$dimensiones$instituciones <- combine_institutions(clean_llm_dimension(
    llm$dimensiones$instituciones,
    "nombre"
  ))
}

app_data <- list(
  version = 1,
  corpus = "corpus_4medios_2024-2026",
  periodo = metricas$periodo,
  metricas = metricas,
  menciones = menciones,
  stm = stm,
  stm_etiquetas = stm_annotations,
  stm_representativos = stm_representativos,
  llm = llm,
  autores_clasicos = autores_clasicos,
  capas_futuras = list(
    llm = list(
      estado = if (is.null(llm)) "pendiente" else "submuestra_validada",
      datos_ficticios = FALSE
    ),
    diccionarios_entidades = list(
      estado = "provisorio",
      datos_ficticios = TRUE
    )
  )
)

dir.create(dirname(output_path), recursive = TRUE, showWarnings = FALSE)
write_json(
  app_data,
  output_path,
  pretty = TRUE,
  auto_unbox = TRUE,
  na = "null"
)
