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

