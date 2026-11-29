library(ggplot2)

# ── Propósito ─────────────────────────────────────────────────────────────────
# Modelo de Baranyi adaptado a descenso de pH. Versión 4.
# Las curvas arrancan en t=0 (inoculación, pH≈A) y llegan a K en t_K.
# La dosis modifica la fase de latencia (lag): mayor dosis → menor lag.
# r y Vmax son comunes a las tres curvas (hipótesis: constantes con la dosis).
#
# Nomenclatura:
#   t = 0  — origen del eje X, momento de inoculación, pH ≈ A
#   t_i    — tiempo en el punto de inflexión (pH al 50%, velocidad = Vmax)
#   t_K    — tiempo en que pH alcanza K (fin de la acidificación)
#
# Parámetros de entrada:
#   A, K   — asíntotas (pH inoculación y pH final)
#   t_K    — tiempo desde inoculación hasta llegar a K (horas)
#   eps    — umbral: pH(0) = A - eps  y  pH(t_K) = K + eps
#   lags   — fases de latencia por curva (horas) — único parámetro que varía
#
# Parámetros calculados (no de entrada):
#   r   = 2/t_K * log((A-K-eps)/eps)  — común a todas las curvas
#   t_i = t_K / 2                     — por simetría de la logística, sin lag

# ── Parámetros de entrada ─────────────────────────────────────────────────────
A   <- 6.80    # pH en la inoculación (t=0, origen del eje X)
K   <- 5.20    # pH final (asíntota inferior)
t_K <- 10.0    # tiempo desde inoculación hasta llegar a K (horas)
eps <- 0.02    # umbral: pH(0) = A - eps  y  pH(t_K) = K + eps

# Fases de latencia por curva (horas) — único parámetro que varía con la dosis
# r y Vmax son comunes (hipótesis: constantes con la dosis)
lags <- c("Dosis X/2" = 3.0,
          "Dosis X"   = 1.0,
          "Dosis 2X"  = 0.0)

# ── Cálculo analítico de r y t_i ─────────────────────────────────────────────
# Por simetría de la logística (sin lag): t_i = t_K / 2
# Condición pH(0) = A - eps con t_i = t_K/2:
#   → r = 2/t_K * log((A-K-eps) / eps)
# Al cambiar t_K: r y Vmax se recalculan; el origen pH(0) ≈ A se mantiene.
t_i <- t_K / 2
r   <- 2 / t_K * log((A - K - eps) / eps)

# ── Curvas: etiqueta, color, lag y h0 ────────────────────────────────────────
colores <- c("Dosis X/2" = "#70AD47",
             "Dosis X"   = "#2E75B6",
             "Dosis 2X"  = "#C00000")

curvas <- lapply(names(lags), function(nm) {
  list(label = nm,
       lag   = lags[nm],
       color = colores[nm],
       h0    = lags[nm] * r,
       t_i   = t_i)
})

# ── Funciones ─────────────────────────────────────────────────────────────────
F_bar <- function(t, r, h0) {
  # Forma estándar de Baranyi y Roberts (1994):
  # F(t) = t + (1/r) * ln(exp(-r t) + exp(-h0) - exp(-r t - h0))
  # F(0) = 0; F(t) -> t - h0/r para t grande; con h0 = 0, F(t) = t
  t + log(exp(-r * t) + exp(-h0) - exp(-r * t - h0)) / r
}

pH_baranyi <- function(t, A, K, r, t_i, h0) {
  ft <- sapply(t, function(ti) F_bar(ti, r, h0))
  K + (A - K) / (1 + exp(r * (ft - t_i)))
}

vmax_log <- function(A, K, r) r * (A - K) / 4
ph_infl  <- function(A, K) K + (A - K) / 2

# ── Datos curvas ──────────────────────────────────────────────────────────────
t_seq <- seq(0, t_K + 3, by = 0.05)

df <- do.call(rbind, lapply(curvas, function(cv) {
  ph <- pH_baranyi(t_seq, A, K, r, cv$t_i, cv$h0)
  data.frame(hora = t_seq, pH = ph, label = cv$label)
}))
df$label <- factor(df$label, levels = sapply(curvas, `[[`, "label"))

