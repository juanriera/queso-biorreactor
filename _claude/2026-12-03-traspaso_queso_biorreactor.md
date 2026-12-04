# Traspaso: libro «El queso como biorreactor. Introducción a la tecnología quesera»

Fecha: 4 de diciembre de 2026 (actualizado al cierre de la sesión)

## Proyecto

- Libro Quarto (HTML + PDF con Typst) que sirve de soporte documental a una formación universitaria en tecnología quesera, impartida en línea.
- Repositorio: `juanriera/queso-biorreactor`. Se publica desde `/docs` en GitHub Pages (juanriera.github.io/queso-biorreactor).
- **El sitio web está desactivado temporalmente** hasta terminar las correcciones. Las comprobaciones se hacen sobre los archivos del repositorio, no sobre la web.
- Licencia CC BY-NC-SA 4.0. Las figuras de terceros conservan su propia licencia y se citan en el pie.

## Flujo de trabajo

- Juan trabaja en carpetas locales (Explorador de Windows) y sube con GitHub Desktop. Dar instrucciones de archivos y carpetas, no comandos git.
- Orden de renderizado: primero el HTML (`quarto render`), después el PDF con `render_pdf.bat` (`quarto render documento-typst.qmd --profile typst`). El render HTML vacía `docs/`, por eso el PDF va después.
- Entregar qmd sueltos o zip con los archivos cambiados. No regenerar archivos completos salvo petición; cambios pequeños se hacen directamente, los grandes se proponen antes.
- En Typst, los títulos de nivel 3 sin numerar pierden la etiqueta: no hacer referencias cruzadas a ellos (usar la sección de nivel 2 que los contiene).

## Convenciones de redacción

- Español académico, sin incisos entre rayas (usar paréntesis o comas), sin «genuinamente» ni «honestamente».
- Mayúscula solo en nombres propios; «retentado», no «retenido»; el coeficiente ESM/MP se expresa en %.
- Referencias cruzadas por nombre de capítulo; citas `[@clave]`; bibliografía en `referencias.bib`.
- Imágenes en `imagenes/NNN/` según el capítulo; datos en `datos/`.
- No incluir datos sin fuente verificada; advertir explícitamente lo que no se ha podido comprobar.

## Estructura de capítulos (archivo → capítulo)

010 biorreactor (1) · 020 leche · 030 biocatalizadores · 040 coagulación · 050 mapa tecnológico de Mietton (5) · 060 desuerado (6) · 070 acidificación (7) · 080 salado (8) · 090 maduración (9) · 110 economía del proceso (12) · 910 cuestiones · 920 referencias.

## Cambios recientes (ya en el repositorio salvo lo indicado)

- **Cap. 9 (090):**
  - figura del queso azul de Tetra Pak eliminada;
  - apartado «Dos quesos asturianos con mohos: Cabrales y Gamonéu» con su caso práctico (incluye la palanca «El coagulante»);
  - 9.7 «El Camembert, de la cuba al afinado» con:
    - subapartado «La fabricación» (Sicard);
    - transporte en la matriz (Walstra, McSweeney 2004);
    - nueva figura de sección completa `imagenes/009/maduracion_camembert.svg`;
    - foto `imagenes/009/camembert_corte.jpg` (NJGJ, Wikimedia Commons, CC BY 2.5);
    - párrafo del aroma.
  - En el PDF, figura y foto van juntas en una página con márgenes de 1 cm (bloque `content-visible unless-format="html"`).
