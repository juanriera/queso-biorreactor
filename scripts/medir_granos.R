# ---------------------------------------------------------------------------
# Análisis de imagen de grano de cuajada: medida y resumen por lote
# Libro «El queso como biorreactor», anexo «Análisis de imagen del grano de cuajada»
#
# Entrada (carpeta datos/granos/):
#   imagenes/granos/AAAAMMDD_cuba_momento_punto_rep.jpg
#   cubas.csv  (cuba; arista_nominal_mm)
#       arista_nominal_mm = separación entre cuchillas, en cubas de corte de una
#       pasada. En cubas de corte continuo (cuchillas rotativas) dejar en blanco:
#       la referencia de fragmento se toma entonces de la propia muestra.
# Lote = fecha + cuba. El resumen se hace por lote y momento de muestreo.
#
# Salida (carpeta datos/granos/):
#   granos_medidos.csv        un registro por objeto
#   resumen_submuestras.csv   un registro por imagen
#   resumen_lotes.csv         media y DE entre submuestras de cada lote
#   imagenes/control/         contornos para revisión visual
#
# Ejecutar con el directorio de trabajo en la carpeta del libro.
# Las imágenes de datos/granos/imagenes/granos son simuladas.
#
# Estructura del script:
#   Parámetros   valores que el usuario puede cambiar (todos al principio)
#   1. Calibración: paso de píxeles a milímetros con las tarjetas de escala
#   2. Segmentación y medida de cada objeto de cada imagen
#   3. Clasificación de los objetos (fragmento, pequeño, irregular)
#   4. Comprobaciones: escala entre tarjetas y objetos descartados en el borde
#   5. Indicadores por imagen (submuestra)
#   6. Indicadores por lote: media y desviación típica entre submuestras
#   7-8. Gráficos
#
# Para probar el efecto de un parámetro: cambiar su valor, ejecutar el script
# completo y comparar los CSV de salida y las imágenes de control con los de
# la ejecución anterior (guardar antes una copia de los resultados).
# ---------------------------------------------------------------------------

DIR <- "datos/granos"   # carpeta de entrada y salida, relativa a la carpeta del libro

# Paquetes. EBImage se instala desde Bioconductor (una sola vez):
#   install.packages("BiocManager"); BiocManager::install("EBImage")
library(EBImage)     # lectura de imágenes, umbral, morfología, watershed, medidas
library(tidyverse)   # tablas (dplyr, tidyr), lectura de CSV (readr), gráficos (ggplot2)

# Parámetros ------------------------------------------------------------------
# Unidades: px = píxeles; mm = milímetros. Los valores son los de las imágenes
# simuladas (4000 x 3000 px, unos 20 px/mm); con otra cámara o distancia
# hay que revisar sobre todo los de las tarjetas.

# Tarjetas de escala (blancas, con un cuadrado negro en el centro)
LADO_TARJETA_MM <- 20      # lado del cuadrado negro, medido con calibre (mm)
ZONA_TARJETA    <- 80:600  # filas y columnas (px) donde se busca el cuadrado negro,
                           # contadas desde la esquina superior izquierda; para la
                           # tarjeta inferior derecha se cuentan desde esa esquina.
                           # Debe quedar dentro de la tarjeta (solo blanco y negro).
EXCL_PX         <- 700     # lado (px) del cuadrado de cada esquina que ocupa la
                           # tarjeta y que se excluye de la medida de granos

# Segmentación
TOL_WS          <- 3       # tolerancia del watershed. Valores bajos separan más:
                           # con 1 se parten las piezas alargadas en dos; valores
                           # altos dejan unidos granos que se tocan
SIGMA_DM        <- 2       # suavizado del mapa de distancias (px). Más suavizado
                           # evita partir granos rectangulares, pero puede no
                           # separar granos pequeños en contacto
AREA_MIN_MM2    <- 0.2     # área mínima medida (mm²), equivalente a un diámetro de
                           # 0,5 mm; por debajo, los objetos tienen muy pocos píxeles
UMBRAL_BRILLO   <- 0.97    # brillo (0 = negro, 1 = blanco) por encima del cual un
                           # objeto se considera reflejo y se excluye

