% =====================================================================
%  CI-3661 — Proyecto 2 (Prolog) — Septiembre–Diciembre 2026
%  Mundo Chiquito
%  Integrante 1: Gastón García (1910668)
%  Integrante 2: Renata Colón (1810649)
% =====================================================================

:- encoding(utf8).
% Declaración de operadores (requerido para consultas)
:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

% Declaración de predicados dinámicos
:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

% ------------------------------------------------- Núcleo: jugadas de Mundo Chiquito

% coincide(?X, ?Y, -Valor)
% Modos de uso: (+, +, -)
% Lectura declarativa: Valor es 1 si X y Y unifican, o 0 si son distintos.
coincide(X, X, 1).
coincide(X, Y, 0) :- X \= Y.

% compatibles(?A, ?B)
% Modos de uso: (?, ?), (+, +), (+, -), (-, +)
% Lectura declarativa: Los mostros A y B son distintos y comparten exactamente una característica, esta puede ser nivel, atributo o poder.
compatibles(A, B) :-
    mostro(A, NivA, AtrA, PodA),
    mostro(B, NivB, AtrB, PodB),
    A \= B,
    coincide(NivA, NivB, C1),
    coincide(AtrA, AtrB, C2),
    coincide(PodA, PodB, C3),
    1 is C1 + C2 + C3.

% terna(?M, ?P, ?B)
% Modos de uso: (?, ?, ?), (+, +, +), (+, -, +)
% Lectura declarativa: M (en mano), P (en mazo) y B (en mazo) forman una jugada válida de Mundo Chiquito.
terna(M, P, B) :-
    en_mano(M),
    en_mazo(P, _),
    compatibles(M, P),
    en_mazo(B, _),
    compatibles(P, B).

% puentes(+M, +B, -Ps)
% Modos de uso: (+, +, -)
% Lectura declarativa: Ps es la lista ordenada y sin repetidos de los mostros del mazo que sirven de puente entre M y B.
puentes(M, B, Ps) :-
    findall(P, terna(M, P, B), ListaBruta),
    sort(ListaBruta, Ps).

% mundo_chiquito/0
% Modos de uso: ()
% Lectura declarativa: Imprime todas las ternas válidas, sin repetidos y en orden lexicográfico, una por línea.
mundo_chiquito :-
    findall([M, P, B], terna(M, P, B), TernasBrutas),
    sort(TernasBrutas, TernasOrdenadas),
    imprimir_ternas(TernasOrdenadas).

% imprimir_ternas(+ListaTernas)
% Modos de uso: (+)
% Lectura declarativa: Imprime cada terna [M, P, B] de la lista en una línea separada por espacios.
imprimir_ternas([]).
imprimir_ternas([[M, P, B] | Resto]) :-
    format('~w ~w ~w~n', [M, P, B]),
    imprimir_ternas(Resto).

    

% ------------------------------------------------- Validación de mazos

% mazo_valido/0
% Modos de uso: ()
% Lectura declarativa: Tiene éxito si la base de conocimiento actual no presenta ningún error de integridad.
mazo_valido :-
    errores_mazo([]).

% errores_mazo(-Es)
% Modos de uso: (-), (+)
% Lectura declarativa: 'Es' es la lista ordenada y sin duplicados de todos los errores detectados en el catálogo, mazo y mano actuales.
errores_mazo(Es) :-
    findall(E, error_mazo(E), ListaBruta),
    sort(ListaBruta, Es).

% atributo_valido(?Atributo)
% Modos de uso: (+), (-)
% Lectura declarativa: Atributo pertenece al conjunto de los siete atributos permitidos en el juego.
atributo_valido(agua).
atributo_valido(fuego).
atributo_valido(viento).
atributo_valido(tierra).
atributo_valido(luz).
atributo_valido(oscuridad).
atributo_valido(divino).

% existe_en_catalogo(?N)
% Modos de uso: (+), (-)
% Lectura declarativa: N está registrado en el catálogo actual como mostro o como conjuro.
existe_en_catalogo(N) :- mostro(N, _, _, _).
existe_en_catalogo(N) :- conjuro(N).

% error_mazo(-Error)
% Modos de uso: (-), (+)
% Lectura declarativa: Error representa una violación específica de las reglas de integridad del catálogo, mazo o mano actuales.
error_mazo(copias_invalidas(N, K)) :-
    en_mazo(N, K),
    (\+ integer(K) ; K < 1 ; K > 3).
