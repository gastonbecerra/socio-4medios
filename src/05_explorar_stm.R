# Explorador Shiny del modelo STM.
#
# Ejecutar desde la raíz del proyecto:
#   Rscript src/05_explorar_stm.R
#
# Requiere haber ejecutado antes src/04_analisis_stm.R.
# La aplicación permite:
#   - seleccionar un tópico;
#   - ver los tópicos ordenados por predominancia;
#   - leer sus 20 noticias más representativas;
#   - guardar un título revisado y notas de trabajo;
#   - marcar tópicos para omitirlos de la pantalla 5;
#   - descargar las noticias del tópico seleccionado.
#
# Las anotaciones se guardan en:
#   data/analisis/stm/etiquetas_revisadas.csv

suppressPackageStartupMessages({
  library(dplyr)
  library(DT)
  library(readr)
  library(shiny)
})

root <- getwd()
stm_dir <- file.path(root, "data", "analisis", "stm")
labels_path <- file.path(stm_dir, "topicos_labels.csv")
representativos_path <- file.path(
  stm_dir,
  "documentos_representativos.csv"
)
documentos_path <- file.path(stm_dir, "documentos_topicos.csv")
annotations_path <- file.path(stm_dir, "etiquetas_revisadas.csv")

required_files <- c(labels_path, representativos_path, documentos_path)
if (any(!file.exists(required_files))) {
  stop(
    "Faltan salidas del STM:\n- ",
    paste(required_files[!file.exists(required_files)], collapse = "\n- "),
    "\nEjecutar antes src/04_analisis_stm.R.",
    call. = FALSE
  )
}

labels <- read_csv(labels_path, show_col_types = FALSE) %>%
  mutate(topic = as.integer(topic))

representativos <- read_csv(
  representativos_path,
  show_col_types = FALSE
) %>%
  mutate(topic = as.integer(topic), rank = as.integer(rank))

if (file.exists(annotations_path)) {
  annotations <- read_csv(annotations_path, show_col_types = FALSE) %>%
    mutate(topic = as.integer(topic))
} else {
  annotations <- labels %>%
    transmute(
      topic,
      label_modelo = label,
      terms_5,
      titulo_revisado = "",
      notas = "",
      omitir = FALSE,
      actualizado_en = ""
    )
}

if (!"omitir" %in% names(annotations)) {
  annotations$omitir <- FALSE
}

annotations <- labels %>%
  transmute(topic, label_modelo = label, terms_5) %>%
  left_join(
    annotations %>%
      select(topic, titulo_revisado, notas, omitir, actualizado_en),
    by = "topic"
  ) %>%
  mutate(
    titulo_revisado = coalesce(titulo_revisado, ""),
    notas = coalesce(notas, ""),
    omitir = coalesce(as.logical(omitir), FALSE),
    actualizado_en = coalesce(actualizado_en, "")
  )

documentos_topicos <- read_csv(
  documentos_path,
  show_col_types = FALSE
) %>%
  mutate(topic_dominante = as.integer(topic_dominante))

topic_counts <- documentos_topicos %>%
  count(topic = topic_dominante, name = "noticias") %>%
  mutate(porcentaje = round(100 * noticias / sum(noticias), 2)) %>%
  left_join(labels, by = "topic")

topic_choices <- setNames(
  labels$topic,
  paste0("T", labels$topic, " · ", labels$label)
)

ui <- fluidPage(
  titlePanel("Explorador STM · Sociología en los medios"),
  sidebarLayout(
    sidebarPanel(
      selectInput(
        "topic",
        "Tópico",
        choices = topic_choices,
        selected = labels$topic[[1]]
      ),
      sliderInput(
        "n_noticias",
        "Noticias representativas",
        min = 5,
        max = 20,
        value = 20,
        step = 5
      ),
      textInput(
        "titulo_revisado",
        "Título para la pantalla 5",
        value = ""
      ),
      textAreaInput(
        "notas",
        "Notas de revisión",
        value = "",
        rows = 5
      ),
      checkboxInput(
        "omitir",
        "Omitir este tópico de la pantalla 5",
        value = FALSE
      ),
      actionButton("guardar", "Guardar anotación"),
      downloadButton("descargar", "Descargar noticias"),
      br(),
      br(),
      textOutput("estado_guardado")
    ),
    mainPanel(
      fluidRow(
        column(
          12,
          h3("Tópicos ordenados por predominancia"),
          p("La predominancia se calcula por el tópico dominante de cada noticia."),
          DTOutput("resumen_topicos")
        )
      ),
      h3(textOutput("titulo_topic")),
      p(textOutput("terminos_topic")),
      uiOutput("noticias")
    )
  )
)

