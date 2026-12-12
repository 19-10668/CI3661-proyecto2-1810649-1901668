:- use_module(library(plunit)).
:- consult('mundo_chiquito.pl').

:- begin_tests(ternas_sin_duplicados).

limpiar_base :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)).

% Caso 1: Múltiples hechos en_mazo/2 para la misma carta no deben
% generar ternas duplicadas ni puentes repetidos en puentes/3.
test(sin_duplicados_por_en_mazo_repetido, [
    setup(limpiar_base),
    cleanup(limpiar_base)
]) :-
    assertz(mostro(uno, 5, luz, 2100)),
    assertz(mostro(dos, 7, luz, 2400)),
    assertz(mostro(tres, 7, viento, 2500)),
    % 'dos' aparece dos veces en el mazo (caso repetida_en_mazo(dos))
    assertz(en_mazo(uno, 1)),
    assertz(en_mazo(dos, 2)),
    assertz(en_mazo(dos, 1)),
    assertz(en_mazo(tres, 1)),
    assertz(en_mano(uno)),
    findall([M, P, B], terna(M, P, B), TernasConRepetidos),
    % terna/3 puede producir duplicados por backtracking en en_mazo(dos, _)...
    assertion(length(TernasConRepetidos, 4)),
    % ...pero puentes/3 y mundo_chiquito/0 no deben repetir resultados.
    puentes(uno, tres, Ps),
    assertion(Ps == [dos]),
    with_output_to(string(Salida), mundo_chiquito),
    Salida == "uno dos dos\nuno dos tres\n".

% Caso 2: B puede tener el mismo nombre que M solo si está en el mazo;
% si M está solo en la mano y no en el mazo, no puede ser B.
test(mismo_nombre_m_y_b_requiere_en_mazo, [
    setup(limpiar_base),
    cleanup(limpiar_base)
]) :-
    assertz(mostro(uno, 5, luz, 2100)),
    assertz(mostro(dos, 7, luz, 2400)),
    % 'uno' está en mano pero NO en mazo; 'dos' sí está en mazo.
    assertz(en_mano(uno)),
    assertz(en_mazo(dos, 1)),
    \+ terna(uno, dos, uno),
    findall([M, P, B], terna(M, P, B), Ternas),
    assertion(Ternas == []).

:- end_tests(ternas_sin_duplicados).





:- begin_tests(condiciones_invalidas).

cargar_catalogo_prueba :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    assertz(mostro(madoka, 8, luz, 2500)),
    assertz(mostro(homura, 8, oscuridad, 2500)),
    assertz(mostro(kyoko, 6, fuego, 2200)),
    assertz(mostro(sayaka, 5, agua, 2000)),
    assertz(mostro(mami, 7, luz, 2400)).

limpiar_catalogo_prueba :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)).

% Caso 1: Comparación numérica sobre atributo no numérico (atributo > luz)
test(comparacion_numerica_en_atributo, [
    setup(cargar_catalogo_prueba),
    cleanup(limpiar_catalogo_prueba)
]) :-
    cartas(atributo > luz, L),
    assertion(L == []).

% Caso 2: Comparación numérica de nivel o poder contra un átomo
test(comparacion_numerica_contra_atomo, [
    setup(cargar_catalogo_prueba),
    cleanup(limpiar_catalogo_prueba)
]) :-
    cartas(nivel < oscuridad, L1),
    assertion(L1 == []),
    cartas(poder >= fuego, L2),
    assertion(L2 == []).

% Caso 3: Valor incompatible con el tipo de la característica en = y \=
test(valor_incompatible_en_igualdad_y_desigualdad, [
    setup(cargar_catalogo_prueba),
    cleanup(limpiar_catalogo_prueba)
]) :-
    cartas(nivel \= fuego, L1),
    assertion(L1 == []),
    cartas(nivel = luz, L2),
    assertion(L2 == []),
    cartas(atributo = 2500, L3),
    assertion(L3 == []),
    cartas(atributo \= 2500, L4),
    assertion(L4 == []).

% Caso 4: Característica inexistente (no es nivel, atributo ni poder)
test(caracteristica_inexistente, [
    setup(cargar_catalogo_prueba),
    cleanup(limpiar_catalogo_prueba)
]) :-
    cartas(defensa = 2000, L1),
    assertion(L1 == []),
    cartas(tipo \= hada, L2),
    assertion(L2 == []).

% Caso 5: Operador de comparación no soportado por el enunciado
test(operador_invalido, [
    setup(cargar_catalogo_prueba),
    cleanup(limpiar_catalogo_prueba)
]) :-
    cartas(nivel == 8, L1),
    assertion(L1 == []),
    cartas(poder =\= 2500, L2),
    assertion(L2 == []).

% Caso 6: Condición compuesta donde una rama es inválida combinada con 'y' / 'o' / 'no'
test(compuesta_con_rama_invalida, [
    setup(cargar_catalogo_prueba),
    cleanup(limpiar_catalogo_prueba)
]) :-
    % Con 'y': falla toda la conjunción -> []
    cartas(nivel = 8 y atributo > luz, L1),
    assertion(L1 == []),
    % Con 'o': la rama inválida falla y sobrevive la válida
    cartas(atributo > luz o nivel = 8, L2),
    assertion(L2 == [homura, madoka]),
    % Con 'no': atributo > luz falla para cada monstruo, así que \+ cumple(...) es cierto para todos
    cartas(no (atributo > luz), L3),
    assertion(L3 == [homura, kyoko, madoka, mami, sayaka]).

:- end_tests(condiciones_invalidas).