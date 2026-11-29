library(ggplot2)

# ── Parámetros base ───────────────────────────────────────────────────────────
# Mismos A, K, r, t_i para las tres curvas — solo varía nu.
# nu = 0.5 → inflexión al 55,6% (K+(A-K)*(1+0.5)^(-1/0.5))
# nu = 1.0 → inflexión al 50%   (logística exacta)
# nu = 1.5 → inflexión al 45,7% (arranque rápido, cola larga)

A  <- 6.80
K  <- 5.20
r  <- 0.45
t_i <- 10

curvas <- list(
  list(nu = 0.5, label = "nu = 0,5",  color = "#C00000"),
  list(nu = 1.0, label = "nu = 1,0",  color = "#2E75B6"),
  list(nu = 1.5, label = "nu = 1,5",  color = "#70AD47")
)

# ── Funciones ─────────────────────────────────────────────────────────────────
richards <- function(t, A, K, r, t_i, nu) {
  K + (A - K) * (1 + nu * exp(r * (t - t_i)))^(-1/nu)
}

ph_infl_rich <- function(A, K, nu) {
  # Fórmula correcta: pH en t=t_i, derivada de f''=0
  # Verificada analítica y numéricamente: t_inflexión = t_i para cualquier nu
  K + (A - K) * (1 + nu)^(-1/nu)
}

frac_infl <- function(A, K, nu) {
  (A - ph_infl_rich(A, K, nu)) / (A - K)
}

# Vmax Richards: |f'(t_i)|
vmax_rich <- function(A, K, r, nu) {
  r * (A - K) * (1 + nu)^(-1/nu - 1)
}

# ── Datos curvas ──────────────────────────────────────────────────────────────
t_seq <- seq(0, 20, by = 0.05)

df <- do.call(rbind, lapply(curvas, function(cv) {
  data.frame(
    hora  = t_seq,
    pH    = richards(t_seq, A, K, r, t_i, cv$nu),
    label = cv$label,
    color = cv$color
  )
}))
df$label <- factor(df$label, levels = sapply(curvas, `[[`, "label"))

# ── Puntos de inflexión ───────────────────────────────────────────────────────
anot <- do.call(rbind, lapply(curvas, function(cv) {
  phi  <- ph_infl_rich(A, K, cv$nu)
  frac <- round(frac_infl(A, K, cv$nu) * 100, 1)
  # tiempo en el punto de inflexión: resolver numéricamente
  f   <- function(t) richards(t, A, K, r, t_i, cv$nu) - phi
  t_i <- tryCatch(uniroot(f, c(0, 20))$root, error = function(e) NA)
  data.frame(
    label = cv$label, color = cv$color,
    t_i = t_i, ph_i = phi, frac = frac,
    nu = cv$nu
  )
}))

# ── Tangentes en el punto de inflexión ───────────────────────────────────────
tangente <- do.call(rbind, lapply(curvas, function(cv) {
  phi <- ph_infl_rich(A, K, cv$nu)
  vm  <- vmax_rich(A, K, r, cv$nu)
  f   <- function(t) richards(t, A, K, r, t_i, cv$nu) - phi
  t_i <- tryCatch(uniroot(f, c(0, 20))$root, error = function(e) NA)
  dt  <- 1.2
  data.frame(
    label = cv$label, color = cv$color,
    x = t_i - dt, xend = t_i + dt,
    y = phi + vm * dt, yend = phi - vm * dt
  )
}))

# ── Líneas de referencia ──────────────────────────────────────────────────────
ph_50  <- K + (A - K) / 2
ph_368 <- A - (A - K) / exp(1)   # 36,8% — referencia Gompertz espejado
ph_632 <- K + (A - K) / exp(1)   # 63,2% — referencia Gompertz estándar

# ── Etiquetas ─────────────────────────────────────────────────────────────────
# PENDIENTE: ajustar posiciones tras ver el gráfico
etiquetas <- do.call(rbind, lapply(curvas, function(cv) {
  phi  <- ph_infl_rich(A, K, cv$nu)
  frac <- round(frac_infl(A, K, cv$nu) * 100, 1)
  data.frame(
    label    = cv$label,
    color    = cv$color,
    t_lbl    = ifelse(cv$nu == 0.5,  0.3,
               ifelse(cv$nu == 1.0,  0.3, 0.3)),
    ph_lbl   = ifelse(cv$nu == 0.5,  richards(0, A, K, r, t_i, cv$nu) - 0.08,
               ifelse(cv$nu == 1.0,  richards(0, A, K, r, t_i, cv$nu) - 0.20,
                                     richards(0, A, K, r, t_i, cv$nu) - 0.32)),
    txt_lbl  = paste0(cv$label, "  (", frac, "%)")
  )
}))

# ── Gráfico ───────────────────────────────────────────────────────────────────
p <- ggplot() +
  # Asíntotas
  geom_hline(yintercept = A, linetype = "dotted", color = "gray50", linewidth = 0.5) +
  geom_hline(yintercept = K, linetype = "dotted", color = "gray50", linewidth = 0.5) +
  # Referencias de inflexión
  geom_hline(yintercept = ph_632, linetype = "dotted", color = "gray75", linewidth = 0.35) +
  geom_hline(yintercept = ph_50,  linetype = "dotted", color = "gray75", linewidth = 0.35) +
  geom_hline(yintercept = ph_368, linetype = "dotted", color = "gray75", linewidth = 0.35) +
  annotate("text", x = 19.8, y = ph_632 + 0.05, label = "63,2%",
           hjust = 1, size = 2.6, color = "gray55") +
  annotate("text", x = 19.8, y = ph_50  + 0.05, label = "50%",
           hjust = 1, size = 2.6, color = "gray55") +
  annotate("text", x = 19.8, y = ph_368 + 0.05, label = "36,8%",
           hjust = 1, size = 2.6, color = "gray55") +
  # Curvas
  geom_line(data = df,
            aes(x = hora, y = pH, color = label),
            linewidth = 1.1) +
  # Tangentes
  geom_segment(data = tangente,
               aes(x = x, xend = xend, y = y, yend = yend, color = label),
               linetype = "dashed", linewidth = 0.6) +
  # Puntos de inflexión
  geom_point(data = anot,
             aes(x = t_i, y = ph_i, color = label),
             size = 3, shape = 21, fill = "white", stroke = 1.5) +
  # Etiquetas A y K
  annotate("text", x = 0.3, y = A + 0.05, label = paste0("A = ", A),
           hjust = 0, size = 3.2, color = "gray40") +
  annotate("text", x = 19.2, y = K - 0.07, label = paste0("K = ", K),
           hjust = 1, size = 3.2, color = "gray40") +
  # Etiquetas de curva con % de inflexión
  geom_text(data = etiquetas,
            aes(x = t_lbl, y = ph_lbl, label = txt_lbl, color = label),
            hjust = 0, size = 3.0) +
  scale_color_manual(values = setNames(
    sapply(curvas, `[[`, "color"),
    sapply(curvas, `[[`, "label")
  )) +
  scale_x_continuous(breaks = seq(0, 20, by = 2), limits = c(0, 20)) +
  scale_y_continuous(breaks = seq(5.0, 7.0, by = 0.2), limits = c(5.0, 7.0)) +
  labs(
    title    = "Modelo de Richards — efecto del parámetro nu",
    subtitle = expression(pH(t) == K + (A - K) %.% (1 + nu %.% exp(r %.% (t - t[i])))^{-1/nu}),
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
