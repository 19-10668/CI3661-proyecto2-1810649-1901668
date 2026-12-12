## D-001 Comparaciones son sentido
*redactado por:* [Gastón]

- ***Contexto:*** diagmos que escribimos artibuto > luz, esta comparacion no tiene ningun sintido pues no le tenemos un orfen a los atributos
- ***Opciones:*** podiamos darle algun tipo de peso/orden a los atributos para que comparaciones tuvieran algun sentido que nosotros dictaminacemos, o no, y simplemente hacer que dichas comparaciones no se puedan hacer, es decir, que se tomen como un error de forma segura, asi cuanod busquemos en cartas una comparacion sin sentido simplemente decuelva una lista vacia
- ***Desicion:*** elegimos la segunda opcion, hacer errores seguros
- ***Consecuencias:*** no tenemos que inventarnos un sistema arbitrario para los atributos y, ademas de ser un pelin mas de trabajo, tal vez, podria ser una nueva cosa a considerar para mundo chiquito, lo cual seria un error estraño de tratar.

## D-002 duplicados
*redactado por:* [Gastón]

- ***Contexto:*** En mundo_chiquito/0 se deben imprimir todas las jugadas válidas terna(M, P, B) sin repetido y en orden lexicográfico. Si no se hace nada, los duplicados aparecen en terna/3, pues si se tienen cartas repetidas, digamos en_mazo(P, _) y en_mazo(B, _), el backtraking va a impmir la misma terna para P y B
- ***Opciones:*** podiamos filtrar los duplicados manualmente a punta de pura recursion ooooo podiamos recorrer todo con findall/3 y arreglar el tema de los duplicados con sort/2 
- ***Desicion:*** elegimos tirar por salud y recorrer con findall/3 para obtener todas las ternas y aplicarles el sort/2 para eliminar duplicados
- ***Consecuencias:*** comos e dijo arriba, sort ya hace todo el trabajo de filtro, y como igual teniamos que ordenarlas por orden lexicografico, pues matamos dos pajaros de un tiro. (todo esto es si se valido el mazo primero)

## D-003 Detección declarativa de errores de integridad del mazo mediante generación exhaustiva
*redactado por:* [Renata]
- ***Contexto:*** Se requiere determinar si un mazo cargado en memoria es válido (`mazo_valido/0`) y, en caso contrario, reportar todos los errores presentes sin duplicados y en orden estándar (`errores_mazo/1`). Los posibles errores abarcan reglas del catálogo (atributos fuera del dominio permitido, niveles fuera del rango `[1, 12]`, poderes negativos o no múltiplos de 50, nombres duplicados en catálogo) y reglas de composición del mazo y la mano (cartas inexistentes en catálogo, conjuros en la mano, cantidades de copias fuera de `[1, 3]` o entradas repetidas en `en_mazo/2`).

- ***Opciones:***
1. **Validación secuencial imperativa con fallo temprano:** verificar cada regla en cadena usando cortes (`!`) para detenerse en cuanto se encuentra el primer error.
2. **Predicado generador no determinista (`error_mazo/1`) + agregación ordenada (`findall/3` y `sort/2`):** definir una cláusula declarativa independiente por cada tipo de violación de integridad y recolectar todas las soluciones mediante `findall/3`, eliminando duplicados y ordenando con `sort/2`.

- ***Decisión:*** Se eligió la **opción 2**, es decir, implementar cada condición de error como una cláusula independiente del predicado `error_mazo(-Error)`, delegar la recolección y ordenamiento a `errores_mazo(Es) :- findall(E, error_mazo(E), ListaBruta), sort(ListaBruta, Es)` y definir `mazo_valido` simplemente como `errores_mazo([])`.

- ***Consecuencias:***
* **Positivas:**
  * **Separación de responsabilidades:** cada regla de negocio del enunciado corresponde a una cláusula aislada, fácil de leer, depurar y extender sin efectos colaterales entre reglas.
  * **Garantía de completitud y orden:** `findall/3` asegura que un mazo con múltiples fallos simultáneos reporte todos los errores en una sola consulta, mientras que `sort/2` garantiza el orden lexicográfico y la ausencia de repetidos exigidos por la especificación (por ejemplo, cuando una carta aparece duplicada tanto en `mostro/4` como en `conjuro/1`).
  * **Ausencia de cortes rojos:** no se requiere control de flujo imperativo ni cuts; `mazo_valido/0` reutiliza directamente `errores_mazo([])`, manteniendo una única fuente de verdad.
