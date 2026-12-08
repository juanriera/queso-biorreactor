# Traspaso: libro «El queso como biorreactor. Introducción a la tecnología quesera»

Fecha: 7 de diciembre de 2026

## Proyecto

- Libro Quarto (HTML + PDF con Typst) que sirve de soporte documental a una formación universitaria en tecnología quesera, impartida en línea.
- Repositorio: `juanriera/queso-biorreactor`. Se publica desde `/docs` en GitHub Pages (juanriera.github.io/queso-biorreactor).
- El sitio vuelve a estar publicado. **El PDF no se renderiza ni se sube hasta que estén terminados los cambios de todos los capítulos.** Mientras tanto, el enlace «Descargar en PDF» da error 404 (el render HTML borra `docs/queso-biorreactor.pdf`).
- `_quarto.yml` tiene `date-modified: 2026-11-22` fijo; Juan puede cambiarlo a mano o probar `date-modified: last-modified`.

## Flujo de trabajo

- Juan trabaja en carpetas locales (Explorador de Windows) y sube con GitHub Desktop. Dar instrucciones de archivos y carpetas, no comandos git.
- Orden de renderizado: primero el HTML (`quarto render`), después el PDF con `render_pdf.bat`. El render HTML vacía `docs/`.
- Entregar qmd sueltos con los cambios. Cambios pequeños se hacen directamente; los grandes se proponen antes (texto actual y propuesto) y se aplican cuando Juan lo aprueba.
- Trabajar por pasos y revisar el repositorio (clon en `/home/claude/qb` en esta sesión; en una nueva habrá que clonarlo) antes de cada cambio.

## Convenciones de redacción y de fuentes

- Español académico, sin incisos entre rayas, sin «genuinamente» ni «honestamente». Mayúscula solo en nombres propios.
- *Brassage* = «agitación» (no existe «brasado» ni «brassado»).
- **No citar las notas del blog de Juan** (`Riera2026curvas` eliminada del libro y del bib). Sí son válidas las citas a su libro *La gestión industrial de la quesería* (`Riera2026gestion`, cap. 11).
- **Toda afirmación técnica debe apoyarse en bibliografía de referencia.** Lo que no se pueda constatar se elimina en lugar de presentarlo como hecho. Citar con página siempre que sea posible.

## Cambios de hoy (todos en el repositorio salvo el cap. 3)

### Cap. 7 (070-acidificacion.qmd)

- Eliminado el modelo de Baranyi (su latencia no es identificable frente al desplazamiento de $t_i$: correlación −1). Figura de modelos con tres paneles (logístico, Gompertz, Richards).
- Curvas reales: fermentos Danisco MA11 y TA050, tomadas de Gaüzère 2012 (diapositivas 33–34). Temperaturas del MA11 corregidas (25, 32 y 37 °C). Tabla de parámetros: «Elaboración propia a partir de… Gaüzère».
- Párrafo de ν: característica de la cepa, pero varía con la temperatura dentro de cada cepa.
- Nueva figura del efecto de la dosis (`imagenes/007/10-dosis-logistica.png`, script `scripts/fig_dosis_logistica.R`): tres curvas logísticas X/2, X, 2X separadas un tiempo de generación (1 h), misma $V_{max}$. Texto según Mietton 1994, pp. 71–73 (tres regímenes según la siembra; tg de mesófilos ≈1 h a 32–35 °C, 2 h a 25–28 °C, 4 h a 20–23 °C; ½ h en termófilos a 40–45 °C).
- Revisadas todas las afirmaciones que se atribuían al blog, contrastadas con Fox 2017, Fagan 2017, Mietton 1994 y Gaüzère 2012: pH final (Fox p. 19), referencia de $K$ (Gaüzère), capacidad tampón (Mietton fig. 47), formato del fermento (Mietton p. 70), duración de la acidificación (Fox p. 18), apartado de desmineralización reducido a dos puntos (pH mientras sale suero, Fagan p. 157; velocidad, Fox pp. 18–19), aplicaciones prácticas (Mietton p. 69). Eliminados: criterio de $K$ 5,25–5,35, «ν > 1 más habitual», tabla «Qué modelo usar», frase interpretativa del Emmental.
- Scripts y datos del ajuste en el repositorio: `scripts/ajuste_3modelos.R`, `tabla_3modelos.R`, `tabla_vmax_temperatura.R`, `fig_curvas_danisco.R`, `fig_ajuste_danisco.R`, `ajuste_lotes_FP.R`; datos `datos/curvas-pH-Danisco.csv`, `datos/comparacion_3modelos.csv`.

