# ---------------------------------------------------------------------------
# Granulometría del grano de cuajada por tamizado en húmedo
# Libro «El queso como biorreactor», anexo «Tamizado en húmedo del grano de cuajada»
#
# Entrada: datos/tamizado/tamizado_2019.csv (separador ; y coma decimal)
#   fecha     fecha del ensayo (AAAA-MM-DD)
#   cuba      número de cuba (en blanco si no consta)
#   fijador   producto usado para endurecer el grano
#   luz_mm    luz de malla del tamiz (mm)
#   masa_g    masa de grano retenida en ese tamiz (g)
#
# Salida: datos/tamizado/resumen_tamizado.csv, un registro por ensayo, con los
#   diámetros por interpolación (d10_mm, d25_mm, d50_mm, d75_mm, d90_mm, span,
#   iqr_mm, iqr_rel) y por ajuste de
#   la distribución RRSB (dp_mm, n_rrsb, d10_rrsb, d50_rrsb, d90_rrsb, span_rrsb)
#
# Ejecutar con el directorio de trabajo en la carpeta del libro.
# ---------------------------------------------------------------------------

library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)
library(minpack.lm)   # ajuste no lineal robusto (nlsLM); install.packages("minpack.lm")

DIR <- "datos/tamizado"

# Parámetros ------------------------------------------------------------------
LUZ_PEQUENO <- 2     # se informa el % en masa de grano que pasa por esta luz (mm)
RRSB_INI    <- c(dp = 8, n = 2)   # valores iniciales del ajuste RRSB (d' en mm, n)
ENSAYO_EJEMPLO <- "2019-01-18 | 2 | etanol"   # ensayo del que se dibuja el histograma
CUBA_DESTACADA <- "5"   # cuba que se superpone a la mediana diaria en el seguimiento

# 1. Lectura ------------------------------------------------------------------
tam <- read_csv2(file.path(DIR, "tamizado_2019.csv"),
                 locale = locale(encoding = "ISO-8859-1"),
                 col_types = cols(fecha = col_date(), cuba = col_character(),
                                  fijador = col_character(),
                                  luz_mm = col_double(), masa_g = col_double())) |>
  mutate(ensayo = paste(fecha, coalesce(cuba, "s/c"), fijador, sep = " | "))

# 2. Curva granulométrica -------------------------------------------------------
# Para cada ensayo, ordenando los tamices de mayor a menor luz:
#   ret   % retenido en cada tamiz = 100 · masa / masa total
#   pasa  % acumulado que pasa por la luz de ese tamiz = 100 - (lo retenido en
#         ese tamiz y en todos los de luz mayor)
curva <- tam |>
  group_by(ensayo, fecha, cuba, fijador) |>
  arrange(desc(luz_mm), .by_group = TRUE) |>
  mutate(ret  = 100 * masa_g / sum(masa_g),
         pasa = 100 - cumsum(ret)) |>
  ungroup()

# 3. Diámetros característicos por interpolación ---------------------------------------------------------------------------
# d_x: luz por la que pasa el x % de la masa (d25 y d75 son los cuartiles;
# su diferencia es el recorrido intercuartílico, IQR), por interpolación lineal de
# «% que pasa» frente al logaritmo de la luz. Si x queda fuera de la serie de
# tamices, el resultado es NA (habría que ampliar la serie).
d_x <- function(luz, pasa, p) {
  k <- order(luz)
  10^approx(pasa[k], log10(luz[k]), xout = p, ties = max)$y
}

resumen <- curva |>
  group_by(ensayo, fecha, cuba, fijador) |>
  summarise(masa_g   = sum(masa_g),
            d10_mm   = d_x(luz_mm, pasa, 10),
            d25_mm   = d_x(luz_mm, pasa, 25),
            d50_mm   = d_x(luz_mm, pasa, 50),
            d75_mm   = d_x(luz_mm, pasa, 75),
            d90_mm   = d_x(luz_mm, pasa, 90),
            pct_menor_2mm = pasa[luz_mm == LUZ_PEQUENO],
            .groups = "drop") |>
  mutate(span    = (d90_mm - d10_mm) / d50_mm,   # dispersión con los extremos
         iqr_mm  = d75_mm - d25_mm,                # recorrido intercuartílico
         iqr_rel = iqr_mm / d50_mm)                # IQR relativo a la mediana

