:- use_module(library(plunit)).
:- consult('mundo_chiquito.pl').

:- dynamic user:mostro/4.
:- dynamic user:conjuro/1.
:- dynamic user:en_mazo/2.
:- dynamic user:en_mano/1.

:- begin_tests(ternas_sin_duplicados).

limpiar_base :-
    user:retractall(mostro(_, _, _, _)),
    user:retractall(conjuro(_)),
    user:retractall(en_mazo(_, _)),
    user:retractall(en_mano(_)).

% Caso 1: Múltiples hechos en_mazo/2 para la misma carta no deben
% generar ternas duplicadas ni puentes repetidos en puentes/3.
test(sin_duplicados_por_en_mazo_repetido, [
    setup(limpiar_base),
    cleanup(limpiar_base)
]) :-
    user:assertz(mostro(uno, 5, luz, 2100)),
    user:assertz(mostro(dos, 7, luz, 2400)),
    user:assertz(mostro(tres, 7, viento, 2500)),
    % 'dos' aparece dos veces en el mazo (caso repetida_en_mazo(dos))
    user:assertz(en_mazo(uno, 1)),
    user:assertz(en_mazo(dos, 2)),
    user:assertz(en_mazo(dos, 1)),
    user:assertz(en_mazo(tres, 1)),
    user:assertz(en_mano(uno)),
    findall([M, P, B], terna(M, P, B), TernasConRepetidos),
    % terna/3 puede producir duplicados por backtracking en en_mazo(dos, _)...
    assertion(length(TernasConRepetidos, 4)),
    % ...pero puentes/3 y mundo_chiquito/0 no deben repetir resultados.
    puentes(uno, tres, Ps),
    assertion(Ps == [dos]),
    with_output_to(string(Salida), mundo_chiquito),
    assertion(Salida == "uno dos tres\nuno dos uno\n").

% Caso 2: B puede tener el mismo nombre que M solo si está en el mazo;
% si M está solo en la mano y no en el mazo, no puede ser B.
test(mismo_nombre_m_y_b_requiere_en_mazo, [
    setup(limpiar_base),
    cleanup(limpiar_base)
]) :-
    user:assertz(mostro(uno, 5, luz, 2100)),
    user:assertz(mostro(dos, 7, luz, 2400)),
    % 'uno' está en mano pero NO en mazo; 'dos' sí está en mazo.
    user:assertz(en_mano(uno)),
    user:assertz(en_mazo(dos, 1)),
    \+ terna(uno, dos, uno),
    findall([M, P, B], terna(M, P, B), Ternas),
    assertion(Ternas == []).

:- end_tests(ternas_sin_duplicados).





:- begin_tests(condiciones_invalidas).

cargar_catalogo_prueba :-
    user:retractall(mostro(_, _, _, _)),
    user:retractall(conjuro(_)),
    user:retractall(en_mazo(_, _)),
    user:retractall(en_mano(_)),
    user:assertz(mostro(madoka, 8, luz, 2500)),
    user:assertz(mostro(homura, 8, oscuridad, 2500)),
    user:assertz(mostro(kyoko, 6, fuego, 2200)),
    user:assertz(mostro(sayaka, 5, agua, 2000)),
    user:assertz(mostro(mami, 7, luz, 2400)).

limpiar_catalogo_prueba :-
    user:retractall(mostro(_, _, _, _)),
    user:retractall(conjuro(_)),
    user:retractall(en_mazo(_, _)),
    user:retractall(en_mano(_)).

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

%  Pruebas de Validación y persistencia (guardar_mazo / cargar_mazo)

:- begin_tests(validacion_y_persistencia).

limpiar_todo :-
    user:retractall(mostro(_, _, _, _)),
    user:retractall(conjuro(_)),
    user:retractall(en_mazo(_, _)),
    user:retractall(en_mano(_)).

