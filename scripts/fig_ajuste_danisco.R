library(tidyverse)

# ── Datos ─────────────────────────────────────────────────────────────────────
T_MAX <- 14

datos <- read_csv2(
  "datos/curvas-pH-Danisco.csv",
  locale = locale(encoding = "ISO-8859-1"),
  show_col_types = FALSE
) |>
  mutate(cepa = factor(cepa), temperatura = factor(temperatura)) |>
  filter(hora <= T_MAX)

# ── Funciones de modelo ───────────────────────────────────────────────────────
gompertz  <- function(t, A, K, r, t0)     K + (A-K) * exp(-exp(r*(t-t0)))
logistica <- function(t, A, K, r, t0)     K + (A-K) / (1 + exp(r*(t-t0)))
richards  <- function(t, A, K, r, t0, nu) K + (A-K) * (1 + nu*exp(r*(t-t0)))^(-1/nu)

# ── Ajuste por grupo ──────────────────────────────────────────────────────────
ajustar_gomp <- function(df) {
  A_ini  <- max(df$pH); K_ini <- min(df$pH)
  t0_ini <- df$hora[which.min(abs(df$pH - (A_ini + K_ini) / 2))]
  tryCatch(
    nls(pH ~ gompertz(hora, A, K, r, t0), data = df,
        start = list(A=A_ini, K=K_ini, r=0.5, t0=t0_ini),
        algorithm = "port",
        lower = list(A=5.0, K=3.5, r=0.01, t0=0),
        upper = list(A=7.5, K=6.5, r=5.0,  t0=T_MAX),
        control = nls.control(maxiter = 500)),
    error = function(e) NULL)
}

ajustar_log <- function(df) {
  A_ini  <- max(df$pH); K_ini <- min(df$pH)
  t0_ini <- df$hora[which.min(abs(df$pH - (A_ini + K_ini) / 2))]
  tryCatch(
    nls(pH ~ logistica(hora, A, K, r, t0), data = df,
        start = list(A=A_ini, K=K_ini, r=0.5, t0=t0_ini),
        algorithm = "port",
        lower = list(A=5.0, K=3.5, r=0.01, t0=0),
        upper = list(A=7.5, K=6.5, r=5.0,  t0=T_MAX),
        control = nls.control(maxiter = 500)),
    error = function(e) NULL)
}

ajustar_rich <- function(df) {
  A_ini  <- max(df$pH); K_ini <- min(df$pH)
  t0_ini <- df$hora[which.min(abs(df$pH - (A_ini + K_ini) / 2))]
  tryCatch(
    nls(pH ~ richards(hora, A, K, r, t0, nu), data = df,
        start = list(A=A_ini, K=K_ini, r=0.5, t0=t0_ini, nu=1.0),
        algorithm = "port",
        lower = list(A=5.0, K=3.5, r=0.01, t0=0,     nu=0.01),
        upper = list(A=7.5, K=6.5, r=5.0,  t0=T_MAX, nu=10.0),
        control = nls.control(maxiter = 1000)),
    error = function(e) NULL)
}

# ── Predicciones ──────────────────────────────────────────────────────────────
t_seq <- seq(0, T_MAX, by = 0.05)

pred_df <- datos |>
  group_by(cepa, temperatura) |>
  reframe({
    df <- pick(everything())
    mg <- ajustar_gomp(df)
    ml <- ajustar_log(df)
    mr <- ajustar_rich(df)
    bind_rows(
      if (!is.null(mg)) tibble(hora = t_seq,
        pH = predict(mg, newdata = tibble(hora = t_seq)),
        modelo = "Gompertz"),
      if (!is.null(ml)) tibble(hora = t_seq,
        pH = predict(ml, newdata = tibble(hora = t_seq)),
        modelo = "Logistica"),
      if (!is.null(mr)) tibble(hora = t_seq,
        pH = predict(mr, newdata = tibble(hora = t_seq)),
        modelo = "Richards")
    )
  }) |>
  mutate(modelo = factor(modelo, levels = c("Gompertz", "Logistica", "Richards")))

# ── Paletas ───────────────────────────────────────────────────────────────────
colores_temp <- c("25" = "#E63946", "32" = "#457B9D", "37" = "#2D6A4F")
lty_modelo   <- c("Gompertz" = "dashed", "Logistica" = "dotted", "Richards" = "solid")

# ── Función de gráfico ────────────────────────────────────────────────────────
grafico_cepa <- function(cepa_sel, ylim = c(4.0, 7.0)) {
  ggplot() +
    geom_point(
      data = datos |> filter(cepa == cepa_sel),
      aes(x = hora, y = pH, color = temperatura),
      size = 1.5, alpha = 0.6
    ) +
    geom_line(
      data = pred_df |> filter(cepa == cepa_sel),
      aes(x = hora, y = pH, color = temperatura, linetype = modelo),
      linewidth = 0.9
    ) +
    scale_color_manual(values = colores_temp, name = "T\u00aa (\u00b0C)") +
    scale_linetype_manual(values = lty_modelo, name = "Modelo") +
    scale_x_continuous(breaks = seq(0, T_MAX, by = 2)) +
    scale_y_continuous(limits = ylim,
                       breaks = seq(ylim[1], ylim[2], by = 0.2)) +
    labs(
      title    = paste("Cepa", cepa_sel, "\u2014 ajuste Gompertz, Log\u00edstica y Richards"),
      subtitle = paste("Datos limitados a t \u2264", T_MAX, "h"),
      x        = "Tiempo (horas)",
      y        = "pH"
    ) +
    theme_bw(base_size = 11) +
    theme(
      legend.position  = "right",
      panel.grid.minor = element_blank()
    )
}

# ── Exportar ──────────────────────────────────────────────────────────────────
grafico_cepa("MA",    ylim = c(4.0, 7.0))
ggsave("imagenes/06-danisco-fig-ajuste-MA.png",
       width = 9, height = 5.5, dpi = 150)

grafico_cepa("TA050", ylim = c(4.0, 7.5))
ggsave("imagenes/06-danisco-fig-ajuste-TA050.png",
       width = 9, height = 5.5, dpi = 150)
