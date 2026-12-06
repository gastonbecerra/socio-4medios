# Análisis de menciones léxicas.
#
# Ejecutar desde la raíz del proyecto:
#   Rscript src/02_menciones.R
#
# Lee el corpus local y genera data/analisis/menciones.json.
# Las categorías pueden superponerse si una variante pertenece a más de una
# regla, por lo que sus noticias no deben sumarse entre sí.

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
  "menciones.json"
)

if (!file.exists(corpus_path)) {
  stop("No existe el corpus: ", corpus_path, call. = FALSE)
}

criterios <- tibble(
  criterio = c(
    "sociologia",
    "sociologo",
    "sociologa",
    "sociologico"
  ),
  etiqueta = c(
    "sociología",
    "sociólogo",
    "socióloga",
    "sociológico/a"
  ),
  patron = c(
    "\\bsociolog(?:ía|ia)s?\\b",
    "\\bsoci[oó]logos?\\b",
    "\\bsoci[oó]logas?\\b",
    "\\bsociol[oó]gic[oa]s?\\b"
  )
)

corpus <- read_csv(corpus_path, show_col_types = FALSE) %>%
  mutate(
    fecha = as.Date(fecha),
    anio = format(fecha, "%Y"),
    mes = format(fecha, "%Y-%m"),
    texto = coalesce(texto, "")
  )

conteos <- map_dfc(seq_len(nrow(criterios)), function(i) {
  tibble(
    !!criterios$criterio[[i]] := str_count(
      corpus$texto,
      regex(criterios$patron[[i]], ignore_case = TRUE)
    )
  )
})

documentos <- bind_cols(
  corpus %>% select(id_url, fuente, fecha, anio, mes),
  conteos
)

noticias_por_mes <- documentos %>%
  count(mes, name = "noticias_mes")

noticias_por_medio <- documentos %>%
  count(fuente, name = "noticias_medio")

menciones_largo <- documentos %>%
  pivot_longer(
    cols = all_of(criterios$criterio),
    names_to = "criterio",
    values_to = "apariciones"
  ) %>%
  left_join(criterios %>% select(criterio, etiqueta), by = "criterio") %>%
  mutate(
    noticia_con_aparicion = apariciones > 0
  )

por_criterio <- menciones_largo %>%
  group_by(criterio, etiqueta) %>%
  summarise(
    noticias_con_aparicion = sum(noticia_con_aparicion),
    apariciones = sum(apariciones),
    porcentaje_noticias = round(
      100 * noticias_con_aparicion / n_distinct(documentos$id_url),
      2
    ),
    .groups = "drop"
  ) %>%
  arrange(desc(noticias_con_aparicion), criterio)

por_mes <- menciones_largo %>%
  group_by(mes, criterio, etiqueta) %>%
  summarise(
    noticias_con_aparicion = sum(noticia_con_aparicion),
    apariciones = sum(apariciones),
    .groups = "drop"
  ) %>%
  left_join(noticias_por_mes, by = "mes") %>%
  mutate(
    porcentaje_noticias = round(
      100 * noticias_con_aparicion / noticias_mes,
      2
    )
  ) %>%
  ungroup() %>%
  arrange(mes, desc(noticias_con_aparicion), criterio)

por_medio <- menciones_largo %>%
  group_by(fuente, criterio, etiqueta) %>%
  summarise(
    noticias_con_aparicion = sum(noticia_con_aparicion),
    apariciones = sum(apariciones),
    .groups = "drop"
  ) %>%
  left_join(noticias_por_medio, by = "fuente") %>%
  mutate(
    porcentaje_noticias = round(
      100 * noticias_con_aparicion / noticias_medio,
      2
    )
  ) %>%
  ungroup() %>%
  arrange(fuente, desc(noticias_con_aparicion), criterio)

resultado <- list(
  corpus = "corpus_4medios_2024-2026",
  criterios = criterios %>% select(criterio, etiqueta, patron),
  totales = list(
    noticias = nrow(documentos),
    apariciones = sum(menciones_largo$apariciones),
    noticias_con_aparicion = n_distinct(
      menciones_largo$id_url[menciones_largo$noticia_con_aparicion]
    )
  ),
  por_criterio = por_criterio,
  por_mes = por_mes,
  por_medio = por_medio
)

dir.create(dirname(output_path), recursive = TRUE, showWarnings = FALSE)
write_json(resultado, output_path, pretty = TRUE, auto_unbox = TRUE, na = "null")