* **Negativas:**
  * Para detectar entradas duplicadas (`duplicada/1` y `repetida_en_mazo/1`), cada cláusula ejecuta un `findall/3` interno por cada instancia encontrada en la base de conocimiento, lo cual realiza trabajo redundante si una misma carta aparece repetida varias veces, aunque `sort/2` al final filtra los términos idénticos y el costo es despreciable dado el tamaño acotado de un mazo (≤ 60 cartas).

## D-004 Control global de nodos visitados en la búsqueda en anchura (`cadena_minima/3`)
*redactado por:* [Gastón y Renata]

- ***Contexto:*** Para encontrar la cadena más corta de mostros compatibles entre dos cartas (`cadena_minima/3`), el grafo de compatibilidad del catálogo presenta numerosos ciclos y caminos convergentes (varias rutas distintas alcanzan el mismo mostro intermedio en la misma profundidad). Un BFS clásico que solo verifica que el siguiente nodo no pertenezca al camino actual (`\+ member(Sig, [Actual | Resto])`) evita ciclos dentro de una misma rama, pero re-expande los mismos nodos desde ramas paralelas.
- ***Opciones:***
  1. **Control local por camino (`member(Sig, CaminoActual)`):** mantener únicamente la cola de caminos parciales y descartar vecinos solo si ya aparecen en el historial de esa rama.
  2. **Control global de visitados (`Visitados` acumulado):** mantener, además de la cola de caminos, una lista global con todos los mostros ya encolados o explorados en niveles anteriores, descartando cualquier transición hacia nodos ya presentes en dicha lista.
- ***Decisión:*** Se eligió la **opción 2**, incorporando el parámetro `Visitados` en `bfs/4` y validando previamente que tanto el origen como el destino pertenezcan a `mostro/4` (con corte verde cuando `X == Y`).
- ***Consecuencias:***
  - **Positivas:**
    - Cada mostro del catálogo se expande como máximo una vez, garantizando complejidad lineal respecto al tamaño del grafo de compatibilidad y terminación inmediata incluso cuando no existe camino entre `X` y `Y`.
    - El primer camino que alcanza el destino tiene longitud mínima garantizada, y el corte verde en el caso base trivial (`X == Y`) evita dejar puntos de elección abiertos en el intérprete.
  - **Negativas:**
    - Se requiere actualizar y concatenar la lista `Visitados` en cada paso de expansión mediante `findall/3` y `append/3`, añadiendo un parámetro extra al predicado auxiliar `bfs/4`.


## D-005 DGC, presedencia correcta, recursion izquierda
*redactado por:* [Gastón]

- ***Contexto:*** si hacemos que la gramatica tenga recursion a la izquierda, morimos, porque el programa se quedaria pegado en un bucle infinito, entonces hay que hacer que la gramatica no tenga recursion izquierda. Ademas, los operadores "o", "y", "no" se les debe dar explisitamente una presedencia 
- ***Opciones:*** podemos crear las expresiones expr_o/1 expr_y/1 expr_no/1 donde reciban la exprsion hecha de una vez con los sinbolos terminales y ni terminales oooo podemos a probechar y eliminar la recursion de la regla escribiendo una regla intermedia que sea la recursiva 
- ***Decisión:*** logicamente, elegimos lasegunda. Si le soy sincero, no hubo mucho que considerar aqui, pues prolog no usa algo como LALR, sino que como ya tenemos el bactracking que hacemos sobre el arbol, y que las DCG se traduzcan de una vez a clausulas, pues es muy directo escribir gramaticas aqui
- ***Consecuencias:*** esto nos permite seguir escribiendo las reglas con las mismas expresiones de simbolos no terinales y terminales, ed decir, sigue siendo super legible, ademas de que eliminamos la recursion izquierda, y de recontrapaso, el arbol que se construye ya muestra la asociatividad/precedencia del "no", el "y" y "o" en ese orden