- **Cap. 8 (080):** figura humedad–a~w~ trasladada desde el cap. 5 (`imagenes/008/humedad_aw_quesos.svg`); frase de a~w~ con los datos de Hill y Ferrer (Cheddar 0,98 → 0,88).
- **Cap. 6 (060):** el ejemplo de Sicard reducido a una frase que remite al 9.7.
- **Cap. 12 (110):** párrafo sobre la recuperación de MG baja (83,99 %) y el presupuesto de mejora.
- **Cap. 1 (010):** ecuación del balance global con «Merma de maduración» y frase explicativa.
- Eliminadas en todo el libro las frases «valores leídos sobre la figura».
- Nueva referencia: McSweeney2004 (Int J Dairy Technol 57:127–144, doi 10.1111/j.1471-0307.2004.00147.x).
- **Cap. 1 (010), sesión del 4 de diciembre:**
  - figura de composición pasada a leche de vaca, con «suero» y la sal separada de las sales minerales (cambiado por Juan);
  - 1.2: restaurada la ecuación `Leche + coagulante + fermentos + sal → Queso + Suero + Merma de maduración` y la frase de la merma (Sicard, 12 %, `@sec-afinado-camembert`), que se habían perdido al copiar encima. El párrafo «Por eso el rendimiento…» sigue a la figura y termina remitiendo a `#sec-balance-etapas`;
  - nuevo apartado final `## Balance de materia por etapas {#sec-balance-etapas}`, antes del resumen:
    - frase sobre la nata de suero: en el balance es producto obtenido aunque en la @fig-pfd vuelva al colector; el suero desnatado se sigue hasta su secado;
    - diagrama `@fig-flujo-balance`: Mermaid en HTML (`fig-width: 5.5`) y `imagenes/001/balance_flujo_materia.svg` en PDF (bloques `content-visible`). El SVG se generó desde el mismo Mermaid con mermaid-cli y `htmlLabels: false`; si cambian los datos, hay que regenerarlo;
    - tabla `@tbl-balance-global` por etapas (1 Fabricación y salado, 2 Maduración, 3 Desnatado del suero, 4 Secado del suero, Balance global), filas «Entra:/Sale:» con destino entre paréntesis, solo masas en g por 1 L de leche. `tbl-colwidths="[37,9,7,10,10,11,6,10]"`;
    - en PDF la tabla va envuelta en bloques `{=typst}` `#[` … `]` con texto 8,5 pt, celdas en Arial 8 pt sin justificar y figura partible. Los dos bloques van juntos: si se borra uno falla el render.
  - Datos de `balance_general_proceso.xlsx` (transpuesta con `TRANSPONER`). Los valores SUPUESTO se dan por válidos (decisión de Juan). Pie: «lote tipo de queso de vaca».
  - HTML y PDF revisados por Juan: correctos.

## Pendiente

1. ~~Cap. 1.2, figura de composición~~ (cerrado).
2. **Hoja `balance_general_proceso.xlsx`:** decidir más adelante si se publica en `datos/` como material descargable (comprobar antes que no tiene vínculos externos). De momento no.
3. **Presentaciones de las sesiones:** Juan elegirá formato (pptx, PDF o web). Faltan las sesiones 3–5 en web y añadir el material de Cabrales y Gamonéu a la sesión 4. No tocar hasta que lo indique.
4. **Asuntos antiguos abiertos:**
   - fuentes de fotos (caps. 4, 6 y 11, y las de la figura de Lenoir);
   - referencia de la κ-caseína Ser127/Ser149;
   - figura MFGM;
   - fecha de Lenoir (1983 FIL-IDF o 1985 Biofutur) y redibujo de su figura;
   - artículo de clasificación de Baltasar Mayo;
   - LICENSE.md del repositorio;
   - texto del protocolo de tamizado del grano de cuajada (cap. 6, si Juan lo aporta).
5. **Reactivar GitHub Pages** cuando terminen las correcciones.

## Fuentes disponibles (PDF aportados por Juan)

Walstra et al. 2006 (Dairy Science and Technology), Hill y Ferrer, Mietton 1994, Sicard 2010, McSweeney 2004, Fox (cap. salado), pliegos DOP de Cabrales y Gamonéu, Rodríguez et al. 2025 (Cabrales, Foods), González de Llano et al. 1990 (Gamonéu). En una conversación nueva habrá que volver a subir los que hagan falta.
