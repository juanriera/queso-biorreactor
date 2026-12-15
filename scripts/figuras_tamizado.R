# Figuras del apéndice B (tamizado en húmedo del grano de cuajada).
# Genera en imagenes/893/: curvas_granulometricas.png, evolucion_indicadores.png,
# ajuste_rrsb.png e histograma_dia.png, a partir de datos/tamizado/tamizado_2019.csv
# y datos/tamizado/resumen_tamizado.csv (este último lo produce scripts/analisis_tamizado.R).
# Ejecutar desde la carpeta raíz del proyecto: Rscript scripts/figuras_tamizado.R
# Paquetes: dplyr, tidyr, readr, ggplot2, patchwork.

options(OutDec = ",")
suppressMessages({library(dplyr); library(tidyr); library(readr); library(ggplot2)})
B <- "."  # ejecutar desde la carpeta raíz del proyecto
OUT <- file.path(B, "imagenes/893")
loc <- locale(encoding = "ISO-8859-1", decimal_mark = ",")
tam <- read_csv2(file.path(B, "datos/tamizado/tamizado_2019.csv"), locale = loc, show_col_types = FALSE,
                 col_types = cols(cuba = col_character())) |>
  mutate(ensayo = paste(fecha, coalesce(cuba, "s/c"), fijador))
curva <- tam |> group_by(ensayo, fecha, cuba) |> arrange(desc(luz_mm), .by_group = TRUE) |>
  mutate(ret = 100 * masa_g / sum(masa_g), pasa = 100 - cumsum(ret)) |> ungroup() |>
  mutate(mes = ifelse(format(fecha, "%m") == "01", "Enero", "Febrero"))
p1 <- ggplot(curva, aes(luz_mm, pasa, group = ensayo, colour = mes)) +
  geom_line(alpha = 0.7) + geom_point(size = 1) +
  scale_x_log10(breaks = c(0.1, 0.5, 2, 3.55, 5, 7.1, 10, 20), labels = c("0,1","0,5","2","3,55","5","7,1","10","20")) +
  scale_colour_manual(values = c(Enero = "#2C6FB0", Febrero = "#C0392B")) +
  labs(x = "Luz de malla (mm, escala logarítmica)", y = "% acumulado que pasa (en masa)", colour = NULL) +
  theme_bw(base_size = 11) + theme(legend.position = "bottom")
ggsave(file.path(OUT, "curvas_granulometricas.png"), p1, width = 7, height = 4.6, dpi = 200)
res <- read_csv2(file.path(B, "datos/tamizado/resumen_tamizado.csv"), locale = loc, show_col_types = FALSE,
                 col_types = cols(cuba = col_character()))
et <- c(d50_mm = "d50 de las muestras (mm)", span = "Span de las muestras (interpolación)", iqr_rel = "IQR relativo de las muestras (IQR/d50)", n_rrsb = "Exponente de uniformidad n de las muestras (RRSB)", pct_menor_2mm = "Grano < 2 mm en las muestras (% en masa)")
larga <- res |> pivot_longer(names(et), names_to = "ind", values_to = "valor") |>
  mutate(ind = factor(ind, names(et), et))
dia <- larga |> group_by(fecha, ind) |>
  summarise(mediana = median(valor), mn = min(valor), mx = max(valor), .groups = "drop")
c5 <- larga |> filter(cuba == "5")
p2 <- ggplot(dia, aes(fecha, mediana)) +
  geom_linerange(aes(ymin = mn, ymax = mx), colour = "grey60", linewidth = 0.8) +
  geom_line(aes(linetype = "Mediana del día", colour = "Mediana del día"), linewidth = 0.5) +
  geom_point(aes(colour = "Mediana del día", shape = "Mediana del día"), size = 2) +
  geom_line(data = c5, aes(fecha, valor, linetype = "Cuba 5", colour = "Cuba 5"), linewidth = 0.6) +
  geom_point(data = c5, aes(fecha, valor, colour = "Cuba 5", shape = "Cuba 5"), size = 1.8) +
  scale_shape_manual(values = c("Mediana del día" = 16, "Cuba 5" = 17), name = NULL) +
  scale_colour_manual(values = c("Mediana del día" = "#2C6FB0", "Cuba 5" = "#C0392B"), name = NULL) +
  scale_linetype_manual(values = c("Mediana del día" = "solid", "Cuba 5" = "dashed"), name = NULL) +
  facet_wrap(~ ind, scales = "free_y", ncol = 1) +
  scale_x_date(date_labels = "%d/%m", date_breaks = "1 week") +
  labs(x = "Fecha del ensayo (2019)", y = NULL) +
  theme_bw(base_size = 11) + theme(legend.position = "bottom")
