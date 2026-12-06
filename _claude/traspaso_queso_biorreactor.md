# Traspaso: libro «El queso como biorreactor. Introducción a la tecnología quesera»

Fecha: 4 de diciembre de 2026 (actualizado por la noche)

## Proyecto

- Libro Quarto (HTML + PDF con Typst) que sirve de soporte documental a una formación universitaria en tecnología quesera, impartida en línea.
- Repositorio: `juanriera/queso-biorreactor`. Se publica desde `/docs` en GitHub Pages (juanriera.github.io/queso-biorreactor).
- **GitHub Pages reactivado el 4 de diciembre.** Lo que se sube a `docs/` queda publicado.
- **Carpeta de trabajo:** la del repositorio que abre GitHub Desktop (*Repository → Show in Explorer*). En OneDrive hay una copia de seguridad con la misma estructura; el 4 de diciembre se trabajó por error en ella y hubo que copiar todo al repositorio.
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

010 biorreactor (1) · 020 leche (2) · 030 biocatalizadores (3) · 040 coagulación (4) · 050 mapa tecnológico de Mietton (5) · 060 desuerado (6) · 070 acidificación (7) · 080 salado (8) · 090 maduración (9) · 095 suero (10) · 100 equipos y líneas de proceso (11) · 110 economía del proceso (12) · 900 glosario · 910 cuestiones · 920 referencias.

Las carpetas de imágenes no siguen el número de capítulo: `imagenes/010/` es del cap. 11 (equipos) y `imagenes/011/` del cap. 12 (economía).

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
- **Composición revisada (4 de diciembre, tarde):** en `balance_general_proceso.xlsx`, sales minerales de la leche 7,5 g/L (antes 9,0) y MG del suero desnatado 0,07 % (antes 0,05 %), para que el suero en polvo quede dentro de la tabla 19.7 del *Dairy Processing Handbook* (proteína 11,1 %, lactosa 74,8 %, MG 1,0 %, minerales 9,2 %, humedad 4,0 %). Documentado en la pestaña Notas. Nata de suero: 22,87 g (la hoja fija su MG en 22,5 %). Tabla y diagrama del cap. 1 actualizados con los valores de la hoja.
- **Pérdidas en el cap. 1:** ecuación del 1.2 en dos líneas (`aligned`, salto tras la flecha) con término «Pérdidas» y frase que remite al cap. 12. En el diagrama, óvalo «Pérdidas en la quesería, 0 g (caso ideal)» unido a las etapas 1–3 y óvalo aparte «Pérdidas en el secado, 0 g» (borde discontinuo). El orden de los óvalos se fuerza con enlaces invisibles (`PQ ~~~ PS`) y el orden de declaración: no quitarlos.
- **Cap. 12 (110):** nuevo apartado `## El balance por etapas con pérdidas {#sec-balance-perdidas}` tras el 12.6, con diagrama `@fig-balance-perdidas` (Mermaid en HTML, `imagenes/011/balance_perdidas_etapas.svg` a 15 cm en PDF). Misma composición del cap. 1; supuestos: balance líquido 2 %, finos no recuperados 1 % de la MG en cuba [@Riera2026gestion, cap. 5], pérdidas físicas en maduración 1 % del queso salado, secado 2,5 % de la materia seca; expulsiones de la desnatadora «sin estimar». Leche recibida 1051,00 g, pérdidas 25,01 g, queso curado 101,22 g, recuperación de MG 81,6 % (85,1 % sin pérdidas). Las cifras de pérdidas de maduración y secado de documentos externos no tenían fuente verificable: la de 96,5–98,5 % atribuida al manual de Tetra Pak no está en sus caps. 18 ni 19.
- **Fotos sin licencia sustituidas** (cada una con un comentario `<!-- Origen … -->` en el qmd):
  - cap. 4: prueba de corte → `imagenes/004/prueba_corte_usda.jpg` (USDA, Bob Nichols 2013, dominio público). Panel del gel láctico eliminado; la figura `#fig-geles` ya no existe y queda `#fig-gel-cuajo` sola;
  - cap. 6: `imagenes/006/corte_lira_usda.jpg` (`@fig-corte-lira`, tras la figura de las liras) y `imagenes/006/agitacion_cuba_usda.jpg` (`@fig-agitacion`, punto 2), en lugar de la cuba de cobre (`#fig-cuba-cobre` eliminada);
  - cap. 8: `imagenes/008/salado_salmuera_parmigiano.jpg` (`@fig-salmuera`; Pramzan, CC BY-SA 3.0), con frase sobre saladeros superficiales y profundos;
  - cap. 11: `imagenes/010/moldeo_manual_usda.jpg` (USDA, dominio público), con la etiqueta `#fig-moldeo-cuba` conservada.