error_mazo(repetida_en_mazo(N)) :-
    en_mazo(N, _),
    findall(1, en_mazo(N, _), L),
    length(L, Cant),
    Cant >= 2.
error_mazo(desconocida(N)) :-
    (en_mazo(N, _) ; en_mano(N)),
    \+ existe_en_catalogo(N).
error_mazo(mano_no_mostro(N)) :-
    en_mano(N),
    conjuro(N).
error_mazo(duplicada(N)) :-
    existe_en_catalogo(N),
    findall(1, existe_en_catalogo(N), L),
    length(L, Cant),
    Cant >= 2.
error_mazo(nivel_invalido(N, V)) :-
    mostro(N, V, _, _),
    (\+ integer(V) ; V < 1 ; V > 12).
error_mazo(poder_invalido(N, V)) :-
    mostro(N, _, _, V),
    (\+ integer(V) ; V < 0 ; V mod 50 =\= 0).
error_mazo(atributo_invalido(N, V)) :-
    mostro(N, _, V, _),
    \+ atributo_valido(V).

% ------------------------------------------------- Entrada / Salida de mazos 

% cargar_mazo(+Archivo)
% Modos de uso: (+)
% Lectura declarativa: Limpia los predicados dinámicos actuales y carga desde Archivo todos los hechos del mazo.
cargar_mazo(Archivo) :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    setup_call_cleanup(
        open(Archivo, read, Flujo, [encoding(utf8)]),
        leer_hechos(Flujo),
        close(Flujo)
    ).

% leer_hechos(+Flujo)
% Modos de uso: (+)
% Lectura declarativa: Lee términos secuencialmente desde Flujo hasta alcanzar end_of_file.
leer_hechos(Flujo) :-
    read(Flujo, Termino),
    procesar_lectura(Termino, Flujo).

% procesar_lectura(+Termino, +Flujo)
% Modos de uso: (+, +)
% Lectura declarativa: Detiene la lectura si Termino es end_of_file; en caso contrario, inserta Termino en la base de conocimientos y continúa leyendo de Flujo.
% Corte verde: la cláusula base es mutuamente excluyente con Termino \== end_of_file; evita backtracking innecesario al alcanzar el final del archivo.
procesar_lectura(end_of_file, _) :- !.
procesar_lectura(Termino, Flujo) :-
    Termino \== end_of_file,
    assertz(Termino),
    leer_hechos(Flujo).

% guardar_mazo(+Archivo)
% Modos de uso: (+)
% Lectura declarativa: Escribe en Archivo todos los hechos dinámicos actuales (catálogo, mazo y mano) terminados en punto.
guardar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, write, Flujo, [encoding(utf8)]),
        escribir_hechos(Flujo),
        close(Flujo)
    ).

% escribir_hechos(+Flujo)
% Modos de uso: (+)
% Lectura declarativa: Imprime en Flujo cada hecho dinámico actual de mostro/4, conjuro/1, en_mazo/2 y en_mano/1, uno por línea terminado en punto.
escribir_hechos(Flujo) :-
    forall(mostro(N, Niv, Atr, Pod), format(Flujo, '~q.~n', [mostro(N, Niv, Atr, Pod)])),
    forall(conjuro(N),               format(Flujo, '~q.~n', [conjuro(N)])),
    forall(en_mazo(N, K),            format(Flujo, '~q.~n', [en_mazo(N, K)])),
    forall(en_mano(N),               format(Flujo, '~q.~n', [en_mano(N)])).


% ------------------------------------------------- Búsqueda en anchura

% cadena_minima(+X, +Y, -Cadena)
% Modos de uso: (+, +, -), (+, +, +)
% Lectura declarativa: Cadena es una lista de mostros del catálogo de longitud minima que comienza en X,
% termina en Y y en la que cada par consecutivo es compatible.
% Corte verde: la cláusula base es mutuamente excluyente con X \== Y en la segunda cláusula; evita generar caminos no minimos en backtracking.

cadena_minima(X, X, [X]) :-
    mostro(X, _, _, _), !.
cadena_minima(X, Y, Camino) :-
    X \== Y,
    mostro(X, _, _, _),
    mostro(Y, _, _, _),
    bfs([[X]], Y, [X], Inv),
    reverse(Inv, Camino).


