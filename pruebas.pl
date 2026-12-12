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