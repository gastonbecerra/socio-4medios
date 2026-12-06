# Dashboard de revisión de tópicos STM.
#
# Ejecutar desde la raíz del proyecto:
#   shiny::runApp("dashboard_stm")
#
# El dashboard solo ayuda a revisar los términos exportados por el STM.
# No modifica etiquetas_stm.csv: las etiquetas editoriales se anotan allí
# y luego se regenera wrapped_data.json.

suppressPackageStartupMessages({
  library(shiny)
  library(jsonlite)
})

root <- normalizePath(".", mustWork = TRUE)

available_years <- c(2025, 2026)

load_stm <- function(year) {
  path <- file.path(
    root, "informes", paste0("analisis_stm_", year, ".json")
  )
  if (!file.exists(path)) {
    return(NULL)
  }
  fromJSON(path, simplifyVector = TRUE)
}

ui <- fluidPage(
  titlePanel("Revisión de tópicos STM"),
  sidebarLayout(
    sidebarPanel(
      selectInput(
        "year",
        "Edición",
        choices = available_years,
        selected = 2026
      ),
      selectInput(
        "topic",
        "Tópico",
        choices = NULL
      ),
      tags$hr(),
      p(
        "Los términos se ordenan por beta y se muestran los cinco primeros.",
        class = "text-muted"
      ),
      p(
        "Anotá la etiqueta editorial en ",
        tags$code("referencias/diccionarios/etiquetas_stm.csv"),
        "."
      )
    ),
    mainPanel(
      h3(textOutput("summary")),
      plotOutput("topic_plot", height = "500px"),
      h3("Términos del tópico seleccionado"),
      tableOutput("terms_table"),
      h3("Tópicos por cantidad de noticias"),
      tableOutput("topics_table")
    )
  )
)

server <- function(input, output, session) {
  stm_data <- reactive({
    load_stm(as.integer(input$year))
  })

  topics <- reactive({
    data <- stm_data()
    if (is.null(data) || is.null(data$dominant_topics)) {
      return(data.frame())
    }
    data$dominant_topics
  })

  observe({
    data <- topics()
    if (nrow(data) == 0) {
      updateSelectInput(session, "topic", choices = character())
      return()
    }
    choices <- setNames(
      as.character(data$topic),
      paste0(data$topic, " — ", data$terms_5)
    )
    updateSelectInput(
      session,
      "topic",
      choices = choices,
      selected = as.character(data$topic[[1]])
    )
  })

  output$summary <- renderText({
    data <- stm_data()
    if (is.null(data)) {
      return("No hay análisis STM generado para esta edición.")
    }
    paste0(
      data$edition_year, " · ",
      data$denominator, " documentos con asignación · ",
      data$documentos_sin_topic, " sin asignación"
    )
  })

  output$topic_plot <- renderPlot({
    data <- topics()
    validate(need(nrow(data) > 0, "No hay datos STM para mostrar."))

    data <- data[order(data$noticias, decreasing = TRUE), ]
    barplot(
      height = data$noticias,
      names.arg = data$topic,
      col = "#6b1bcf",
      border = NA,
      las = 2,
      ylab = "Noticias",
      xlab = "Tópico",
      main = "Noticias con tópico dominante"
    )
  })

  output$terms_table <- renderTable({
    data <- stm_data()
    validate(need(!is.null(data), "No hay análisis STM."))
    terms <- data$topic_terms
    terms[terms$topic == as.integer(input$topic), c("topic", "term", "beta")]
  }, digits = 4)

  output$topics_table <- renderTable({
    data <- topics()
    validate(need(nrow(data) > 0, "No hay datos STM."))
    data[, c("topic", "terms_5", "noticias", "porcentaje")]
  }, digits = 2)
}

shinyApp(ui, server)
