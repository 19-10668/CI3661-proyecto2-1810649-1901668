%  CI-3661 — Proyecto 2 (Prolog)
%  Mazo propio: Caballeros del Zodíaco (Santuario)

% --- Catálogo 
mostro(seiya,    4, luz,       1800).
mostro(shiryu,   4, agua,      1900).
mostro(hyoga,    5, agua,      2000).
mostro(shun,     4, viento,    1700).
mostro(ikki,     6, fuego,     2400).
mostro(aioria,   8, luz,       2800).
mostro(camus,    8, agua,      2750).
mostro(shaka,   10, divino,    3200).

conjuro(armadura_de_sagitario).
conjuro(athena_exclamation).
conjuro(cadena_nebular).

% --- Composición del mazo
en_mazo(seiya,  2).
en_mazo(shiryu, 2).
en_mazo(hyoga,  2).
en_mazo(shun,   2).
en_mazo(ikki,   2).
en_mazo(aioria, 1).
en_mazo(camus,  1).
en_mazo(shaka,  1).
en_mazo(armadura_de_sagitario, 2).
en_mazo(athena_exclamation,    1).
en_mazo(cadena_nebular,        2).

% --- Cartas en mano 
en_mano(seiya).
en_mano(shiryu).
en_mano(ikki).