# Clasificación de los objetos
K_FRAGMENTO     <- 0.5     # fragmento: anchura mínima < K_FRAGMENTO x referencia
Q_REF           <- 0.75    # sin arista nominal, referencia = percentil Q_REF de la anchura
                           # del lote (válido mientras los fragmentos < ~75 % de los objetos)
TAM_PEQUENO_MM  <- 2       # grano pequeño: anchura mínima < TAM_PEQUENO_MM (mm).
                           # VALOR PROVISIONAL: ajustar al tipo de queso o a la luz
                           # de la rejilla de desuerado
CIRC_IRREG      <- 0.7     # objeto irregular: circularidad < CIRC_IRREG
                           # (1 = círculo; un cuadrado perfecto = 0,785)
# Con arista nominal, el umbral de fragmento es válido para grano recién cortado;
# tras el calentamiento corregir la arista por la contracción medida.

# Comprobaciones
DIF_ESCALA_MAX  <- 2       # diferencia máxima de escala entre las dos tarjetas (%).
                           # VALOR PROPUESTO, sin validar: por encima, repetir la foto

# 1. Calibración --------------------------------------------------------------
# Devuelve la escala (px por mm) a partir del cuadrado negro de una tarjeta.
#   img: imagen en color; x, y: filas y columnas del recorte, interior a la tarjeta
calibrar <- function(img, x, y, lado_mm = LADO_TARJETA_MM) {
  rec <- channel(img[x, y, ], "luminance")              # recorte en escala de grises
  patron <- bwlabel(fillHull(rec < otsu(rec)))          # zonas oscuras, numeradas
  area_px <- max(table(patron[patron > 0]))             # la mayor = cuadrado negro
  sqrt(area_px) / lado_mm                               # lado en px / lado en mm
}

# Anchura mínima (diámetro de Feret mínimo) de un contorno, en px.
# Distancia mínima entre dos tangentes paralelas: la dimensión que decide si un
# trozo pasa por una abertura. En un grano cúbico coincide con la arista.
# +1 px porque los puntos del contorno son centros de píxel del borde.
#   p: matriz de coordenadas (x, y) de los puntos del contorno
# Método: para cada lado del polígono convexo que envuelve el contorno, se mide
# la distancia al punto más alejado; la anchura mínima es la menor de ellas.
feret_min_px <- function(p) {
  h <- p[chull(p), , drop = FALSE]                      # envolvente convexa
  n <- nrow(h)
  if (n < 3) return(1)
  e <- h[c(2:n, 1), , drop = FALSE] - h                 # vectores de cada lado
  L <- sqrt(rowSums(e^2))                               # longitud de cada lado
  d <- vapply(which(L > 0), \(i)
              max(abs((h[, 1] - h[i, 1]) * e[i, 2] - (h[, 2] - h[i, 2]) * e[i, 1])) / L[i],
              numeric(1))
  min(d) + 1
}

