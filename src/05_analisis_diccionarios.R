# Extracción reproducible de personas, instituciones y autores clásicos.
#
# Los diccionarios canónicos deben estar en:
#   referencias/diccionarios/personas.csv
#   referencias/diccionarios/instituciones.csv
#   referencias/diccionarios/autores_clasicos.csv
#
# Cada archivo requiere: entidad_canonica, variante_detectada.

suppressPackageStartupMessages({
  library(data.table)
  library(jsonlite)
})

fail <- function(...) stop(paste0(...), call. = FALSE)
root <- getwd()
year <- as.integer(Sys.getenv("WRAPPED_YEAR", "2026"))
corpus <- file.path(root, "exportaciones", as.character(year), "documentos_wrapped.csv")
if (!file.exists(corpus)) fail("No existe ", corpus, ". Ejecutar 02_preparar_documentos.R.")

docs <- fread(corpus, encoding = "UTF-8")
required <- c("id_url", "titulo", "texto", "fuente", "fecha")
missing <- setdiff(required, names(docs))
if (length(missing)) fail("Faltan columnas del corpus: ", paste(missing, collapse = ", "))

dictionary_dir <- file.path(root, "referencias", "diccionarios")
files <- c(
  personas = file.path(dictionary_dir, "personas.csv"),
  instituciones = file.path(dictionary_dir, "instituciones.csv"),
  autores_clasicos = file.path(dictionary_dir, "autores_clasicos.csv")
)
absent <- files[!file.exists(files)]
if (length(absent)) {
  fail("Faltan diccionarios canónicos:\n- ", paste(absent, collapse = "\n- "))
}

extract <- function(path, type) {
  dictionary <- fread(path, encoding = "UTF-8")
  required_dict <- c("entidad_canonica", "variante_detectada")
  missing_dict <- setdiff(required_dict, names(dictionary))
  if (length(missing_dict)) fail("Faltan columnas en ", path, ": ",
                                  paste(missing_dict, collapse = ", "))
  dictionary <- unique(dictionary[, .(
    entidad_canonica = as.character(entidad_canonica),
    variante_detectada = as.character(variante_detectada)
  )])
  rbindlist(lapply(seq_len(nrow(dictionary)), function(i) {
    entity <- dictionary$entidad_canonica[i]
    variant <- dictionary$variante_detectada[i]
    text <- paste(docs$titulo, docs$texto, sep = "\n")
    hits <- grepl(tolower(variant), tolower(text), fixed = TRUE)
    title_hits <- grepl(tolower(variant), tolower(docs$titulo), fixed = TRUE)
    if (!any(hits)) return(NULL)
    occurrences <- function(value) {
      found <- gregexpr(tolower(variant), tolower(value), fixed = TRUE)
      lengths(regmatches(value, found))
    }
    data.table(
      id_url = docs$id_url[hits],
      edicion = year,
      entidad_canonica = entity,
      variante_detectada = variant,
      tipo_entidad = type,
      cantidad_apariciones = occurrences(text[hits]),
      aparece_en_titulo = title_hits[hits],
      fuente = docs$fuente[hits],
      fecha = docs$fecha[hits],
      titulo = docs$titulo[hits]
    )
  }), fill = TRUE)
}

results <- rbindlist(Map(extract, files, names(files)), fill = TRUE)
output_dir <- file.path(root, "exportaciones", as.character(year))
dir.create(output_dir, showWarnings = FALSE)
output <- file.path(output_dir, "diccionario_entidades.csv")
fwrite(results, output, bom = TRUE)
cat("Extracciones por diccionario:", nrow(results), "\n")
cat("Salida:", output, "\n")
