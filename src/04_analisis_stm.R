# Análisis STM reducido a tópicos dominantes.
#
# No calcula evolución temporal ni pesos mensuales. Usa exclusivamente las
# asignaciones STM exportadas por el proyecto fuente.

suppressPackageStartupMessages({
  library(data.table)
  library(jsonlite)
})

fail <- function(...) stop(paste0(...), call. = FALSE)
root <- getwd()
year <- as.integer(Sys.getenv("WRAPPED_YEAR", "2026"))
input <- file.path(root, "exportaciones", as.character(year), "documentos_wrapped.csv")
if (!file.exists(input)) fail("No existe ", input, ". Ejecutar 02_preparar_documentos.R.")

docs <- fread(input, encoding = "UTF-8")
required <- c("id_url", "topic_dominante", "label_topic_dominante")
missing <- setdiff(required, names(docs))
if (length(missing)) fail("Faltan columnas STM: ", paste(missing, collapse = ", "))

with_topic <- docs[!is.na(topic_dominante)]
topics <- with_topic[, .(noticias = .N), by = .(
  topic = as.integer(topic_dominante),
  label = as.character(label_topic_dominante)
)][order(-noticias, topic)]
topics[, porcentaje := round(100 * noticias / sum(noticias), 2)]

result <- list(
  edition_year = year,
  model = Sys.getenv("WRAPPED_TOPIC_MODEL", "sin_parrafos_mencion"),
  unit = "documento",
  denominator = nrow(with_topic),
  documentos_sin_topic = nrow(docs) - nrow(with_topic),
  dominant_topics = unname(split(topics, seq_len(nrow(topics))))
)

dir.create(file.path(root, "informes"), showWarnings = FALSE)
output <- file.path(root, "informes", paste0("analisis_stm_", year, ".json"))
writeLines(toJSON(result, pretty = TRUE, auto_unbox = TRUE, na = "null"), output)
cat("Análisis STM:", output, "\n")
