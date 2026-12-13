# Declaración del uso de IA

**Autores:** Renata Colon (carnet 1810649) y Gastón García (carnet 1910668)

---

## Cómo usamos Gemini AI durante el proyecto

**Gastón García:** Utilicé Gemini AI para generar las pruebas unitarias correspondientes a las ternas duplicadas y a las consultas con condiciones sin sentido, asegurándome de cubrir casos borde que no habíamos considerado al principio. 

**Renata Colon:** Durante todo el proyecto usé Gemini AI como una guía de estudio y apoyo para entender mejor algunos ejemplos vistos en clase. También me apoyé en la herramienta para mejorar la redacción de las lecturas declarativas, los modos de uso y los archivos de documentación, ya que tanto mi compañero como yo solemos escribir de manera informal.

Además, al igual que Gastón, la usé para armar pruebas unitarias con `plunit` y un mazo de prueba propio que nos permitieran verificar que todo funcionara bien antes de entregar, así como para entender mensajes de error en la consola de SWI-Prolog y organizar un plan de trabajo para repartir las tareas de forma equitativa.

---

### Un ejemplo donde nos ayudó y un error que tuvimos que corregir

**Renata Colon:** Cuando mi compañero adaptó el algoritmo de búsqueda en anchura (BFS) visto en clase para implementar `cadena_minima/3`, al correr las pruebas del profesor nos encontramos con que el programa se quedaba pegado o fallaba cuando el origen y el destino eran el mismo o cuando había varios caminos posibles. Al consultarle a Gemini, nos ayudó a ver que faltaba controlar el caso trivial cuando ambas cartas son iguales y añadir una lista de nodos visitados para evitar ciclos, algo parecido a lo que habíamos hecho en el proyecto anterior.

Sin embargo, al intentar corregir esto, la IA nos propuso cambios en otras partes del archivo que antes funcionaban bien. Tuve que frenar, revisar con calma cómo estaba funcionando el backtracking en Prolog en esa función específica y quedarme únicamente con la idea de la lista de visitados y el caso base, descartando el resto de sus cambios hasta que las pruebas pasaron limpias.

Algo parecido nos ocurrió al correr nuestras propias pruebas con `plunit`: los tests fallaban diciendo que no encontraban cartas en la base de datos. Gemini nos explicó que `plunit` aísla cada bloque de pruebas en su propio módulo, pero en una de las correcciones sugirió prefijos que aún dejaban líneas sin calificar y tuvimos que revisar  las aserciones hasta que todas apuntaran a `user:`, aunque la solución funcionó, al principio costó entenderla.

---

### Un ejemplo donde rechazamos o descartamos una sugerencia

**Renata Colon:** Al inicio, cuando le pedí a Gemini una guía para dividir el proyecto de forma equitativa entre los dos, varias veces se adelantaba dándonos soluciones completas y bastante rebuscadas para partes del código que todavía no habíamos empezado. Descartamos por completo esas sugerencias porque solo necesitábamos organizar el reparto de tareas y queríamos construir el código nosotros mismos paso a paso.

---

### Otras situaciones y aprendizajes

**Renata Colon y Gastón García:** Aprendimos que la IA es muy útil para agilizar la escritura de pruebas unitarias, porque ayuda a pensar en casos que uno normalmente pasa por alto (como consultas con errores de tipo, copias repetidas o el orden en que `sort/2` organiza los errores de validación). Sin embargo, también nos quedó claro que en Prolog, un pequeño cambio en un corte o en el módulo donde se insertan los hechos puede romper otras reglas, así que siempre fue necesario probar todo en consola y verificar que coincidiera con el enunciado.
