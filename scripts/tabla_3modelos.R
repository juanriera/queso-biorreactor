library(dplyr)
library(readr)
library(gt)

resultados <- read_csv2("datos/comparacion_3modelos.csv",
                        locale = locale(encoding = "ISO-8859-1"),
                        show_col_types = FALSE)

resultados |>
  mutate(modelo = factor(modelo, levels = c("Logistica", "Gompertz", "Richards"))) |>
  arrange(modelo, cepa, temperatura) |>
  group_by(modelo) |>
  mutate(cepa = if_else(duplicated(cepa), "", as.character(cepa))) |>
  ungroup() |>
  select(modelo, cepa, temperatura, K, r, Vmax, nu, R2, AIC, BIC) |>
  gt(groupname_col = "modelo") |>
  tab_header(
    title    = "Comparación de modelos de acidificación",
    subtitle = "Cepas MA11 y TA050 — Datos Danisco/IFF (t ≤ 14 h)"
  ) |>
  fmt_number(columns = c(K, r, Vmax, nu), decimals = 3) |>
  fmt_number(columns = R2,            decimals = 4) |>
  fmt_number(columns = c(AIC, BIC),   decimals = 1) |>
  sub_missing(columns = everything(), missing_text = "") |>
  cols_label(
    cepa        = "Cepa",
    temperatura = "Temp. (°C)",
    K           = md("*K*"),
    r           = md("*r*"),
    Vmax        = md("*V*~max~"),
    nu          = md("*ν*"),
    R2          = md("R²"),
    AIC         = "AIC",
    BIC         = "BIC"
  ) |>
  tab_spanner(label = "Parámetros",        columns = c(K, r, Vmax, nu)) |>
  tab_spanner(label = "Calidad de ajuste", columns = c(R2, AIC, BIC)) |>
  tab_style(
    style     = cell_text(weight = "bold"),
    locations = cells_row_groups()
  ) |>
  tab_style(
    style     = cell_fill(color = "#f0f5fb"),
    locations = cells_row_groups()
  ) 
  

