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



cadena_minima(X, X, [X]).
cadena_minima(X, Y, Camino) :-
    bfs([[X]], Y, Inv), reverse(Inv, Camino).

% este es un copia y pega del bfs que aparece en las laminas de clase :P jejeje... y funciona
bfs([[Fin | Resto] | _], Fin, [Fin | Resto]).
bfs([[Actual | Resto] | Cola], Fin, Camino) :-
    findall([Sig, Actual | Resto],
        ( compatibles(Actual, Sig),
            \+ member(Sig, [Actual | Resto]) ),
        Nuevos),
    append(Cola, Nuevos, Cola2), % al final
    bfs(Cola2, Fin, Camino).





cartas(Cond, L) :-
    findall(Nombre, (
        mostro(Nombre, Nivel, Atributo, Poder),
        cumple(Cond, mostro(Nombre, Nivel, Atributo, Poder))
    ), ListaDesordenada),
    sort(ListaDesordenada, L).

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

% como si fuese una mascara de bits, estoy extrayendo el valor ed cada atributo de un mostro 
mascara(nivel,    mostro(_, Nivel, _, _),    Nivel).
mascara(atributo, mostro(_, _, Atributo, _), Atributo).
mascara(poder,    mostro(_, _, _, Poder),    Poder).

% aqui es la parte donde se asegura de que los operadores se usan asi y no de otra forma
% para no tener que lanzar errores, no esto seguro de si debo usar number o el otro que no me acuerdo como se llama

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