### Cap. 3 (030-biocatalizadores.qmd), entregado, pendiente de que Juan lo suba

- Productos por mol de lactosa según el género (Fox, tabla 6.4).
- Fagos como principal causa de acidificación lenta (Fox p. 160) y su control (Fox pp. 171–173).
- Párrafo nuevo sobre el nitrógeno: auxotrofia, aminoácidos libres de la leche suficientes para ~25 % de la población máxima, sistema proteolítico (Fox pp. 143–144).
- Luedeking–Piret con cita original; lectura de $q_P = \alpha\mu + \beta$, asociación mixta (Shuler y Kargi pp. 167–168), mantenimiento (Doran sec. 12.14); rendimiento energético 4 frente a 76 mol de ATP (Fox p. 151).
- Decidido no meter en el cap. 3 la ecuación de inhibición por producto ni el coeficiente de mantenimiento de *L. casei* (van al anexo).

### Bibliografía (referencias.bib, en el repositorio)

- Añadidas: Gauzere2012, Charles2021, Fagan2017 (Cheese 4.ª ed., cap. 6, pp. 145–177; editores McSweeney, Fox, Cotter y Everett, por comprobar en la portada), Doran2013, ShulerKargi2002, Luedeking1959, Jeanson2015.
- Eliminada: Riera2026curvas.

## Pendiente

1. **Subir el cap. 3** y revisar el render.
2. **Comprobar en el cap. 7** dos bloques sin fuente que no venían del blog: la relación general mineralización–textura (cocidas elásticas, lácticas friables) y los dos primeros puntos de «Riesgos». Buscar apoyo en Mietton o Fox, o eliminarlos.
3. **Integración de los PDF de biorreactores, por partes** (síntesis en el Doc «Síntesis biorreactores», https://claude.ai/artifact/2MjjntpFXbyz1cxBsT8TH4):
   - siguiente paso: caps. 1 y 9 (microcolonias y difusión con Jeanson 2015 y Doran cap. 13; cultivos mixtos con Shuler y Kargi cap. 16, que tiene errores en 16.4);
   - después, el anexo: Juan debe decidir si completo (9 apartados) o reducido (1, 3, 5 y 7).
4. **Imágenes de la presentación PMS (Lactalis):** Juan revisa el Doc de cruce con las figuras del libro (https://claude.ai/artifact/B2eEsMDpx2uDoFMPgHjdaS). Integración posterior en caps. 4, 6 y 11. Dudas abiertas: originales con más resolución, unidades de la tabla de la diapositiva 88, pie de atribución.
5. **Blog:** actualización aplazada por Juan.
6. **Al final:** render del PDF y comprobación del enlace de descarga.
7. **Pendientes del traspaso del 4 de diciembre** (no revisados hoy): figura de composición del cap. 1.2, hoja `balance_general_proceso.xlsx`, presentaciones de las sesiones, fuentes de fotos (caps. 4, 6 y 11), κ-caseína Ser127/Ser149, figura MFGM, fecha y redibujo de Lenoir, artículo de Baltasar Mayo, LICENSE.md, protocolo de tamizado del grano.

## Fuentes disponibles (PDF aportados por Juan)

- Libros de bioprocesos: Doran 2013 (2.ª ed.) y Shuler y Kargi 2002 (2.ª ed.). Charles et al. 2021 (INSA Lyon). Manual de prácticas del IPN (no citable en el libro; útil para prácticas).
- Quesería: Mietton 1994, cap. IV-3, pp. 64–74 (acidificación, dosis de siembra); Fox et al. 2017, cap. 2 (pp. 17–20) y cap. 6 (pp. 142–161 y 171–176); Fagan et al. 2017 (sinéresis, Cheese 4.ª ed.); Gaüzère 2012 (presentación PPNC); presentación PMS de Lactalis; ficha del MA11.
- Ya citados en otros traspasos: Walstra et al. 2006, Hill y Ferrer, Sicard 2010, McSweeney 2004, pliegos DOP de Cabrales y Gamonéu.
- En una conversación nueva habrá que volver a subir los que hagan falta.