ggsave(file.path(OUT, "evolucion_indicadores.png"), p2, width = 7, height = 9.5, dpi = 200)

# Ejemplo de ajuste RRSB: dos muestras con uniformidad alta y baja
ej <- res |> filter((fecha == as.Date("2019-01-30") & cuba == "5") | (fecha == as.Date("2019-02-08") & cuba == "4")) |>
  mutate(etq = sprintf("%s, cuba %s: n = %s", format(fecha, "%d/%m"), cuba, format(round(n_rrsb, 2), decimal.mark = ",")))
pts <- curva |> inner_join(ej |> select(fecha, cuba, etq), by = c("fecha", "cuba")) |> filter(luz_mm < 20)
xs <- exp(seq(log(0.1), log(20), length.out = 200))
lin <- ej |> rowwise() |> reframe(etq, x = xs, Q = 100 * (1 - exp(-(xs / dp_mm)^n_rrsb)))
p3 <- ggplot() +
  geom_line(data = lin, aes(x, Q, colour = etq)) +
  geom_point(data = pts, aes(luz_mm, pasa, colour = etq), size = 2.5) +
  scale_x_log10(breaks = c(0.1, 0.5, 2, 3.55, 5, 7.1, 10, 20), labels = c("0,1","0,5","2","3,55","5","7,1","10","20")) +
  scale_colour_manual(values = c("#2C6FB0", "#C0392B")) +
  labs(x = "Luz de malla (mm, escala logarítmica)", y = "% acumulado que pasa (en masa)", colour = NULL) +
  theme_bw(base_size = 11) + theme(legend.position = "bottom")
ggsave(file.path(OUT, "ajuste_rrsb.png"), p3, width = 7, height = 4.4, dpi = 200)

# Histograma de un día: barras de igual anchura frente a densidad con anchuras reales
library(patchwork)
e1 <- curva |> filter(fecha == as.Date("2019-01-18"), cuba == "2") |> arrange(luz_mm) |>
  mutate(x_sup = lead(luz_mm), dens = ret / (log10(x_sup) - log10(luz_mm))) |> filter(!is.na(x_sup))
fm <- function(v) sub("\\.", ",", as.character(v))
e1$clase <- factor(paste0(fm(e1$luz_mm), "–", fm(e1$x_sup)), levels = paste0(fm(e1$luz_mm), "–", fm(e1$x_sup)))
pr <- res |> filter(fecha == as.Date("2019-01-18"), cuba == "2")
xs <- 10^seq(log10(0.1), log10(20), length.out = 300)
cr <- tibble(x = xs, d = 100 * log(10) * pr$n_rrsb * (xs / pr$dp_mm)^pr$n_rrsb * exp(-(xs / pr$dp_mm)^pr$n_rrsb))
pa <- ggplot(e1, aes(clase, ret)) + geom_col(fill = "grey75", colour = "grey35", width = 0.9) +
  labs(x = "Clase (mm)", y = "% retenido (en masa)", title = "(a) Barras de igual anchura") +
  theme_bw(base_size = 10) + theme(plot.title = element_text(size = 10))
pb <- ggplot(e1) + geom_rect(aes(xmin = luz_mm, xmax = x_sup, ymin = 0, ymax = dens), fill = "grey75", colour = "grey35") +
  geom_line(aes(x, d), data = cr, colour = "#C0392B", linewidth = 0.8) +
  scale_x_log10(breaks = c(0.1, 0.5, 2, 3.55, 5, 7.1, 10, 20), labels = c("0,1","0,5","2","3,55","5","7,1","10","20")) +
  labs(x = "Luz de malla (mm, escala logarítmica)", y = "Densidad (% por década)", title = "(b) Densidad con la anchura real de cada clase") +
  theme_bw(base_size = 10) + theme(plot.title = element_text(size = 10))
ggsave(file.path(OUT, "histograma_dia.png"), pa / pb, width = 7, height = 6.5, dpi = 200)
print(e1 |> select(luz_mm, x_sup, ret, dens))