# 2. Segmentación y medida ----------------------------------------------------
# Mide todos los objetos de una imagen y devuelve una tabla con una fila por objeto.
medir_granos <- function(archivo) {
  img  <- readImage(archivo)                  # imagen en color
  gris <- channel(img, "luminance")           # escala de grises (0 = negro, 1 = blanco)
  nx <- dim(gris)[1]; ny <- dim(gris)[2]      # tamaño de la imagen en px

  # escala con cada tarjeta: px_mm (superior izquierda) y px_mm2 (inferior derecha)
  px_mm  <- calibrar(img, ZONA_TARJETA, ZONA_TARJETA)
  px_mm2 <- calibrar(img, nx - rev(ZONA_TARJETA), ny - rev(ZONA_TARJETA))

  # máscara binaria: TRUE en los píxeles de grano, FALSE en el fondo
  gs   <- gblur(gris, sigma = 1)                         # suavizado ligero (ruido)
  masc <- gs > otsu(gs)                                  # umbral de Otsu
  masc <- fillHull(opening(masc, makeBrush(3, shape = "disc")))  # limpieza y relleno
  masc[1:EXCL_PX, 1:EXCL_PX] <- FALSE                    # fuera: tarjeta sup.-izq.
  masc[(nx - EXCL_PX + 1):nx, (ny - EXCL_PX + 1):ny] <- FALSE    # fuera: tarjeta inf.-der.

  # separación de granos en contacto: watershed sobre el mapa de distancias
  # (distancia de cada píxel de grano al fondo), suavizado para no partir
  # granos rectangulares por la mitad. seg numera los objetos: 0 = fondo, 1, 2, ...
  dm  <- gblur(distmap(masc), sigma = SIGMA_DM) * masc
  seg <- watershed(dm, tolerance = TOL_WS, ext = 1)

  # objetos cortados por el borde de la imagen o por las zonas de las tarjetas:
  # se medirían truncados, así que se marcan y se excluyen de los indicadores
  # marco: píxeles del borde de la imagen y del límite de las zonas de las tarjetas
  marco <- matrix(FALSE, nx, ny)
  marco[c(1, nx), ] <- TRUE
  marco[, c(1, ny)] <- TRUE
  marco[EXCL_PX + 1, 1:(EXCL_PX + 1)] <- TRUE
  marco[1:(EXCL_PX + 1), EXCL_PX + 1] <- TRUE
  marco[nx - EXCL_PX, (ny - EXCL_PX):ny] <- TRUE
  marco[(nx - EXCL_PX):nx, ny - EXCL_PX] <- TRUE
  ids_borde <- setdiff(unique(imageData(seg)[marco]), 0)

  # imagen de control: contornos en rojo, para revisar la segmentación a simple vista
  dir.create(file.path(DIR, "imagenes/control"), showWarnings = FALSE, recursive = TRUE)
  writeImage(paintObjects(seg, img, col = "red"),
             file.path(DIR, "imagenes/control", basename(archivo)), quality = 92)

  # medidas de EBImage para cada objeto, en px:
  fs <- computeFeatures.shape(seg)            # forma: área (s.area), perímetro...
  fm <- computeFeatures.moment(seg)           # momentos: centro, eje mayor, excentricidad
  fb <- computeFeatures.basic(seg, gris)      # intensidad: percentiles del brillo

  # contornos: perímetro como longitud de la cadena (diagonales = √2 px;
  # s.perimeter cuenta píxeles de borde y da circularidades > 1) y anchura mínima
  oc <- ocontour(seg)                         # coordenadas del contorno de cada objeto
  idx <- as.integer(names(oc))                # número de objeto de cada contorno
  perim_px <- anchura_px <- rep(NA_real_, nrow(fs))
  perim_px[idx] <- map_dbl(oc, \(c) {
    d <- diff(rbind(c, c[1, ]))
    sum(sqrt(rowSums(d^2)))
  })
  anchura_px[idx] <- map_dbl(oc, feret_min_px)

  # tabla de resultados, pasada a mm con la escala de la primera tarjeta:
  #   cx_px, cy_px   centro del objeto (px)        area_mm2    área
  #   perim_mm       perímetro                     anchura_mm  anchura mínima (Feret)
  #   eje_may_mm     eje mayor de la elipse        excentric   excentricidad (0 = círculo)
  #   brillo_q99     percentil 99 del brillo       borde       TRUE si toca el borde
  #   d_eq_mm        diámetro equivalente, del círculo de igual área
  #   circular       circularidad 4·pi·área/perímetro² (1 = círculo)
  #   reflejo        TRUE si brillo_q99 >= UMBRAL_BRILLO
  tibble(archivo    = basename(archivo),
         id         = seq_len(nrow(fs)),
         cx_px      = fm[, "m.cx"],
         cy_px      = fm[, "m.cy"],
         area_mm2   = fs[, "s.area"] / px_mm^2,
         perim_mm   = perim_px / px_mm,
         anchura_mm = anchura_px / px_mm,
         eje_may_mm = fm[, "m.majoraxis"] / px_mm,
         excentric  = fm[, "m.eccentricity"],
         brillo_q99 = fb[, "b.q099"],
         px_mm      = px_mm,
         px_mm2     = px_mm2,
         borde      = seq_len(nrow(fs)) %in% ids_borde) |>
    filter(area_mm2 >= AREA_MIN_MM2) |>
    mutate(reflejo  = brillo_q99 >= UMBRAL_BRILLO,
           d_eq_mm  = sqrt(4 * area_mm2 / pi),
           circular = 4 * pi * area_mm2 / perim_mm^2)
}