% bfs(+Cola, +Fin, +Visitados, -Camino)
% Modos de uso: (+, +, +, -)
% Lectura declarativa: Camino es el recorrido mas corto (en orden inverso) desde Cola hasta Fin,
% basado en el BFS de clase con lista de Visitados para evitar explorar nodos repetidos.

bfs([[Fin | Resto] | _], Fin, _, [Fin | Resto]).
bfs([[Actual | Resto] | Cola], Fin, Visitados, Camino) :-
    Actual \== Fin,
    findall([Sig, Actual | Resto],
        ( compatibles(Actual, Sig),
          \+ member(Sig, Visitados) ),
        Nuevos),
    findall(Sig, member([Sig | _], Nuevos), NuevosVisitados),
    append(Visitados, NuevosVisitados, Visitados2),
    append(Cola, Nuevos, Cola2),
    bfs(Cola2, Fin, Visitados2, Camino).

% ------------------------------------------------- Consultas lógicas

% cartas(+Cond, -L)
% Modos de uso: (+, -)
% Lectura declarativa: L es la lista ordenada y sin duplicados de los nombres de mostros del catálogo que satisfacen la condición Cond.
cartas(Cond, L) :-
    findall(Nombre, (
        mostro(Nombre, Nivel, Atributo, Poder),
        cumple(Cond, mostro(Nombre, Nivel, Atributo, Poder))
    ), ListaDesordenada),
    sort(ListaDesordenada, L).



% cumple(+Cond, +Mostro)
% Modos de uso: (+, +)
% Lectura declarativa: El término Mostro satisface la condición lógica o relacional Cond.
% CONDICIONES COMPLEJAS
cumple(no C, Mostro) :-
    \+ cumple(C, Mostro).

cumple(C1 y C2, Mostro) :-
    cumple(C1, Mostro),
    cumple(C2, Mostro).

cumple(C1 o C2, Mostro) :-
    ( cumple(C1, Mostro) ; cumple(C2, Mostro)).

% CONDICIONES SIMPLES
%  Caracteristica | Op | Valor
cumple(Cond, Mostro) :-
    Cond =.. [Op, Caracteristica, Valor],
    member(Op, [=, \=, <, >, =<, >=]),
    mascara(Caracteristica, Mostro, ValMostro),
    comparar(Op, Caracteristica, ValMostro, Valor).

% mascara(+Caracteristica, +Mostro, -Valor)
% Modos de uso: (+, +, -)
% Lectura declarativa: Extrae el Valor correspondiente a Caracteristica dentro de la estructura Mostro.
% como si fuese una mascara de bits, estoy extrayendo el valor ed cada atributo de un mostro 
mascara(nivel,    mostro(_, Nivel, _, _),    Nivel).
mascara(atributo, mostro(_, _, Atributo, _), Atributo).
mascara(poder,    mostro(_, _, _, Poder),    Poder).

% valor_compatible(+Caracteristica, +Valor)
% Modos de uso: (+, +)
% Lectura declarativa: Tiene exito si Valor corresponde al tipo esperado por Caracteristica.
valor_compatible(nivel, V)    :- number(V).
valor_compatible(poder, V)    :- number(V).
valor_compatible(atributo, V) :- atom(V).

% aqui es la parte donde se asegura de que los operadores se usan asi y no de otra forma
% para no tener que lanzar errores

% comparar(+Op, +Caracteristica, +ValMostro, +Valor)
% Modos de uso: (+, +, +, +)
% Lectura declarativa: Evalúa la comparación Op entre ValMostro y Valor verificando compatibilidad de tipos.
comparar(=,  Car, X, Y) :- valor_compatible(Car, Y), X = Y.
comparar(\=, Car, X, Y) :- valor_compatible(Car, Y), X \= Y.

% comparaciones de orden: solo tienen sentido en características numéricas
comparar(<,  Car, X, Y) :-
    member(Car, [nivel, poder]),
    number(X), number(Y),
    X < Y.

comparar(>,  Car, X, Y) :-
    member(Car, [nivel, poder]),
    number(X), number(Y),
    X > Y.

comparar(=<, Car, X, Y) :-
    member(Car, [nivel, poder]),
    number(X), number(Y),
    X =< Y.

comparar(>=, Car, X, Y) :-
    member(Car, [nivel, poder]),
    number(X), number(Y),
    X >= Y.



% ------------------------------------- D G C ------------------------------------

