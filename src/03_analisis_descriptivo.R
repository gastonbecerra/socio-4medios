# Análisis descriptivo reproducible de una edición.
#
# Ejecutar después de 02_preparar_documentos.R:
#   Rscript src/03_analisis_descriptivo.R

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
required <- c("id_url", "fuente", "fecha", "n_parrafos",
              "n_parrafos_mencion", "n_menciones")
missing <- setdiff(required, names(docs))
if (length(missing)) fail("Faltan columnas: ", paste(missing, collapse = ", "))

num <- function(x) as.numeric(fifelse(is.na(x), 0, x))
docs[, fecha := as.Date(fecha)]
docs[, mes := format(fecha, "%Y-%m")]

monthly <- docs[, .(
  noticias = .N,
  parrafos = sum(num(n_parrafos)),
  parrafos_mencion = sum(num(n_parrafos_mencion)),
  menciones = sum(num(n_menciones))
), by = mes][order(mes)]

media <- docs[, .(
  noticias = .N,
  menciones = sum(num(n_menciones))
), by = fuente][order(-noticias, fuente)]

result <- list(
  edition_year = year,
  unit = "documento",
  total = list(
    noticias = nrow(docs),
    medios = uniqueN(docs$fuente),
    parrafos = sum(num(docs$n_parrafos)),
    parrafos_mencion = sum(num(docs$n_parrafos_mencion)),
    menciones = sum(num(docs$n_menciones))
  ),
  monthly = unname(split(monthly, seq_len(nrow(monthly)))),
  media = unname(split(media, seq_len(nrow(media)))),
  denominators = list(
    noticias = nrow(docs),
    medios = uniqueN(docs$fuente)
  )
)

dir.create(file.path(root, "informes"), showWarnings = FALSE)
output <- file.path(root, "informes", paste0("analisis_descriptivo_", year, ".json"))
writeLines(toJSON(result, pretty = TRUE, auto_unbox = TRUE, na = "null"), output)
cat("Análisis descriptivo:", output, "\n")