# ── Puntos de inflexión ───────────────────────────────────────────────────────
phi <- ph_infl(A, K)
vm  <- vmax_log(A, K, r)

anot <- do.call(rbind, lapply(curvas, function(cv) {
  t_seq_fine <- seq(0, t_K + 3, by = 0.01)
  ph_vals    <- pH_baranyi(t_seq_fine, A, K, r, cv$t_i, cv$h0)
  idx        <- which.min(abs(ph_vals - phi))
  data.frame(label = cv$label, color = cv$color,
             t_infl = t_seq_fine[idx], ph_i = phi)
}))

# ── Tangentes ─────────────────────────────────────────────────────────────────
tangente <- do.call(rbind, lapply(1:nrow(anot), function(i) {
  dt <- 1.0
  data.frame(label = curvas[[i]]$label, color = curvas[[i]]$color,
             x = anot$t_infl[i] - dt, xend = anot$t_infl[i] + dt,
             y = phi + vm * dt, yend = phi - vm * dt)
}))

# ── Etiquetas ─────────────────────────────────────────────────────────────────
etiquetas <- do.call(rbind, lapply(curvas, function(cv) {
  data.frame(
    label   = cv$label,
    color   = cv$color,
    t_lbl   = 0.3,
    ph_lbl  = ifelse(cv$lag == max(lags), 6.15,
              ifelse(cv$lag == min(lags), 6.05, 5.95)),
    txt_lbl = paste0(cv$label, "  (\u03bb = ", cv$lag, " h)")
  )
}))

vm_label <- paste0("Vmax = ", round(vm, 3), " pH/h\n(idéntica en las tres curvas)")

# ── Gráfico ───────────────────────────────────────────────────────────────────
p <- ggplot() +
  geom_hline(yintercept = K,   linetype = "dotted", color = "gray50", linewidth = 0.5) +
  geom_hline(yintercept = phi, linetype = "dotted", color = "gray70", linewidth = 0.4) +
  annotate("text", x = t_K + 2.8, y = phi + 0.05, label = "50%",
           hjust = 1, size = 2.6, color = "gray55") +
  annotate("text", x = t_K + 2.8, y = K - 0.07, label = paste0("K = ", K),
           hjust = 1, size = 3.2, color = "gray40") +
  geom_line(data = df,
            aes(x = hora, y = pH, color = label),
            linewidth = 1.1) +
  geom_segment(data = tangente,
               aes(x = x, xend = xend, y = y, yend = yend, color = label),
               linetype = "dashed", linewidth = 0.6) +
  geom_point(data = anot,
             aes(x = t_infl, y = ph_i, color = label),
             size = 3, shape = 21, fill = "white", stroke = 1.5) +
  geom_segment(data = anot,
               aes(x = t_infl, xend = t_infl, y = K - 0.04, yend = ph_i, color = label),
               linetype = "dotted", linewidth = 0.5) +
  geom_text(data = etiquetas,
            aes(x = t_lbl, y = ph_lbl, label = txt_lbl, color = label),
            hjust = 0, size = 3.0) +
  annotate("text", x = 0.3, y = K + 0.35,
           label = vm_label,
           hjust = 0, size = 2.8, color = "gray30", lineheight = 0.9) +
  scale_color_manual(values = setNames(
    sapply(curvas, `[[`, "color"),
    sapply(curvas, `[[`, "label")
  )) +
  scale_x_continuous(breaks = seq(0, t_K + 3, by = 2),
                     limits = c(0, t_K + 3)) +
  scale_y_continuous(breaks = seq(5.0, 7.0, by = 0.2), limits = c(5.0, 7.0)) +
  labs(
    title    = "Modelo de Baranyi \u2014 efecto de la dosis de fermento",
    subtitle = "Mismo origen (t=0, inoculaci\u00f3n), misma Vmax. La dosis modifica \u03bb (fase de latencia).",
    x        = "Tiempo desde la inoculaci\u00f3n (horas)",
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
