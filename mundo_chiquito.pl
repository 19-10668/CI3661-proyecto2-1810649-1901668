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
