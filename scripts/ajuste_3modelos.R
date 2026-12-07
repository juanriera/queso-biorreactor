# Ajuste de tres modelos sigmoides (Gompertz, logístico y Richards) a las curvas
# de pH de los fermentos MA11 y TA050 de Danisco, publicadas por Gaüzère (2012),
# diapositivas 33 y 34, y digitalizadas (80-90 puntos por curva).
# Temperaturas del MA11 según la leyenda original (rojo 25, azul 32, verde 37 °C).
# Ejecutar desde la carpeta raíz del proyecto (rutas datos/ e imagenes/).
#
# El modelo de Baranyi adaptado a pH no se incluye: dentro de una logística con
# t0 libre se reduce algebraicamente a otra logística (comprobado en las seis
# curvas: RSS idéntico y correlación -1 entre t0 y h0).

library(dplyr)
library(readr)
library(tidyr)
library(ggplot2)
library(minpack.lm)

T_MAX <- 14   # zona de acidificación activa (h)

# ── Datos ─────────────────────────────────────────────────────────────────────
datos <- read_csv2("datos/curvas-pH-Danisco.csv",
                   locale = locale(encoding = "ISO-8859-1"),
                   show_col_types = FALSE) |>
  mutate(cepa = factor(cepa), temperatura = factor(temperatura)) |>
  filter(hora <= T_MAX)

# ── Modelos ───────────────────────────────────────────────────────────────────
gompertz  <- function(t, A, K, r, t0)     K + (A - K) * exp(-exp(r * (t - t0)))
logistica <- function(t, A, K, r, t0)     K + (A - K) / (1 + exp(r * (t - t0)))
richards  <- function(t, A, K, r, t0, nu) K + (A - K) * (1 + nu * exp(r * (t - t0)))^(-1 / nu)

# ── Ajuste de un grupo (cepa × temperatura) ──────────────────────────────────
ajustar_grupo <- function(df) {
  A_ini  <- max(df$pH)
  K_ini  <- min(df$pH)
  t0_ini <- df$hora[which.min(abs(df$pH - (A_ini + K_ini) / 2))]  # punto medio

  lim_inf <- c(A = 5.0, K = 3.5, r = 0.01, t0 = 0)
  lim_sup <- c(A = 7.5, K = 6.5, r = 8.0,  t0 = T_MAX)
  ini     <- list(A = A_ini, K = K_ini, r = 0.5, t0 = t0_ini)
  ajustar <- function(formula, extra_ini = list(), extra_inf = c(), extra_sup = c()) {
    tryCatch(
      nlsLM(formula, data = df,
            start = c(ini, extra_ini),
            lower = c(lim_inf, extra_inf), upper = c(lim_sup, extra_sup),
            control = nls.lm.control(maxiter = 1000)),
      error = function(e) NULL)
  }

  modelos <- list(
    Gompertz  = ajustar(pH ~ gompertz(hora, A, K, r, t0)),
    Logistica = ajustar(pH ~ logistica(hora, A, K, r, t0)),
    Richards  = ajustar(pH ~ richards(hora, A, K, r, t0, nu),
                        list(nu = 1), c(nu = 0.01), c(nu = 10))
  )

  t_seq <- seq(min(df$hora), max(df$hora), length.out = 1000)
  n     <- nrow(df)

  bind_rows(lapply(names(modelos), function(nm) {
    m <- modelos[[nm]]
    if (is.null(m)) return(tibble(modelo = nm))
    cf  <- coef(m)
    np  <- length(cf)
    rss <- sum(residuals(m)^2)
    s2  <- rss / (n - np)
    ll  <- -n / 2 * log(2 * pi * s2) - rss / (2 * s2)
    pH_hat <- predict(m, newdata = data.frame(hora = t_seq))
    tibble(
      modelo = nm,
      AIC    = -2 * ll + 2 * np,
      BIC    = -2 * ll + log(n) * np,
      R2     = 1 - rss / sum((df$pH - mean(df$pH))^2),
      A = cf["A"], K = cf["K"], r = cf["r"], t0 = cf["t0"],
      nu     = cf["nu"],                       # solo Richards
      Vmax   = max(-diff(pH_hat) / diff(t_seq))  # pH/h, derivada numérica
    )
  }))
}

resultados <- datos |>
  group_by(cepa, temperatura) |>
  reframe(ajustar_grupo(pick(everything()))) |>
  mutate(across(c(AIC, BIC), \(x) round(x, 2)),
         R2 = round(R2, 4),
         across(c(A, K, t0, nu), \(x) round(x, 3)),
         across(c(r, Vmax), \(x) round(x, 4)))

print(resultados, n = Inf, width = Inf)
write.csv2(resultados, "datos/comparacion_3modelos.csv", row.names = FALSE)

# Mejor modelo por AIC en cada curva
resultados |>
  group_by(cepa, temperatura) |>
  slice_min(AIC, n = 1) |>
  select(cepa, temperatura, mejor = modelo, AIC) |>
  print()

# ── Gráfico de AIC ────────────────────────────────────────────────────────────
resultados |>
  filter(!is.na(AIC)) |>
  mutate(modelo = factor(modelo, levels = c("Gompertz", "Logistica", "Richards"))) |>
  ggplot(aes(x = modelo, y = AIC, fill = modelo)) +
  geom_col(alpha = 0.85, width = 0.6) +
  geom_text(aes(label = round(AIC, 0)), vjust = -0.4, size = 3) +
  facet_grid(cepa ~ temperatura, labeller = label_both) +
  scale_fill_manual(values = c(Gompertz = "#2E75B6", Logistica = "#C00000",
                               Richards = "#70AD47")) +
  labs(title = "Comparación de modelos: AIC por cepa y temperatura",
       subtitle = paste("Datos limitados a t ≤", T_MAX, "h; AIC menor = mejor ajuste"),
       x = NULL, y = "AIC", fill = NULL) +
  theme_bw(base_size = 10) +
  theme(legend.position = "bottom",
        panel.grid.major.x = element_blank(),
        axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("imagenes/comparacion_modelos.png", width = 9, height = 6, dpi = 150)