# Lista de imágenes y medida de todas ellas. El nombre de cada archivo se
# separa en fecha, cuba, momento, punto y repetición (rep).
archivos <- list.files(file.path(DIR, "imagenes/granos"), pattern = "\\.jpg$", full.names = TRUE)

granos <- map(archivos, medir_granos) |>        # unos segundos por imagen
  list_rbind() |>
  separate_wider_delim(archivo, delim = "_",
                       names = c("fecha", "cuba", "momento", "punto", "rep"),
                       cols_remove = FALSE) |>
  mutate(rep = str_remove(rep, "\\.jpg$"))

# 3. Referencia de fragmento y clasificación ------------------------------------
# ref_mm: tamaño de referencia de cada lote (arista nominal o percentil Q_REF).
# fragmento, pequeno, irregular: TRUE/FALSE para cada objeto.
cubas <- read_csv2(file.path(DIR, "cubas.csv"), locale = locale(encoding = "ISO-8859-1"),
                   col_types = cols(cuba = col_character(),
                                    arista_nominal_mm = col_double()))

granos <- granos |>
  left_join(cubas, by = "cuba") |>
  group_by(fecha, cuba, momento) |>
  mutate(ref_origen = if_else(is.na(arista_nominal_mm), paste0("p", 100 * Q_REF), "arista"),
         ref_mm     = if_else(is.na(arista_nominal_mm),
                              quantile(anchura_mm[!reflejo & !borde], Q_REF),
                              arista_nominal_mm)) |>
  ungroup() |>
  mutate(fragmento = anchura_mm < K_FRAGMENTO * ref_mm,
         pequeno   = anchura_mm < TAM_PEQUENO_MM,
         irregular = circular < CIRC_IRREG)

sin_arista <- granos |> filter(ref_origen != "arista") |> distinct(cuba)
if (nrow(sin_arista) > 0)
  message("Sin arista nominal (referencia = percentil ", 100 * Q_REF,
          " de la anchura): ", paste(sin_arista$cuba, collapse = ", "))

write.csv2(granos, file.path(DIR, "granos_medidos.csv"), row.names = FALSE,
           fileEncoding = "ISO-8859-1")

# 4. Comprobaciones (paso 7 del procedimiento operativo del anexo) -------------
# dif_escala_pct: diferencia entre la escala de las dos tarjetas (%). Si es
# grande, la cámara no estaba paralela a la bandeja.
escala <- granos |>
  distinct(archivo, px_mm, px_mm2) |>
  mutate(dif_escala_pct = 100 * (px_mm2 / px_mm - 1))
escala
fuera <- escala |> filter(abs(dif_escala_pct) > DIF_ESCALA_MAX)
if (nrow(fuera) > 0)
  message("Diferencia de escala mayor del ", DIF_ESCALA_MAX,
          " % (repetir la foto): ", paste(fuera$archivo, collapse = ", "))

# Objetos excluidos por tocar el borde de la imagen o la zona de las tarjetas
bordes <- granos |> filter(borde) |> count(archivo, name = "n_borde")
if (nrow(bordes) > 0)
  message("Objetos en el borde, excluidos: ",
          paste0(bordes$archivo, " (", bordes$n_borde, ")", collapse = ", "))

# 5. Resumen por submuestra (imagen) ------------------------------------------
# Indicadores de cada imagen, sin reflejos ni objetos en el borde:
#   n_granos      número de objetos medidos
#   d50_mm        mediana del diámetro equivalente
#   span          (d90 - d10) / d50: dispersión de tamaños (adimensional)
#   pct_frag      % de fragmentos (en número de objetos)
#   pct_pequenos  % de objetos con anchura < TAM_PEQUENO_MM
#   pct_irreg     % de objetos con circularidad < CIRC_IRREG
#   circ_mediana  mediana de la circularidad
#   d32_mm        diámetro de Sauter, suma(d^3)/suma(d^2): pesa más los granos grandes
INDIC <- c("d50_mm", "span", "pct_frag", "pct_pequenos", "pct_irreg",
           "circ_mediana", "d32_mm")

indicadores <- function(d, circ, frag, peq, irr) {
  q <- quantile(d, c(0.1, 0.5, 0.9))
  tibble(n_granos     = length(d),
         d50_mm       = q[[2]],
         span         = (q[[3]] - q[[1]]) / q[[2]],
         pct_frag     = 100 * mean(frag),
         pct_pequenos = 100 * mean(peq),
         pct_irreg    = 100 * mean(irr),
         circ_mediana = median(circ),
         d32_mm       = sum(d^3) / sum(d^2))
}

