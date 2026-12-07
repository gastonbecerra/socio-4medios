# Ajuste local del modelo STM sobre documentos completos.
#
# Ejecutar desde la raíz del proyecto:
#   Rscript src/04_analisis_stm.R
#
# Este script no depende de diarios-sociologia ni de archivos de párrafos.
# Cada noticia es un documento. Antes de modelar, elimina del texto las formas
# léxicas de Sociología para que el modelo no se organice por la palabra
# buscada sino por el contexto temático de cada noticia.
#
# El script no realiza llamadas externas.

suppressPackageStartupMessages({
  library(dplyr)
  library(jsonlite)
  library(quanteda)
  library(readr)
  library(stm)
  library(stringr)
  library(tibble)
  library(tidytext)
})

root <- getwd()
corpus_path <- file.path(
  root,
  "data",
  "raw",
  "corpus_4medios_2024-2026.csv"
)
output_dir <- file.path(root, "data", "analisis", "stm")
output_json <- file.path(root, "data", "analisis", "stm.json")

if (!file.exists(corpus_path)) {
  stop("No existe el corpus: ", corpus_path, call. = FALSE)
}

# Parámetros del modelo.
k <- 15
seed <- 123
min_palabras_doc <- 100
min_term_chars <- 4

# Esta expresión cubre:
# sociología, sociologia, sociólogo/sociólogos,
# socióloga/sociólogas, sociológico/a/os/as.
# Se eliminan las palabras, pero se conserva el resto del texto.
patron_sociologia <- paste0(
  "\\bsoci[oó]log(",
  "ía|ia|o|os|a|as|ic[oa]s?",
  ")\\b"
)

stopwords_custom <- c(
  "año", "años", "día", "días", "puede", "pueden", "hay", "vez",
  "bien", "mal", "así", "dos", "tres", "cada", "mismo", "mucho",
  "poco", "todo", "solo", "sino", "después", "antes", "durante",
  "entre", "sobre", "según", "donde", "cuando", "porque", "aunque",
  "como", "cómo", "ser", "estar", "haber", "tener", "hacer", "decir",
  "poder", "deber", "creer", "hablar", "llevar", "dejar", "seguir",
  "encontrar", "llamar", "pasar", "empezar", "salir", "volver",
  "tomar", "conocer", "vivir", "sentir", "tratar", "mirar", "nota",
  "informe", "segundo", "primero", "nuevo", "nueva", "parte", "forma",
  "manera", "caso", "tipo", "lado", "frente", "menos", "más", "aún",
  "sólo", "solo", "infobae", "clarín", "clarin", "nación", "nacion",
  "perfil"
)

stopwords_es <- unique(c(
  quanteda::stopwords("spanish"),
  stopwords_custom
))

# 1. Leer una fila completa por noticia.
corpus <- read_csv(corpus_path, show_col_types = FALSE) %>%
  transmute(
    id_url = as.character(id_url),
    fuente = as.character(fuente),
    fecha = as.Date(fecha),
    titulo = coalesce(as.character(titulo), ""),
    url = coalesce(as.character(url), ""),
    texto = coalesce(as.character(texto), "")
  ) %>%
  mutate(
    texto_original = str_squish(paste(titulo, texto)),
    texto_modelado = texto_original %>%
      str_replace_all(
        regex(patron_sociologia, ignore_case = TRUE),
        " "
      ) %>%
      str_squish(),
    n_palabras_original = str_count(texto_original, "\\S+"),
    n_palabras_modelado = str_count(texto_modelado, "\\S+")
  ) %>%
  filter(n_palabras_modelado >= min_palabras_doc)

if (nrow(corpus) < 20) {
  stop("Hay menos de 20 documentos utilizables para STM.", call. = FALSE)
}

# 2. Crear el corpus y quitar puntuación, símbolos y números.
corpus_q <- quanteda::corpus(
  corpus$texto_modelado,
  docvars = corpus %>% select(id_url, fuente, fecha)
)
docnames(corpus_q) <- corpus$id_url

tokens_q <- quanteda::tokens(
  corpus_q,
  remove_punct = TRUE,
  remove_symbols = TRUE,
  remove_numbers = TRUE
) %>%
  quanteda::tokens_remove(stopwords_es) %>%
  quanteda::tokens_select(min_nchar = min_term_chars)

dfm_q <- quanteda::dfm(tokens_q)

# 3. Conservar términos presentes en al menos 2% y como máximo 80% de los
# documentos. Esto reduce ruido y términos excesivamente generales.
min_count <- max(2, floor(ndoc(dfm_q) * 0.02))
max_count <- floor(ndoc(dfm_q) * 0.80)

