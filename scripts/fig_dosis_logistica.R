# Efecto de la dosis de siembra sobre la curva de acidificación (modelo logístico)
#
# Fuente del modelo conceptual: Mietton et al. 1994, cap. IV-3, pp. 71-73,
# fig. 49-52 (figs. 49 y 50 tomadas de de Roissart, 1982).
# Con siembras habituales en quesería (5e6-5e7 cel/ml) la curva es de
# dominante exponencial: duplicar la dosis adelanta la curva un tiempo de
# generación (tg) sin cambiar la pendiente.
# tg de fermentos mesófilos en fase exponencial, según la misma fuente:
# ~1 h a 32-35 °C, ~2 h a 25-28 °C, ~4 h a 20-23 °C.
# Aquí: tg = 1 h (32-35 °C). A, K y r son los de 01_modelo_logistico.R (r alto).

library(dplyr)
library(tidyr)
library(ggplot2)

A  <- 6.80
K  <- 5.20
r  <- 0.75
tg <- 1      # h
ti_ref <- 6  # h, dosis X

logistica <- function(t, A, K, r, t_i) K + (A - K) / (1 + exp(r * (t - t_i)))
vmax  <- r * (A - K) / 4
ph_ti <- K + (A - K) / 2

dosis <- tibble(
  dosis = factor(c("X/2", "X", "2X"), levels = c("X/2", "X", "2X")),
  t_i   = ti_ref + c(tg, 0, -tg)
)

curvas <- dosis |>
  crossing(hora = seq(0, 14, by = 0.05)) |>
  mutate(pH = logistica(hora, A, K, r, t_i))

# Desplazamiento horizontal medido a pH 5,6 (igual a cualquier pH: curvas paralelas)
ph_flecha <- 5.6
flechas <- dosis |>
  mutate(t = t_i + log((A - K) / (ph_flecha - K) - 1) / r) |>
  arrange(t) |>
  mutate(t_sig = lead(t)) |>
  filter(!is.na(t_sig))

colores <- c("X/2" = "#C00000", "X" = "grey30", "2X" = "#2E75B6")

p <- ggplot(curvas, aes(hora, pH, colour = dosis)) +
  geom_hline(yintercept = c(A, K), linetype = "dotted", colour = "grey60") +
  geom_line(linewidth = 0.9) +
  geom_point(data = dosis, aes(t_i, ph_ti, colour = dosis),
             size = 2.2, inherit.aes = FALSE) +
  geom_segment(data = flechas, aes(x = t, xend = t_sig, y = ph_flecha, yend = ph_flecha),
               arrow = arrow(ends = "both", length = unit(1.8, "mm")),
               colour = "grey20", inherit.aes = FALSE) +
  geom_text(data = flechas, aes(x = (t + t_sig) / 2, y = ph_flecha + 0.06, label = "tg"),
            size = 3.3, colour = "grey20", inherit.aes = FALSE) +
  annotate("text", x = 11.3, y = 5.95,
           label = paste0("Misma Vmax en las tres curvas: ",
                          format(round(vmax, 2), nsmall = 2, decimal.mark = ","), " pH/h"),
           size = 3.3, colour = "grey30") +
  scale_colour_manual(values = colores, name = "Dosis") +
  scale_x_continuous(breaks = seq(0, 14, 2)) +
  labs(x = "Tiempo (h)", y = "pH") +
  theme_bw() +
  theme(legend.position = c(0.88, 0.80))

ggsave("imagenes/007/10-dosis-logistica.png", p, width = 7, height = 4.5, dpi = 300)
