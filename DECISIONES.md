## D-001 Comparaciones sin sentido en consultas
*Redactado por:* [Gastón]

- ***Contexto:*** Si alguien escribe una condición como `atributo > luz`, la comparación no tiene sentido porque los atributos del juego (luz, fuego, agua, etc.) no tienen un orden numérico ni jerárquico entre sí.
- ***Opciones:***
  1. Inventar un orden o peso arbitrario para los atributos para que esas comparaciones evaluaran a verdadero o falso según nuestro criterio.
  2. Tratar las comparaciones incompatibles como fallos seguros, de modo que al consultar `cartas/2` con una expresión sin sentido simplemente devuelva una lista vacía.
- ***Decisión:*** Elegimos la segunda opción: hacer que las comparaciones entre tipos incompatibles fallen de forma segura sin lanzar errores ni inventar reglas extra.
- ***Consecuencias:*** Nos evitamos introducir un sistema arbitrario que el enunciado no pide y que podría generar comportamientos inesperados al combinar condiciones compuestas con `y`, `o` y `no`.

## D-002 Eliminación de duplicados y ordenamiento en `mundo_chiquito/0`
*Redactado por:* [Gastón]

- ***Contexto:*** En `mundo_chiquito/0` se deben imprimir todas las jugadas válidas `terna(M, P, B)` sin repetidos y en orden lexicográfico. Si un mazo tiene varias entradas `en_mazo/2` para la misma carta o múltiples copias, el backtracking de `terna/3` puede generar la misma jugada más de una vez.
- ***Opciones:***
  1. Filtrar los duplicados manualmente escribiendo predicados recursivos que revisen si cada terna ya apareció antes.
  2. Recolectar todas las soluciones con `findall/3` y aplicar `sort/2` sobre la lista resultante.
- ***Decisión:*** Elegimos recolectar todas las ternas con `findall/3` y pasarlas por `sort/2`.
- ***Consecuencias:*** Como `sort/2` elimina duplicados y ordena los elementos en orden estándar al mismo tiempo, resolvemos ambos requisitos del enunciado de una sola vez con código mucho más limpio y fácil de mantener.

## D-003 Detección declarativa de errores de integridad del mazo mediante generación exhaustiva
*Redactado por:* [Renata]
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
*Redactado por:* [Gastón y Renata]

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


## D-005 Gramática DCG estratificada y eliminación de recursión izquierda
*Redactado por:* [Gastón]

- ***Contexto:*** Al diseñar la DCG para `leer_consulta/2`, una gramática escrita de forma directa con recursión por la izquierda haría que Prolog entrara en un ciclo infinito al analizar expresiones. Además, la gramática debe respetar la precedencia de los operadores lógicos (`no` liga más fuerte que `y`, y `y` más fuerte que `o`).
- ***Opciones:***
  1. Intentar reconocer expresiones compuestas directamente en una sola regla plana y resolver la agrupación después.
  2. Estratificar la gramática en niveles por precedencia (`expr_o`, `expr_y`, `expr_no`) y eliminar la recursión izquierda usando reglas auxiliares recursivas por la derecha con acumulador (`resto_o`, `resto_y`).
- ***Decisión:*** Elegimos la segunda opción. Dado que Prolog analiza las DCG de forma descendente con backtracking, estratificar las reglas y pasar la recursión a la derecha es la manera más natural y directa de evitar bucles infinitos.
- ***Consecuencias:*** La gramática queda muy legible y fácil de seguir, garantiza que el análisis siempre termine y construye directamente el término de Prolog con la asociatividad y precedencia exactas que luego consume `cartas/2`.

## D-006 Clasificación y uso de cortes (`!`) en `mundo_chiquito.pl`
*Redactado por:* [Renata]

- ***Contexto:*** La especificación exige documentar cada corte (`!`) indicando si es verde o rojo y por qué hace falta. Durante el desarrollo de `mundo_chiquito.pl` se introdujeron cortes en cuatro predicados (`procesar_lectura/2`, `cadena_minima/3`, `leer_consulta/2` y `normalizar_token/2`) para controlar el backtracking en casos base y evitar alternativas redundantes.
- ***Opciones:***
  1. **Eliminar todos los cortes:** dejar que Prolog explore todas las cláusulas por backtracking y confiar únicamente en las guardas lógicas (`Termino \== end_of_file`, `X \== Y`, `\+ number_string(_, Str)`).
  2. **Mantener cortes verdes únicamente donde aportan determinismo limpio:** conservar el corte solo cuando las cláusulas siguientes ya son mutuamente excluyentes por guarda explícita, garantizando que el corte no altere el conjunto de soluciones declarativas.
- ***Decisión:*** Elegimos la **opción 2**, asegurando que los cuatro cortes presentes en `mundo_chiquito.pl` sean estrictamente **cortes verdes**:
  1. **`procesar_lectura(end_of_file, _) :- !.`**: la segunda cláusula exige `Termino \== end_of_file`, por lo que ambas ramas son mutuamente excluyentes. El corte evita dejar un punto de elección abierto al terminar de leer el archivo.
  2. **`cadena_minima(X, X, [X]) :- mostro(X, _, _, _), !.`**: la segunda cláusula exige `X \== Y`. El corte evita que, al pedir más soluciones por backtracking para un mismo nodo origen y destino, el BFS busque ciclos de longitud mayor que 1.
  3. **`normalizar_token(Str, Num) :- number_string(Num, Str), !.`**: la segunda cláusula incluye la guarda `\+ number_string(_, Str)`. Ambos casos forman una partición exacta entre cadenas numéricas y no numéricas.
  4. **`leer_consulta(Texto, Consulta) :- ..., phrase(consulta(Consulta), Tokens), !.`**: la gramática estratificada sin recursión izquierda posee una única derivación válida por oración bien formada; el corte elimina el punto de elección residual de `phrase/2` una vez reconocida la consulta.
- ***Consecuencias:***
  - **Positivas:** No existe ningún corte rojo en el programa; si se retiraran los `!`, el significado lógico (las respuestas generadas) no cambiaría, pero gracias a ellos el intérprete libera memoria de pila y no deja *choicepoints* innecesarios (lo cual también evita advertencias en `plunit`).
  - **Negativas:** Requiere mantener explícitas las guardas complementarias en las cláusulas siguientes (`Termino \== end_of_file`, `X \== Y`, `\+ number_string(_, Str)`) para que los cortes no se vuelvan rojos si alguien modifica una cláusula en el futuro.