dfm_q <- quanteda::dfm_trim(
  dfm_q,
  min_docfreq = min_count,
  max_docfreq = max_count,
  docfreq_type = "count"
)

docs_con_tokens <- which(rowSums(dfm_q) > 0)
dfm_q <- dfm_q[docs_con_tokens, ]
corpus_modelo <- corpus[match(docnames(dfm_q), corpus$id_url), ]

if (ndoc(dfm_q) < 20) {
  stop("Hay menos de 20 documentos con términos utilizables.", call. = FALSE)
}

if (k >= ndoc(dfm_q)) {
  k <- ndoc(dfm_q) - 1
}

# 4. Convertir la matriz al formato requerido por STM y ajustar el modelo.
stm_docs <- quanteda::convert(dfm_q, to = "stm")

set.seed(seed)
modelo <- stm::stm(
  documents = stm_docs$documents,
  vocab = stm_docs$vocab,
  K = k,
  init.type = "Spectral",
  seed = seed,
  verbose = TRUE
)

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
saveRDS(modelo, file.path(output_dir, "modelo_stm.rds"))

# 5. Extraer proporciones por documento.
theta <- as_tibble(modelo$theta, .name_repair = "minimal")
names(theta) <- paste0("topic_", seq_len(k))
theta$id_url <- docnames(dfm_q)

topic_cols <- paste0("topic_", seq_len(k))

# 6. Extraer términos principales de cada tópico.
beta <- tidy(modelo, matrix = "beta") %>%
  mutate(topic = as.integer(topic)) %>%
  arrange(topic, desc(beta), term)

topicos <- beta %>%
  group_by(topic) %>%
  slice_head(n = 20) %>%
  ungroup()

labels <- topicos %>%
  group_by(topic) %>%
  summarise(
    label = paste(head(term, 3), collapse = ", "),
    terms_5 = paste(head(term, 5), collapse = ", "),
    .groups = "drop"
  )

# 7. Asignar un tópico dominante a cada noticia.
documentos_topicos <- corpus_modelo %>%
  select(
    id_url, fuente, fecha, titulo, url, texto,
    n_palabras_original, n_palabras_modelado
  ) %>%
  inner_join(theta, by = "id_url") %>%
  mutate(
    topic_dominante = max.col(as.matrix(across(all_of(topic_cols)))),
    peso_dominante = apply(
      as.matrix(across(all_of(topic_cols))),
      1,
      max
    )
  ) %>%
  left_join(labels, by = c("topic_dominante" = "topic"))

dominant <- documentos_topicos %>%
  count(
    topic = topic_dominante,
    label,
    terms_5,
    name = "noticias"
  ) %>%
  mutate(
    porcentaje = round(100 * noticias / sum(noticias), 2)
  ) %>%
  arrange(desc(noticias), topic)

# 8. Seleccionar noticias representativas para la revisión humana.
# Se guardan las 20 noticias con mayor peso de cada tópico, no solamente las
# noticias cuyo tópico sea dominante.
representativos <- bind_rows(lapply(seq_len(k), function(topic) {
  topic_col <- topic_cols[[topic]]

  documentos_topicos %>%
    arrange(desc(.data[[topic_col]])) %>%
    slice_head(n = 20) %>%
    transmute(
      topic = topic,
      rank = row_number(),
      peso_topic = .data[[topic_col]],
      id_url,
      fuente,
      fecha,
      titulo,
      url,
      texto,
      topic_dominante,
      peso_dominante
    )
})) %>%
  left_join(labels, by = "topic")

# 9. Escribir salidas derivadas.
write_csv(
  documentos_topicos,
  file.path(output_dir, "documentos_topicos.csv")
)
write_csv(
  representativos,
  file.path(output_dir, "documentos_representativos.csv")
)
write_csv(topicos, file.path(output_dir, "topicos.csv"))
write_csv(labels, file.path(output_dir, "topicos_labels.csv"))

stm_result <- list(
  corpus = "corpus_4medios_2024-2026",
  model = "STM local sobre documentos completos",
  k = k,
  seed = seed,
  input = "data/raw/corpus_4medios_2024-2026.csv",
  preprocessing = list(
    unidad = "noticia completa",
    texto = "título y texto",
    formas_eliminadas = "sociología, sociologia, sociólogo, socióloga, sociológico/a",
    párrafos = "no se separan"
  ),
  documentos_corpus = nrow(corpus),
  documentos_modelo = nrow(documentos_topicos),
  dominant = dominant,
  topic_terms = topicos,
  representativos = "data/analisis/stm/documentos_representativos.csv"
)

write_json(
  stm_result,
  output_json,
  pretty = TRUE,
  auto_unbox = TRUE,
  na = "null"
)
