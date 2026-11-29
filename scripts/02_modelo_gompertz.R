library(ggplot2)

# ── Parámetros ────────────────────────────────────────────────────────────────
# Parámetros ajustados para que las curvas lleguen a K en tiempos equivalentes
# a los del script de logística (azul ~12h, roja ~19h), permitiendo comparación
# visual directa entre figuras. r distintos porque Vmax_gomp = r*(A-K)/e,
# escala diferente a la logística.

A <- 6.80
K <- 5.20

curvas <- list(
  list(label = "r alto", A = A, K = K, r = 0.50, t_i =  9, color = "#2E75B6"),
  list(label = "r bajo",  A = A, K = K, r = 0.30, t_i = 14, color = "#C00000")
)

# ── Funciones ─────────────────────────────────────────────────────────────────
gompertz     <- function(t, A, K, r, t_i) K + (A - K) * exp(-exp(r * (t - t_i)))
vmax_gomp    <- function(A, K, r)        r * (A - K) / exp(1)
ph_infl      <- function(A, K)           K + (A - K) / exp(1)   # inflexión al 63,2%

# ── Datos curvas ──────────────────────────────────────────────────────────────
t_seq <- seq(0, 20, by = 0.05)

df <- do.call(rbind, lapply(curvas, function(cv) {
  data.frame(
    hora  = t_seq,
    pH    = gompertz(t_seq, cv$A, cv$K, cv$r, cv$t_i),
    label = cv$label
  )
}))

# ── Puntos y tangentes en t_i ──────────────────────────────────────────────────
anot <- do.call(rbind, lapply(curvas, function(cv) {
  data.frame(
    label = cv$label, color = cv$color,
    t_i    = cv$t_i,
    ph_t_i = ph_infl(cv$A, cv$K),
    vmax  = vmax_gomp(cv$A, cv$K, cv$r)
  )
}))

tangente <- do.call(rbind, lapply(curvas, function(cv) {
  vm  <- vmax_gomp(cv$A, cv$K, cv$r)
  pht <- ph_infl(cv$A, cv$K)
  dt  <- 1.5
  data.frame(
    label = cv$label, color = cv$color,
    x    = cv$t_i - dt, xend = cv$t_i + dt,
    y    = pht + vm * dt, yend = pht - vm * dt
  )
}))

# ── Etiquetas ─────────────────────────────────────────────────────────────────
etiquetas <- do.call(rbind, lapply(curvas, function(cv) {
  vm  <- vmax_gomp(cv$A, cv$K, cv$r)
  pht <- ph_infl(cv$A, cv$K)
  data.frame(
    label     = cv$label,
    color     = cv$color,
    t_A       = 0.3,
    ph_A      = cv$A + 0.05,
    txt_A     = paste0("A = ", cv$A),
    t_K       = 19.2,
    ph_K      = cv$K - 0.07,
    txt_K     = paste0("K = ", cv$K),
    t_t_i      = ifelse(cv$label == "r alto",  7.0, 15.0),
    ph_t_i_lbl = 5.8,
    txt_t_i    = paste0("t_i = ", cv$t_i, " h"),
    t_vm      = ifelse(cv$label == "r alto",  3.0,  12.2),
    ph_vm     = ifelse(cv$label == "r alto",  6.2,  6.2),
    txt_vm    = paste0("Vmax = ", round(vm, 3), " pH/h"),
    t_r       = ifelse(cv$label == "r alto",  1,  10.0),
    ph_r      = gompertz(0, cv$A, cv$K, cv$r, cv$t_i) - 0.22,
    txt_r     = paste0(cv$label, "  r = ", cv$r, " h\u207b\u00b9")
  )
}))

# ── Línea de inflexión al 63,2% ───────────────────────────────────────────────
ph_632 <- ph_infl(A, K)

# ── Gráfico ───────────────────────────────────────────────────────────────────
p <- ggplot() +
  # Asíntotas A y K
  geom_hline(yintercept = A,    linetype = "dotted", color = "gray50", linewidth = 0.5) +
  geom_hline(yintercept = K,    linetype = "dotted", color = "gray50", linewidth = 0.5) +
  # Línea de inflexión al 50%
  geom_hline(yintercept = ph_632, linetype = "dotted", color = "gray70", linewidth = 0.4) +
  annotate("text", x = 19.8, y = ph_632 + 0.05,
           label = "63,2%", hjust = 1, size = 2.8, color = "gray50") +
  # Curvas
  geom_line(data = df,
            aes(x = hora, y = pH, color = label),
            linewidth = 1.1) +
  # Tangentes en t_i
  geom_segment(data = tangente,
               aes(x = x, xend = xend, y = y, yend = yend, color = label),
               linetype = "dashed", linewidth = 0.6) +
  # Puntos de inflexión
  geom_point(data = anot,
             aes(x = t_i, y = ph_t_i, color = label),
             size = 3, shape = 21, fill = "white", stroke = 1.5) +
  # Segmentos verticales desde K hasta t_i
  geom_segment(data = anot,
               aes(x = t_i, xend = t_i, y = K - 0.04, yend = ph_t_i, color = label),
               linetype = "dotted", linewidth = 0.5) +
  # Etiquetas A y K (una sola vez)
  geom_text(data = etiquetas[etiquetas$label == "r alto", ],
            aes(x = t_A, y = ph_A, label = txt_A),
            hjust = 0, size = 3.2, color = "gray40") +
  geom_text(data = etiquetas[etiquetas$label == "r alto", ],
            aes(x = t_K, y = ph_K, label = txt_K),
            hjust = 1, size = 3.2, color = "gray40") +
  # Etiquetas t_i
  geom_text(data = etiquetas,
            aes(x = t_t_i, y = ph_t_i_lbl, label = txt_t_i, color = label),
            hjust = 0, size = 3.0) +
  # Etiquetas Vmax
  geom_text(data = etiquetas,
            aes(x = t_vm, y = ph_vm, label = txt_vm, color = label),
            hjust = 0, size = 3.0) +
  # Etiquetas r / nombre
  geom_text(data = etiquetas,
            aes(x = t_r, y = ph_r, label = txt_r, color = label),
            hjust = 0, size = 3.0) +
  scale_color_manual(values = setNames(
    sapply(curvas, `[[`, "color"),
    sapply(curvas, `[[`, "label")
  )) +
  scale_x_continuous(breaks = seq(0, 20, by = 2), limits = c(0, 20)) +
  scale_y_continuous(breaks = seq(5.0, 7.0, by = 0.2), limits = c(5.0, 7.0)) +
  labs(
    title    = "Curva de acidificación — modelo de Gompertz",
    subtitle = expression(pH(t) == K + (A - K) %.% exp(-exp(r %.% (t - t[i])))),
    x        = "Tiempo (horas)",
    y        = "pH",
    color    = NULL
  ) +
  theme_bw(base_size = 11) +
  theme(
    legend.position  = "none",
    plot.subtitle    = element_text(color = "gray40", size = 9),
    panel.grid.minor = element_blank()
  )
print(p)