- **Tesis de Arroyo (Cabrales, curso 1969-70):** revisada; no se incluye en el libro (demasiado particular). Útil para Vadequesum o el artículo del Gamonéu; antes de citarla, confirmar año de lectura y si se publicó (posible libro de 1974, Santander). Las imágenes generadas con Gemini a partir de ella no se usan.

- **Referencias (6 de diciembre):** última referencia del apéndice C actualizada a *Cheese* 5.ª ed. (2025); nueva entrada `McSweeney2025Cheese` en `referencias.bib`. Editores según la página de Elsevier: McSweeney, Cotter, Everett y Govindasamy-Lucey (Fox no figura); publicada el 20 de junio de 2025; ISBN 978-0-443-15956-5 (impreso). El sello (Academic Press) y la ciudad no constan en esa página: sin verificar.
- **Cap. 1 y 12:** frase que advierte de que el balance lleva el suero hasta suero en polvo, sin las rutas de fraccionamiento del cap. 10 (`#sec-suero`).
- **Cap. 8:** nuevo ábaco `@fig-abaco-aw` (`imagenes/008/abaco_aw_humedad_sal.svg`), elaboración propia a partir de la ecuación de Marcos (1993) citada por Fox; escalas 35–60 % de humedad y 0–4 % de sal, sin comprobar el intervalo de validez original de la ecuación.

## Pendiente

0. **Para cerrar la subida del 4 de diciembre** (en la carpeta del repositorio):
   - copiar el `040-coagulacion.qmd` final (sin panel del gel láctico);
   - borrar `imagenes/004/foto_gel_lactico.jpg`, `imagenes/004/foto_prueba_corte.jpg`, `imagenes/006/foto_cuba_cobre.jpg` e `imagenes/010/foto_moldeo_cuba.jpg`;
   - renderizar HTML y PDF (el PDF subido era de las 12:59 y aún tenía el gel láctico);
   - comprobar que esas fotos no quedan en `docs/imagenes/`;
   - opcional: borrar `imagenes/001/balance_flujo_materia-v1…v4.svg` e `imagenes/011/balance_perdidas_etapas-v1.svg`, que no se usan;
   - commit y push, y revisar repositorio y web.
1. **Foto propia de la cuajada láctica** (cap. 4): cuando Juan la haga, recuperar la figura de dos paneles `#fig-geles` (gel láctico a la izquierda, «Fotografía: Juan Riera»; prueba de corte USDA a la derecha). La foto antigua es de autor desconocido y no se publica.
2. **Hoja `balance_general_proceso.xlsx`:** decidir más adelante si se publica en `datos/` como material descargable (comprobar antes que no tiene vínculos externos). De momento no.
3. **Presentaciones de las sesiones:** Juan elegirá formato (pptx, PDF o web). Faltan las sesiones 3–5 en web y añadir el material de Cabrales y Gamonéu a la sesión 4. No tocar hasta que lo indique.
4. **Asuntos antiguos abiertos:**
   - fuentes de las fotos de la figura de Lenoir (cap. 5: el pie dice «Fuente de las fotografías: pendiente» y ya está publicado);
   - referencia de la κ-caseína Ser127/Ser149;
   - figura MFGM;
   - fecha de Lenoir (1983 FIL-IDF o 1985 Biofutur) y redibujo de su figura;
   - artículo de clasificación de Baltasar Mayo;
   - LICENSE.md del repositorio;
   - texto del protocolo de tamizado del grano de cuajada (cap. 6, si Juan lo aporta).
5. ~~Reactivar GitHub Pages~~ (hecho el 4 de diciembre).

## Fuentes disponibles (PDF aportados por Juan)

Walstra et al. 2006 (Dairy Science and Technology), Hill y Ferrer, Mietton 1994, Sicard 2010, McSweeney 2004, Fox (cap. salado), pliegos DOP de Cabrales y Gamonéu, Rodríguez et al. 2025 (Cabrales, Foods), González de Llano et al. 1990 (Gamonéu), Tetra Pak *Dairy Processing Handbook* caps. 18 y 19 (en markdown), tesis de Arroyo (Cabrales, en markdown). En una conversación nueva habrá que volver a subir los que hagan falta.