# 4. Ajuste de la distribución RRSB (Rosin-Rammler-Sperling-Bennett) ------------
# Q(x) = 1 - exp(-(x / d')^n), con Q en tanto por uno del % que pasa.
#   d'  (dp_mm)  luz por la que pasa el 63,2 % de la masa
#   n   (n_rrsb) exponente de uniformidad: cuanto mayor, más estrecha la distribución
# Se ajusta con los tamices en los que pasa algo y no todo (0 < Q < 1); hacen falta
# al menos dos puntos entre el 5 y el 95 %. Los diámetros d10, d50 y d90 se
# calculan con la curva ajustada, sin interpolar en clases muy anchas.
ajustar_rrsb <- function(luz, pasa) {
  d <- tibble(x = luz, Q = pasa / 100) |> filter(Q > 0, Q < 1)
  vacio <- tibble(dp_mm = NA_real_, n_rrsb = NA_real_, rmse_pct = NA_real_,
                  d10_rrsb = NA_real_, d50_rrsb = NA_real_, d90_rrsb = NA_real_)
  if (sum(d$Q >= 0.05 & d$Q <= 0.95) < 2) return(vacio)
  f <- try(nlsLM(Q ~ 1 - exp(-(x / dp)^n), data = d, start = as.list(RRSB_INI)),
           silent = TRUE)
  if (inherits(f, "try-error")) return(vacio)
  cf <- coef(f)
  x_q <- \(p) cf[["dp"]] * (-log(1 - p))^(1 / cf[["n"]])   # luz para una fracción p
  tibble(dp_mm = cf[["dp"]], n_rrsb = cf[["n"]],
         rmse_pct = 100 * sqrt(mean(resid(f)^2)),          # error medio, en puntos de %
         d10_rrsb = x_q(0.1), d50_rrsb = x_q(0.5), d90_rrsb = x_q(0.9))
}

rrsb <- curva |>
  group_by(ensayo) |>
  reframe(ajustar_rrsb(luz_mm, pasa)) |>
  mutate(span_rrsb = (d90_rrsb - d10_rrsb) / d50_rrsb)

resumen <- resumen |> left_join(rrsb, by = "ensayo")

write.csv2(resumen, file.path(DIR, "resumen_tamizado.csv"), row.names = FALSE,
           fileEncoding = "ISO-8859-1")
print(resumen, n = Inf, width = Inf)

# 5. Gráficos -----------------------------------------------------------------
# Curvas granulométricas: % que pasa frente a la luz (escala logarítmica)
ggplot(curva, aes(luz_mm, pasa, group = ensayo)) +
  geom_line(colour = "grey50") + geom_point(size = 1, colour = "grey30") +
  scale_x_log10() +
  labs(x = "Luz de malla (mm)", y = "% acumulado que pasa (en masa)") +
  theme_bw()

# Seguimiento diario: para cada día, mediana de los indicadores de sus muestras
# (punto) e intervalo entre el valor mínimo y el máximo (segmento). La línea
# discontinua sigue una misma cuba (CUBA_DESTACADA), para ver su variación con
# el mismo equipo. Con los resultados de todos los días se construyen los
# gráficos de control (situación de referencia, media y límites a ±3 desviaciones típicas).
larga <- resumen |>
  pivot_longer(c(d50_mm, span, iqr_rel, n_rrsb, pct_menor_2mm),
               names_to = "indicador", values_to = "valor")
diario <- larga |>
  group_by(fecha, indicador) |>
  summarise(mediana = median(valor), minimo = min(valor), maximo = max(valor),
            n_muestras = n(), .groups = "drop")
ggplot(diario, aes(fecha, mediana)) +
  geom_linerange(aes(ymin = minimo, ymax = maximo), colour = "grey55") +
  geom_line() + geom_point() +
  geom_line(data = filter(larga, cuba == CUBA_DESTACADA), aes(fecha, valor),
            colour = "firebrick", linetype = 2) +
  facet_wrap(~ indicador, scales = "free_y", ncol = 1) +
  labs(x = NULL, y = NULL,
       caption = paste("Discontinua: cuba", CUBA_DESTACADA)) +
  theme_bw()

# Histograma de un ensayo: densidad de masa por clase -----------------------------
# Las clases (de un tamiz al siguiente de luz mayor) tienen anchuras muy
# desiguales; para que la altura no dependa de la anchura, se divide el %
# retenido por la anchura de la clase en escala logarítmica (% por década).
# La curva es la densidad del ajuste RRSB en la misma escala.
ej <- curva |>
  filter(ensayo == ENSAYO_EJEMPLO) |>
  arrange(luz_mm) |>
  mutate(x_sup = lead(luz_mm),                                  # límite superior de la clase
         dens  = ret / (log10(x_sup) - log10(luz_mm))) |>
  filter(!is.na(x_sup))
par_ej <- resumen |> filter(ensayo == ENSAYO_EJEMPLO)
xs <- 10^seq(log10(min(ej$luz_mm)), log10(max(ej$x_sup)), length.out = 300)
curva_rrsb <- tibble(x = xs,
                     dens = 100 * log(10) * par_ej$n_rrsb * (xs / par_ej$dp_mm)^par_ej$n_rrsb *
                            exp(-(xs / par_ej$dp_mm)^par_ej$n_rrsb))
ggplot(ej) +
  geom_rect(aes(xmin = luz_mm, xmax = x_sup, ymin = 0, ymax = dens),
            fill = "grey80", colour = "grey40") +
  geom_line(aes(x, dens), data = curva_rrsb, colour = "firebrick") +
  scale_x_log10() +
  labs(x = "Luz de malla (mm, escala logarítmica)", y = "Densidad (% de la masa por década)",
       title = ENSAYO_EJEMPLO) +
  theme_bw()
