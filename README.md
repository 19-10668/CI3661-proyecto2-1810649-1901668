# CI3361-proyecto-2-1910668-1810649

## integrantes:
* Gastón García - 1910668
* Renata Colon - 1810649

### Contenido del Repositorio
- **`mundo_chiquito.pl`**: Implementación principal del sistema en SWI-Prolog. Incluye:
  - **Núcleo del juego:** compatibilidad entre mostros (`compatibles/2`), generación de jugadas (`terna/3`), búsqueda de puentes (`puentes/3`) e impresión ordenada sin duplicados (`mundo_chiquito/0`).
  - **Validación e integridad:** verificación completa del catálogo, mazo y mano (`mazo_valido/0` y `errores_mazo/1`).
  - **Persistencia:** carga y guardado de mazos en archivos `.pl` con codificación UTF-8 (`cargar_mazo/1` y `guardar_mazo/1`).
  - **Búsqueda en anchura (BFS):** cálculo de cadenas de compatibilidad de longitud mínima entre dos mostros (`cadena_minima/3`).
  - **Consultas lógicas y gramática DCG:** operadores lógicos (`no`, `y`, `o`), filtrado del catálogo (`cartas/2`) y traductor de consultas en español (`leer_consulta/2`).
- **`pruebas.pl`**: Suite de 13 pruebas unitarias implementadas con `plunit` que verifican todas las fases del proyecto y sus casos borde.
- **`mazos/mazo_propio.pl`**: Mazo original válido (temática *Caballeros del Zodíaco*) que produce 18 ternas únicas.
- **`DECISIONES.md`**: Registro de decisiones de diseño (ADR `D-001` a `D-006`) redactado por ambos integrantes.
- **`IA.md`**: Declaración transparente del uso de herramientas de inteligencia artificial durante el desarrollo.
- **`README.md`**: Documentación general y guía de ejecución del proyecto.
