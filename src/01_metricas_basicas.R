# Métricas básicas del corpus.
#
# Ejecutar desde la raíz del proyecto:
#   Rscript src/01_metricas_basicas.R
#
# Lee el corpus local y genera data/analisis/metricas_basicas.json.

suppressPackageStartupMessages({
  library(dplyr)
  library(jsonlite)
  library(purrr)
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

output_path <- file.path(
  getwd(),
  "data",
  "analisis",
  "metricas_basicas.json"
)

if (!file.exists(corpus_path)) {
  stop("No existe el corpus: ", corpus_path, call. = FALSE)
}

contar_parrafos <- function(texto) {
  texto %>%
    str_split("\\r?\\n\\s*\\r?\\n") %>%
    map_int(~ sum(nzchar(str_squish(.x))))
}

corpus <- read_csv(corpus_path, show_col_types = FALSE) %>%
  mutate(
    fecha = as.Date(fecha),
    anio = format(fecha, "%Y"),
    mes = format(fecha, "%Y-%m"),
    caracteres_texto = nchar(coalesce(texto, "")),
    palabras_texto = str_count(str_squish(coalesce(texto, "")), "\\S+"),
    parrafos_texto = contar_parrafos(coalesce(texto, ""))
  )

totales <- corpus %>%
  summarise(
    noticias = n(),
    medios = n_distinct(fuente),
    palabras = sum(palabras_texto),
    palabras_promedio = mean(palabras_texto),
    palabras_mediana = median(palabras_texto),
    parrafos = sum(parrafos_texto),
    parrafos_promedio = mean(parrafos_texto),
    parrafos_mediana = median(parrafos_texto),
    caracteres = sum(caracteres_texto)
  )

por_anio <- corpus %>%
  count(anio, name = "noticias") %>%
  mutate(proporcion = round(100 * noticias / sum(noticias), 2)) %>%
  arrange(anio)

por_mes <- corpus %>%
  count(mes, name = "noticias") %>%
  mutate(proporcion = round(100 * noticias / sum(noticias), 2)) %>%
  arrange(mes)

por_medio <- corpus %>%
  group_by(fuente) %>%
  summarise(
    noticias = n(),
    palabras = sum(palabras_texto),
    parrafos = sum(parrafos_texto),
    palabras_promedio = mean(palabras_texto),
    parrafos_promedio = mean(parrafos_texto),
    .groups = "drop"
  ) %>%
  mutate(proporcion = round(100 * noticias / sum(noticias), 2)) %>%
  arrange(desc(noticias), fuente)

por_mes_medio <- corpus %>%
  count(mes, fuente, name = "noticias") %>%
  complete(mes, fuente, fill = list(noticias = 0)) %>%
  group_by(mes) %>%
  mutate(proporcion = round(100 * noticias / sum(noticias), 2)) %>%
  ungroup() %>%
  arrange(mes, fuente)

por_mes_texto <- corpus %>%
  group_by(mes) %>%
  summarise(
    noticias = n(),
    palabras = sum(palabras_texto),
    palabras_promedio = mean(palabras_texto),
    parrafos = sum(parrafos_texto),
    parrafos_promedio = mean(parrafos_texto),
    .groups = "drop"
  ) %>%
  arrange(mes)

resultado <- list(
  corpus = "corpus_4medios_2024-2026",
  periodo = list(
    desde = as.character(min(corpus$fecha)),
    hasta = as.character(max(corpus$fecha))
  ),
  totales = as.list(totales),
  por_anio = por_anio,
  por_mes = por_mes,
  por_medio = por_medio,
  por_mes_medio = por_mes_medio,
  por_mes_texto = por_mes_texto
)

dir.create(dirname(output_path), recursive = TRUE, showWarnings = FALSE)
write_json(resultado, output_path, pretty = TRUE, auto_unbox = TRUE, na = "null")
