# Preparar agregados reproducibles para la primera capa visual.
#
# Ejecutar desde la raíz del proyecto:
#   Rscript src/09_preparar_visualizaciones.R
#
# La entrada de esta etapa son las exportaciones anuales ya validadas.
# No lee .env, no accede al proyecto fuente y no copia textos de noticias.

suppressPackageStartupMessages({
  library(dplyr)
  library(jsonlite)
  library(readr)
  library(tidyr)
})

project_root <- getwd()
years <- c(2025, 2026)
topic_columns <- paste0("topic_", 1:15)
month_labels <- c("Ene", "Feb", "Mar", "Abr", "May", "Jun",
                  "Jul", "Ago", "Sep", "Oct", "Nov", "Dic")

stop_if_missing <- function(path, label) {
  if (!file.exists(path)) {
    stop("No existe ", label, ": ", path, call. = FALSE)
  }
}

as_number <- function(x) {
  as.numeric(replace(x, is.na(x), 0))
}

as_records <- function(data) {
  lapply(seq_len(nrow(data)), function(i) as.list(data[i, ]))
}

preparar_edicion <- function(year) {
  edition_dir <- file.path(project_root, "exportaciones", as.character(year))
  csv_path <- file.path(edition_dir, "documentos_wrapped.csv")
  metrics_path <- file.path(edition_dir, "metricas.json")
  quality_path <- file.path(
    project_root, "informes", paste0("validacion_", year, ".json")
  )
  stm_path <- file.path(
    project_root, "informes", paste0("analisis_stm_", year, ".json")
  )
  terms_path <- file.path(
    edition_dir, "terminos_sociologia.json"
  )
  labels_path <- file.path(
    project_root, "referencias", "diccionarios", "etiquetas_stm.csv"
  )

  stop_if_missing(csv_path, "documentos de la edición")
  stop_if_missing(metrics_path, "métricas de la edición")
  stop_if_missing(quality_path, "validación de la edición")
  stop_if_missing(stm_path, "análisis STM de la edición")

  documentos <- read_csv(csv_path, show_col_types = FALSE) %>%
    mutate(
      fecha = as.Date(fecha),
      mes_num = as.integer(format(fecha, "%m"))
    )

  metricas <- fromJSON(metrics_path)
  calidad <- fromJSON(quality_path)
  stm <- fromJSON(stm_path)
  terminos <- if (file.exists(terms_path)) fromJSON(terms_path) else NULL
  etiquetas_manuales <- if (file.exists(labels_path)) {
    read_csv(labels_path, show_col_types = FALSE)
  } else {
    NULL
  }
  if (!is.null(etiquetas_manuales)) {
    # Estas etiquetas son decisiones editoriales manuales, no resultados del
    # STM. Deben revisarse antes de una publicación definitiva.
    required_labels <- c("topic", "etiqueta_visual")
    missing_labels <- setdiff(required_labels, names(etiquetas_manuales))
    if (length(missing_labels) > 0) {
      stop(
        "Faltan columnas en etiquetas_stm.csv: ",
        paste(missing_labels, collapse = ", "),
        call. = FALSE
      )
    }
    if (anyDuplicated(etiquetas_manuales$topic) > 0) {
      stop("etiquetas_stm.csv no puede repetir topics.", call. = FALSE)
    }
    if (any(!is.na(etiquetas_manuales$topic) &
            etiquetas_manuales$topic < 1) ||
        any(!is.na(etiquetas_manuales$topic) &
            etiquetas_manuales$topic > length(topic_columns))) {
      stop(
        "etiquetas_stm.csv contiene topics fuera del rango 1-15.",
        call. = FALSE
      )
    }
  }

  required <- c(
    "id_url", "fuente", "fecha", "n_parrafos", "n_parrafos_mencion",
    "n_menciones", "topic_dominante", "peso_dominante",
    "label_topic_dominante", topic_columns
  )
  missing <- setdiff(required, names(documentos))
  if (length(missing) > 0) {
    stop(
      "Faltan columnas STM o métricas en ", csv_path, ": ",
      paste(missing, collapse = ", "), call. = FALSE
    )
  }
  if (any(is.na(documentos$fecha))) {
    stop("Hay fechas inválidas en ", csv_path, call. = FALSE)
  }

  # Las etiquetas se toman de las asignaciones STM exportadas.
  etiquetas <- documentos %>%
    filter(!is.na(topic_dominante), !is.na(label_topic_dominante)) %>%
    transmute(
      topic = as.integer(topic_dominante),
      label = as.character(label_topic_dominante)
    ) %>%
    distinct(topic, .keep_all = TRUE)

  if (!is.null(stm$dominant_topics) && nrow(stm$dominant_topics) > 0) {
    etiquetas <- etiquetas %>%
      left_join(
        stm$dominant_topics %>% select(topic, terms_5),
        by = "topic"
      )
  } else {
    etiquetas$terms_5 <- NA_character_
  }

  if (!is.null(etiquetas_manuales)) {
    etiquetas <- etiquetas %>%
      left_join(etiquetas_manuales, by = "topic") %>%
      mutate(label = if_else(
        !is.na(etiqueta_visual) & etiqueta_visual != "",
        etiqueta_visual,
        label
      )) %>%
      select(topic, label, terms_5)
  }

  mensual <- documentos %>%
    group_by(mes_num) %>%
    summarise(
      noticias = n(),
      menciones = sum(as_number(n_menciones)),
      parrafos_mencion = sum(as_number(n_parrafos_mencion)),
      .groups = "drop"
    ) %>%
    arrange(mes_num) %>%
    mutate(
      mes = month_labels[mes_num],
      porcentaje = round(100 * noticias / sum(noticias), 2)
    ) %>%
    select(mes_num, mes, noticias, menciones, parrafos_mencion, porcentaje)

  medios <- documentos %>%
    group_by(fuente) %>%
    summarise(
      noticias = n(),
      menciones = sum(as_number(n_menciones)),
      .groups = "drop"
    ) %>%
    arrange(desc(noticias), fuente) %>%
    mutate(porcentaje = round(100 * noticias / sum(noticias), 2)) %>%
    select(fuente, noticias, menciones, porcentaje)

  topicos_dominantes <- documentos %>%
    filter(!is.na(topic_dominante)) %>%
    count(topic = as.integer(topic_dominante), name = "noticias") %>%
    left_join(etiquetas, by = "topic") %>%
    mutate(porcentaje = round(100 * noticias / sum(noticias), 2)) %>%
    arrange(desc(noticias), topic) %>%
    select(topic, label, terms_5, noticias, porcentaje)

  topicos_ponderados <- documentos %>%
    summarise(across(all_of(topic_columns), ~ mean(.x, na.rm = TRUE))) %>%
    pivot_longer(
      cols = all_of(topic_columns),
      names_to = "topic_col",
      values_to = "peso_relativo"
    ) %>%
    mutate(
      topic = as.integer(sub("topic_", "", topic_col)),
      peso_relativo = round(100 * peso_relativo, 2)
    ) %>%
    left_join(etiquetas, by = "topic") %>%
    arrange(desc(peso_relativo), topic) %>%
    select(topic, label, terms_5, peso_relativo)

  topic_time <- documentos %>%
    group_by(mes_num) %>%
    summarise(across(all_of(topic_columns), ~ mean(.x, na.rm = TRUE)),
              .groups = "drop") %>%
    pivot_longer(
      cols = all_of(topic_columns),
      names_to = "topic_col",
      values_to = "peso_relativo"
    ) %>%
    mutate(
      topic = as.integer(sub("topic_", "", topic_col)),
      mes = month_labels[mes_num],
      peso_relativo = round(100 * peso_relativo, 2)
    ) %>%
    left_join(etiquetas, by = "topic") %>%
    select(mes_num, mes, topic, label, terms_5, peso_relativo) %>%
    arrange(mes_num, topic)

  list(
    schema_version = "1.0.0",
    edition_year = year,
    period_from = metricas$period_from,
    period_to = metricas$period_to,
    cutoff_date = metricas$cutoff_date,
    cutoff_status = if (year == 2026) "provisional" else "confirmed",
    source = list(
      canonical = "WRAPPED_SOURCE_PATH",
      inputs = metricas$source_inputs
    ),
    scope = list(
      unit = "documento",
      filters = metricas$filters,
      topic_model = metricas$topic_model,
      topic_assignment = paste(
        "STM exportado: topic_dominante, peso_dominante,",
        "label_topic_dominante y topic_1 a topic_15"
      ),
      llm_status = "experimental_excluded"
    ),
    metrics = list(
      noticias = metricas$total_noticias,
      medios = metricas$total_medios,
      parrafos = metricas$total_parrafos,
      parrafos_mencion = metricas$total_parrafos_mencion,
      menciones = metricas$total_menciones,
      documentos_con_topic = metricas$documentos_con_topic,
      documentos_sin_topic = metricas$documentos_sin_topic,
      rango_fechas = metricas$rango_fechas
    ),
    monthly = as_records(mensual),
    media = as_records(medios),
    topics = list(
      dominant = as_records(topicos_dominantes),
      weighted = as_records(topicos_ponderados)
    ),
    topic_time = as_records(topic_time),
    lexical_terms = if (is.null(terminos)) list() else terminos$categories,
    quality = calidad$quality
  )
}

for (year in years) {
  datos <- preparar_edicion(year)
  output <- file.path(
    project_root, "exportaciones", as.character(year), "wrapped_data.json"
  )

  writeLines(
    toJSON(datos, pretty = TRUE, auto_unbox = TRUE, na = "null"),
    output,
    useBytes = TRUE
  )

  # Validación inmediata de sintaxis JSON.
  invisible(fromJSON(output))
  cat("Datos visuales generados:", output, "\n")
}