resumen_sub <- granos |>
  filter(!reflejo, !borde) |>
  group_by(fecha, cuba, momento, punto, rep, ref_origen, ref_mm) |>
  reframe(indicadores(d_eq_mm, circular, fragmento, pequeno, irregular))

write.csv2(resumen_sub, file.path(DIR, "resumen_submuestras.csv"), row.names = FALSE,
           fileEncoding = "ISO-8859-1")

# 6. Resumen por lote: media y desviación típica entre submuestras --------------
# Lote = fecha + cuba + momento. de = desviación típica entre los puntos de la cuba.
resumen_lote <- resumen_sub |>
  pivot_longer(all_of(INDIC), names_to = "indicador", values_to = "valor") |>
  group_by(fecha, cuba, momento, ref_origen, ref_mm, indicador) |>
  reframe(n_submuestras = n(),
          media = mean(valor),
          de    = sd(valor))

write.csv2(resumen_lote, file.path(DIR, "resumen_lotes.csv"), row.names = FALSE,
           fileEncoding = "ISO-8859-1")

# tabla compacta: media ± DE
resumen_lote |>
  mutate(texto = sprintf("%.2f ± %.2f", media, de)) |>
  select(fecha, cuba, momento, ref_origen, ref_mm, indicador, texto) |>
  pivot_wider(names_from = indicador, values_from = texto) |>
  select(fecha, cuba, momento, ref_origen, ref_mm, all_of(INDIC))

# 7. Gráfico comparativo entre lotes --------------------------------------------
# Un panel por indicador; cada punto es una submuestra.
etiquetas <- c(d50_mm       = "d50 (mm)",
               span         = "Span",
               pct_frag     = "Fragmentos (% en número)",
               pct_pequenos = paste0("Anchura < ", TAM_PEQUENO_MM, " mm (% en número)"),
               pct_irreg    = paste0("Irregulares, C < ", CIRC_IRREG, " (% en número)"),
               circ_mediana = "Circularidad mediana",
               d32_mm       = "d32 (mm)")

resumen_sub |>
  mutate(lote = paste(cuba, fecha)) |>
  pivot_longer(all_of(INDIC), names_to = "indicador", values_to = "valor") |>
  mutate(indicador = factor(indicador, levels = names(etiquetas), labels = etiquetas)) |>
  ggplot(aes(lote, valor)) +
  stat_summary(fun.data = \(y) data.frame(y = mean(y), ymin = mean(y) - sd(y),
                                          ymax = mean(y) + sd(y)),
               colour = "grey40", linewidth = 0.6) +
  geom_point(aes(colour = punto), size = 2,
             position = position_jitter(width = 0.08, height = 0, seed = 1)) +
  facet_wrap(~ indicador, scales = "free_y", ncol = 4) +
  labs(x = "Lote (cuba y fecha)", y = NULL, colour = "Submuestra",
       caption = "Barras: media ± desviación típica entre submuestras") +
  theme_bw() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

# 8. Distribución acumulada de la anchura por lote -------------------------------
# Una curva por imagen: fracción de objetos con anchura menor que cada valor.
umbrales <- granos |>
  distinct(fecha, cuba, momento, ref_mm) |>
  mutate(lote = paste(cuba, fecha), umbral_frag = K_FRAGMENTO * ref_mm)

granos |>
  filter(!reflejo, !borde) |>
  mutate(lote = paste(cuba, fecha)) |>
  ggplot(aes(anchura_mm, colour = lote)) +
  stat_ecdf(aes(group = archivo)) +
  geom_vline(aes(xintercept = umbral_frag, colour = lote), data = umbrales,
             linetype = 2) +
  geom_vline(xintercept = TAM_PEQUENO_MM, linetype = 3) +
  scale_x_log10() +
  labs(x = "Anchura mínima (mm)", y = "Fracción acumulada (número)", colour = "Lote",
       caption = paste0("Discontinua: umbral de fragmento de cada lote. ",
                        "Punteada: umbral de grano pequeño (", TAM_PEQUENO_MM, " mm)")) +
  theme_bw()

