library(tidyverse)
library(patchwork)

# ── Datos ─────────────────────────────────────────────────────────────────────
datos <- read_csv2(
  "datos/curvas-pH-Danisco.csv",
  locale = locale(encoding = "ISO-8859-1"),
  show_col_types = FALSE
) |>
  mutate(temperatura = factor(temperatura))   # MA: 25, 32, 37; TA050: 32, 37, 40

datos_MA    <- datos |> filter(cepa == "MA")
datos_TA050 <- datos |> filter(cepa == "TA050")

# ── Paleta de colores y escales compartidos ───────────────────────────────────
colores_temp <- c("25" = "#E63946", "32" = "#457B9D", "37" = "#2D6A4F", "40" = "#9B5DE5")
etiq_temp    <- c("25" = "25 °C", "32" = "32 °C", "37" = "37 °C", "40" = "40 °C")

escala_color <- scale_color_manual(values = colores_temp, labels = etiq_temp)
escala_x     <- scale_x_continuous(breaks = seq(0, 24, by = 2))
escala_y     <- scale_y_continuous(breaks = seq(4.0, 7.0, by = 0.2),
                                   limits = c(4.0, 7.0))

# ── Gráfico MA ────────────────────────────────────────────────────────────────
p_MA <- ggplot(datos_MA, aes(x = hora, y = pH, color = temperatura)) +
  geom_line(linewidth = 1) +
  escala_color +
  escala_x +
  escala_y +
  labs(
    title  = "Cepa MA (Danisco/IFF)",
    x      = "Tiempo (horas)",
    y      = "pH",
    color  = "Temperatura"
  ) +
  theme_bw(base_size = 10) +
  theme(legend.position = "right",
        panel.grid.minor = element_blank())

# ── Gráfico TA050 ─────────────────────────────────────────────────────────────
p_TA <- ggplot(datos_TA050, aes(x = hora, y = pH, color = temperatura)) +
  geom_line(linewidth = 1) +
  escala_color +
  escala_x +
  escala_y +
  labs(
    title  = "Cepa TA050 (Danisco/IFF)",
    x      = "Tiempo (horas)",
    y      = "pH",
    color  = "Temperatura"
  ) +
  theme_bw(base_size = 10) +
  theme(legend.position = "right",
        panel.grid.minor = element_blank())

# ── Combinar y exportar ───────────────────────────────────────────────────────
p_MA + p_TA

ggsave("imagenes/04-danisco-curvas-raw.png",
       width = 12, height = 5, dpi = 150)