server <- function(input, output, session) {
  annotations_rv <- reactiveVal(annotations)

  selected_topic <- reactive({
    as.integer(input$topic)
  })

  selected_annotation <- reactive({
    annotations_rv() %>%
      filter(topic == selected_topic()) %>%
      slice_head(n = 1)
  })

  observeEvent(input$topic, {
    current <- selected_annotation()
    updateTextInput(
      session,
      "titulo_revisado",
      value = current$titulo_revisado[[1]] %||% ""
    )
    updateTextAreaInput(
      session,
      "notas",
      value = current$notas[[1]] %||% ""
    )
    updateCheckboxInput(
      session,
      "omitir",
      value = isTRUE(current$omitir[[1]])
    )
  }, ignoreInit = FALSE)

  output$titulo_topic <- renderText({
    current <- selected_annotation()
    revised <- current$titulo_revisado[[1]]
    if (nzchar(revised)) {
      paste0("T", selected_topic(), " · ", revised)
    } else {
      paste0("T", selected_topic(), " · ", current$label_modelo[[1]])
    }
  })

  output$terminos_topic <- renderText({
    current <- selected_annotation()
    paste("Términos del modelo:", current$terms_5[[1]])
  })

  topic_summary <- reactive({
    topic_counts %>%
      left_join(
        annotations_rv() %>%
          select(topic, titulo_revisado, omitir),
        by = "topic"
      ) %>%
      mutate(
        titulo = if_else(
          nzchar(titulo_revisado),
          titulo_revisado,
          label
        ),
        estado = if_else(omitir, "Omitir", "Incluir")
      ) %>%
      arrange(desc(noticias), topic) %>%
      mutate(orden = row_number()) %>%
      select(orden, topic, titulo, noticias, porcentaje, estado)
  })

  output$resumen_topicos <- DT::renderDT({
    DT::datatable(
      topic_summary(),
      rownames = FALSE,
      selection = "single",
      options = list(
        pageLength = 15,
        dom = "t",
        order = list(list(3, "desc"))
      ),
      colnames = c(
        "Orden", "Tópico", "Título", "Noticias", "%", "Estado"
      )
    )
  })

  observeEvent(input$resumen_topicos_rows_selected, {
    row <- input$resumen_topicos_rows_selected
    if (length(row) == 1) {
      selected <- topic_summary()$topic[[row]]
      updateSelectInput(session, "topic", selected = selected)
    }
  })

  selected_documents <- reactive({
    representativos %>%
      filter(topic == selected_topic()) %>%
      arrange(rank) %>%
      slice_head(n = input$n_noticias)
  })

  output$noticias <- renderUI({
    rows <- selected_documents()

    tagList(lapply(seq_len(nrow(rows)), function(i) {
      row <- rows[i, ]
      tags$article(
        style = "border:1px solid #ddd; border-radius:8px; padding:16px; margin:12px 0;",
        tags$strong(
          paste0("#", row$rank, " · ", row$titulo)
        ),
        tags$p(
          paste0(
            row$fuente, " · ", row$fecha,
            " · peso del tópico: ",
            round(row$peso_topic, 3)
          ),
          style = "color:#666;"
        ),
        tags$details(
          tags$summary("Leer texto"),
          tags$p(row$texto)
        )
      )
    }))
  })

  observeEvent(input$guardar, {
    current <- annotations_rv()
    index <- match(selected_topic(), current$topic)

    current$titulo_revisado[index] <- input$titulo_revisado
    current$notas[index] <- input$notas
    current$omitir[index] <- isTRUE(input$omitir)
    current$actualizado_en[index] <- format(
      Sys.time(),
      "%Y-%m-%d %H:%M:%S"
    )

    dir.create(dirname(annotations_path), recursive = TRUE, showWarnings = FALSE)
    write_csv(current, annotations_path, na = "")
    annotations_rv(current)

    output$estado_guardado <- renderText({
      paste("Guardado en", annotations_path)
    })
  })

  output$descargar <- downloadHandler(
    filename = function() {
      paste0("stm_topico_", selected_topic(), ".csv")
    },
    content = function(file) {
      write_csv(selected_documents(), file, na = "")
    }
  )
}

`%||%` <- function(value, fallback) {
  if (is.null(value) || is.na(value)) fallback else value
}

port <- as.integer(Sys.getenv("WRAPPED_SHINY_PORT", "8766"))
shiny::runApp(
  shinyApp(ui = ui, server = server),
  host = "127.0.0.1",
  port = port,
  launch.browser = TRUE
)
