# Exploración inicial del corpus.
#
# Ejecutar desde la raíz del proyecto. Cada expresión puede ejecutarse
# individualmente en la consola o en RStudio.
# Para evaluar todo el archivo y mostrar cada resultado:
# source("src/00_explorar_corpus.R", echo = TRUE, print.eval = TRUE)

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(stringr)
  library(tidyr)
})

corpus_path <- file.path(
  getwd(),
  "data",
  "raw",
  "corpus_4medios_2024-2026.csv"
)

if (!file.exists(corpus_path)) {
  stop("No existe el corpus: ", corpus_path, call. = FALSE)
}

corpus <- read_csv(corpus_path, show_col_types = FALSE) %>%
  mutate(
    fecha = as.Date(fecha),
    año = format(fecha, "%Y"),
    mes = format(fecha, "%Y-%m"),
    caracteres_texto = nchar(coalesce(texto, "")),
    palabras_texto = str_count(
      str_squish(coalesce(texto, "")),
      "\\S+"
    )
  )

# Estructura general
dim(corpus)
names(corpus)
dplyr::glimpse(corpus)

# Rango temporal
corpus %>%
  summarise(
    desde = min(fecha, na.rm = TRUE),
    hasta = max(fecha, na.rm = TRUE),
    dias = as.integer(hasta - desde) + 1L
  )

# Noticias por año
corpus %>%
  count(año, name = "noticias") %>%
  mutate(proporcion = noticias / sum(noticias))

# Noticias por mes
corpus %>%
  count(mes, name = "noticias") %>%
  mutate(proporcion = noticias / sum(noticias))

# Noticias por medio
corpus %>%
  count(fuente, name = "noticias", sort = TRUE) %>%
  mutate(proporcion = noticias / sum(noticias))

# Distribución por año y medio
corpus %>%
  count(año, fuente, name = "noticias") %>%
  group_by(año) %>%
  mutate(proporcion = noticias / sum(noticias)) %>%
  ungroup() %>%
  arrange(año, desc(noticias))

# Distribución mensual por medio
corpus %>%
  count(mes, fuente, name = "noticias") %>%
  complete(mes, fuente, fill = list(noticias = 0)) %>%
  group_by(mes) %>%
  mutate(proporcion = noticias / sum(noticias)) %>%
  ungroup() %>%
  arrange(mes, fuente)

# Control de identificadores y valores faltantes
corpus %>%
  summarise(
    filas = n(),
    ids_unicos = n_distinct(id_url),
    ids_duplicados = filas - ids_unicos,
    fechas_faltantes = sum(is.na(fecha)),
    medios_faltantes = sum(is.na(fuente) | fuente == ""),
    titulos_faltantes = sum(is.na(titulo) | titulo == ""),
    urls_faltantes = sum(is.na(url) | url == ""),
    textos_faltantes = sum(is.na(texto) | texto == "")
  )

# Longitud del texto
corpus %>%
  summarise(
    caracteres_min = min(caracteres_texto),
    caracteres_mediana = median(caracteres_texto),
    caracteres_media = mean(caracteres_texto),
    caracteres_max = max(caracteres_texto),
    palabras_min = min(palabras_texto),
    palabras_mediana = median(palabras_texto),
    palabras_media = mean(palabras_texto),
    palabras_max = max(palabras_texto)
  )