% leer_consulta(+Texto, -Consulta)
% Modos de uso: (+, -)
% Lectura declarativa: Consulta es el término estructurado de Prolog correspondiente a la oración en español Texto.
% Corte verde: la gramática estratificada determina una única derivación válida para cada consulta bien formada; evita buscar alternativas redundantes.
leer_consulta(Texto, Consulta) :-
    string(Texto),
    tokenizar(Texto, Tokens),
    phrase(consulta(Consulta), Tokens), !.

% tokenizar(+Texto, -Tokens)
% Modos de uso: (+, -)
% Lectura declarativa: Normaliza Texto a minúsculas, lo divide por espacios en blanco y convierte cada palabra en número o átomo.
tokenizar(Texto, Tokens) :-
    string_lower(Texto, Minusculas),
    split_string(Minusculas, " \t\r\n", " \t\r\n.,¿?¡!", Partes),
    exclude(=( ""), Partes, PartesNoVacias),
    maplist(normalizar_token, PartesNoVacias, Tokens).

% normalizar_token(+Str, -Token)
% Modos de uso: (+, -)
% Lectura declarativa: Convierte Str en número si representa un valor numérico, o en átomo en caso contrario.
% Corte verde: mutuamente excluyente con \+ number_string(_, Str) en la segunda cláusula.
normalizar_token(Str, Num) :-
    number_string(Num, Str), !.
normalizar_token(Str, Atomo) :-
    \+ number_string(_, Str),
    atom_string(Atomo, Str).


% consulta(-Consulta)//
% Modos de uso: (-)
% Lectura declarativa: Reconoce las cinco formas de oración en español definidas en la especificación.
consulta(ternas(M)) -->
    [ternas, con, M],
    { atom(M) }.

consulta(puentes(M, B)) -->
    [puentes, de, M, a, B],
    { atom(M), atom(B) }.

consulta(cadena(X, Y)) -->
    [cadena, de, X, a, Y],
    { atom(X), atom(Y) }.

consulta(cartas(Cond)) -->
    [cartas, con],
    expr_o(Cond).

consulta(cuantas(Cond)) -->
    [Palabra, cartas, con],
    { member(Palabra, [cuántas, cuantas]) },
    expr_o(Cond).

% --- Precedencia
% Menor precedencia

% expr_o(-Expr)//
% Modos de uso: (-)
% Lectura declarativa: Analiza disyunciones conectadas por 'o' (menor precedencia), asociando a la izquierda.
expr_o(Expr) -->
    expr_y(Izq),
    resto_o(Izq, Expr).

resto_o(Acc, Expr) -->
    [o],
    expr_y(Der),
    resto_o(Acc o Der, Expr).
resto_o(Expr, Expr) -->
    [].

% Precedencia intermedia

% expr_y(-Expr)//
% Modos de uso: (-)
% Lectura declarativa: Analiza conjunciones conectadas por 'y' (precedencia intermedia), asociando a la izquierda.
expr_y(Expr) -->
    expr_no(Izq),
    resto_y(Izq, Expr).

resto_y(Acc, Expr) -->
    [y],
    expr_no(Der),
    resto_y(Acc y Der, Expr).
resto_y(Expr, Expr) -->
    [].

% Mayor precedencia

% expr_no(-Expr)//
% Modos de uso: (-)
% Lectura declarativa: Analiza negaciones prefijas 'no' (mayor precedencia) o condiciones simples.
expr_no(no Expr) -->
    [no],
    expr_no(Expr).
expr_no(Cond) -->
    cond_simple(Cond).

% --- Condiciones simples ---
% cond_simple(-Cond)//
% Modos de uso: (-)
% Lectura declarativa: Traduce una condición simple en español a un término Car Op Val válido según el tipo de característica.
cond_simple(Car > Val) -->
    [Car, mayor, que, Val],
    { caracteristica(Car), number(Val) }.

cond_simple(Car < Val) -->
    [Car, menor, que, Val],
    { caracteristica(Car), number(Val) }.

cond_simple(Car = Val) -->
    [Car, Val],
    { caracteristica(Car), number(Val) }.

cond_simple(atributo = Val) -->
    [atributo, Val],
    { atom(Val) }.

% caracteristica(?Car)
% Modos de uso: (+), (-)
% Lectura declarativa: Tiene éxito si Car es una característica numérica (nivel o poder).
caracteristica(nivel).
caracteristica(poder).