% Caso 1: Detección ordenada y sin duplicados de los 8 tipos de errores
test(errores_de_validacion, [
    setup(limpiar_todo),
    cleanup(limpiar_todo)
]) :-
    user:assertz(mostro(bad_niv, 13, luz, 1000)),
    user:assertz(mostro(bad_pod, 4, fuego, 1025)),
    user:assertz(mostro(bad_atr, 4, sombra, 1000)),
    user:assertz(mostro(dup_carta, 3, agua, 900)),
    user:assertz(conjuro(dup_carta)),
    user:assertz(conjuro(hechizo)),
    user:assertz(en_mazo(dup_carta, 0)),
    user:assertz(en_mazo(hechizo, 2)),
    user:assertz(en_mazo(hechizo, 1)),
    user:assertz(en_mazo(fantasma, 2)),
    user:assertz(en_mano(hechizo)),
    user:assertz(en_mano(fantasma)),
    \+ mazo_valido,
    errores_mazo(Es),
    assertion(Es == [
        desconocida(fantasma),
        duplicada(dup_carta),
        mano_no_mostro(hechizo),
        repetida_en_mazo(hechizo),
        atributo_invalido(bad_atr, sombra),
        copias_invalidas(dup_carta, 0),
        nivel_invalido(bad_niv, 13),
        poder_invalido(bad_pod, 1025)
    ]).

% Caso 2: Ida y vuelta de guardar_mazo/1 y cargar_mazo/1 preservando UTF-8
test(ida_y_vuelta_guardar_cargar, [
    setup(limpiar_todo),
    cleanup((limpiar_todo, catch(delete_file('tmp_prueba_mazo.pl'), _, true)))
]) :-
    user:assertz(mostro(madoka, 8, luz, 2500)),
    user:assertz(mostro(homura, 8, oscuridad, 2500)),
    user:assertz(conjuro('semilla_de_aflicción')),
    user:assertz(en_mazo(madoka, 2)),
    user:assertz(en_mazo(homura, 1)),
    user:assertz(en_mazo('semilla_de_aflicción', 1)),
    user:assertz(en_mano(madoka)),
    assertion(mazo_valido),
    guardar_mazo('tmp_prueba_mazo.pl'),
    limpiar_todo,
    cargar_mazo('tmp_prueba_mazo.pl'),
    assertion(mazo_valido),
    assertion(user:mostro(madoka, 8, luz, 2500)),
    assertion(user:conjuro('semilla_de_aflicción')),
    assertion(user:en_mazo(homura, 1)),
    assertion(user:en_mano(madoka)).

:- end_tests(validacion_y_persistencia).


%  Pruebas de Búsqueda en anchura (cadena_minima/3)

:- begin_tests(busqueda_cadena_minima).

setup_grafo :-
    user:retractall(mostro(_, _, _, _)),
    user:assertz(mostro(a, 1, luz,       100)),
    user:assertz(mostro(b, 1, oscuridad, 200)),
    user:assertz(mostro(c, 2, oscuridad, 300)),
    user:assertz(mostro(d, 2, fuego,     400)),
    user:assertz(mostro(islote, 12, divino, 9950)).

cleanup_grafo :-
    user:retractall(mostro(_, _, _, _)).

test(caminos_minimos_y_desconectados, [
    setup(setup_grafo),
    cleanup(cleanup_grafo)
]) :-
    cadena_minima(a, a, C0),
    assertion(C0 == [a]),
    once(cadena_minima(a, d, C3)),
    assertion(C3 == [a, b, c, d]),
    \+ cadena_minima(a, islote, _),
    \+ cadena_minima(inexistente, a, _).

:- end_tests(busqueda_cadena_minima).


%  Pruebas de Gramática DCG y precedencia de operadores

:- begin_tests(consultas_dcg_precedencia).

% Caso 1: Precedencia estricta no > y > o en leer_consulta/2
test(precedencia_operadores_en_dcg) :-
    leer_consulta(
        "cartas con atributo luz o no nivel mayor que 5 y poder menor que 2500",
        Consulta
    ),
    assertion(Consulta == cartas(atributo = luz o (no (nivel > 5) y poder < 2500))).

% Caso 2: Las 5 formas de oración, mayúsculas, espacios extra y tilde en cuántas/cuantas
test(formas_oracion_y_normalizacion) :-
    leer_consulta("  TERNAS   con  Kyubey ", C1),
    assertion(C1 == ternas(kyubey)),
    leer_consulta("Puentes de Madoka a Homura", C2),
    assertion(C2 == puentes(madoka, homura)),
    leer_consulta("cadena de kyubey a walpurgis", C3),
    assertion(C3 == cadena(kyubey, walpurgis)),
    leer_consulta("cuántas cartas con atributo luz o atributo agua", C4),
    assertion(C4 == cuantas(atributo = luz o atributo = agua)),
    leer_consulta("CUANTAS cartas con nivel 7", C5),
    assertion(C5 == cuantas(nivel = 7)),
    \+ leer_consulta("cartas con atributo mayor que luz", _),
    \+ leer_consulta("ternas con kyubey basura", _).

:- end_tests(consultas_dcg_precedencia).
