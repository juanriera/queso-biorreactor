library(dplyr)
library(readr)
library(tidyr)
library(gt)

resultados <- read_csv2("datos/comparacion_3modelos.csv",
                        locale = locale(encoding = "ISO-8859-1"),
                        show_col_types = FALSE)
resultados |>
  filter(modelo == "Logistica") |>
  select(cepa, temperatura, Vmax) |>
  pivot_wider(names_from = temperatura, values_from = Vmax) |>
  gt(rowname_col = "cepa") |>
  tab_header(
    title    = md("Velocidad máxima de acidificación (*V*~max~)"),
    subtitle = "Modelo logístico — Cepas MA11 y TA050"
  ) |>
  fmt_number(columns = where(is.numeric), decimals = 3) |>
  sub_missing(columns = everything(), missing_text = "") |>
  tab_spanner(label = "Temperatura (°C)", columns = where(is.numeric)) |>
  cols_label(cepa = "Cepa") |>
  tab_style(
    style     = cell_text(weight = "bold"),
    locations = cells_stub()
  )
