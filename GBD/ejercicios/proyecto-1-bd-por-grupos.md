# GBD · Proyecto 1 · Una base de datos entera, por grupos

RA2 (diseño), RA3 (crear las tablas) y RA4 (consultas con `JOIN`). Teoría 2, teoría 3 (apartado 6)
y teoría 4 (apartados 3, 4, 9 y 10).

Cada grupo recibe un caso. Con él hace todo el proceso: el diseño, el script que crea las tablas,
los datos, las consultas que responden a unas preguntas y un documento que lo explica. Después
lo expone en clase.

## Plazos

| Qué | Cuándo |
|---|---|
| Se reparte el caso | Viernes 11 de diciembre, en clase |
| Diseño terminado | Lunes 14 de diciembre, en clase. Ese día no está el profesor: se trabaja en grupo en el aula y, al acabar, se sube `diseno.png` a Moodle |
| Entrega en Moodle | Cuando queráis, **antes del lunes 21 de diciembre a las 23:59**. Una entrega por grupo |
| Exposición en clase | Vuelta de Navidad. La fecha la da el profesor |

## Qué se entrega

Una carpeta comprimida con el nombre del grupo (`grupo-3.zip`) con estos ficheros:

| Fichero | Qué tiene |
|---|---|
| `diseno.png` o `diseno.pdf` | El diagrama de las tablas, con claves primarias y ajenas. DrawDB o papel fotografiado |
| `crear.sql` | Crea la base de datos y las tablas. Se tiene que poder ejecutar entero, sin errores, las veces que haga falta: empieza con `DROP DATABASE IF EXISTS` |
| `datos.sql` | Los `INSERT`. Al final, dos `INSERT` que fallan, comentados, con el error que da MariaDB debajo |
| `consultas.sql` | Cada pregunta como comentario, debajo la consulta, y debajo cuántas filas salen |
| `README.md` o `README.pdf` | El documento: lo que se lee antes de abrir el SQL |

### El documento

1. **El caso**, en tres o cuatro líneas, con vuestras palabras.
2. **El diseño**: el diagrama y, para cada relación, por qué es 1:N o N:M y dónde ha quedado la clave
   ajena. Las decisiones que habéis tomado y el enunciado no decía.
3. **Las restricciones**: cuáles pone el gestor (`NOT NULL`, `UNIQUE`, `CHECK`, claves ajenas) y
   cuáles no puede comprobar y por qué (teoría 4, apartado 4.6).
4. **El diccionario de datos** (teoría 4, apartado 9): una tabla por cada tabla, con columna, tipo,
   si admite nulos, si es clave y qué significa.
5. **Dónde ha guardado MariaDB las tablas**: la salida de `SHOW TABLE STATUS;` y qué motor usan.
6. **Las consultas**: cada pregunta, la consulta, el resultado (copiado o captura) y una frase que
   explique cómo funciona.
7. **Quién ha hecho qué.**

## Lo que tiene que cumplir

- Al menos **4 tablas**, con una relación **1:N** y una **N:M** (con su tabla intermedia).
- Cada tabla con su `PRIMARY KEY`. Todas las claves ajenas declaradas con `FOREIGN KEY`.
- En todo el script, al menos un `NOT NULL`, un `UNIQUE` y dos `CHECK`. Todas las restricciones con
  nombre (`CONSTRAINT ck_socio_cuota CHECK (…)`).
- Datos: los mínimos que pide cada caso. Inventados, pero con sentido: que las consultas den
  resultados que se puedan comprobar a mano.
- Los datos tienen que hacer que **ninguna consulta salga vacía**. Si una pregunta es «los que no
  tienen…», tiene que haber alguno que no tenga.
- Las preguntas del caso y **dos preguntas vuestras**, las dos con `JOIN` y una de ellas con `LEFT JOIN`.

Podéis usar los apuntes, DrawDB, DBeaver y lo que queráis. En la exposición, cualquiera del grupo
tiene que poder explicar cualquier línea de cualquier fichero: el profesor elige quién explica qué.

## Exposición

8 minutos por grupo y 4 de preguntas. Habla todo el grupo:

1. El caso y el diseño, sobre el diagrama.
2. Una tabla del `crear.sql`, línea a línea, y los dos `INSERT` que fallan.
3. Tres consultas: una con `JOIN`, la de `LEFT JOIN` y la que habéis hecho de dos maneras.

## Cómo se evalúa

| Parte | Puntos | Qué se mira |
|---|---|---|
| Diseño | 2 | Las relaciones son las del caso. Las N:M tienen tabla intermedia. Las claves ajenas están en el lado correcto |
| `crear.sql` | 2 | Se ejecuta sin errores en una base vacía. Tipos adecuados. Las restricciones que pide el caso |
| `datos.sql` | 1 | Carga sin errores. Los mínimos del caso. Dos `INSERT` que fallan, con su error |
| Consultas | 3 | Dan lo que se pregunta. Las filas que salen se pueden comprobar con los datos |
| Documento | 2 | Se entiende sin abrir el SQL. Diccionario y `SHOW TABLE STATUS` |

Esa es la nota del grupo. La nota de cada persona sale de la nota del grupo y de lo que sabe
explicar en la exposición.

---

## Las preguntas, en los cinco casos

Las preguntas de cada caso siguen este orden:

| N.º | Qué se practica |
|---|---|
| 1 | `JOIN` de dos tablas con un filtro |
| 2 | `JOIN` de tres o más tablas, pasando por la tabla intermedia |
| 3 | `JOIN` con `GROUP BY` y `COUNT` |
| 4 | `JOIN` con `GROUP BY`, `SUM` o `AVG`, y `HAVING` |
| 5 | `LEFT JOIN`: que salgan todos, también los que tienen 0 |
| 6 | `LEFT JOIN … IS NULL`: los que no tienen ninguno |
| 7 | `JOIN` que repite filas, y `DISTINCT` para que cada uno salga una vez |
| 8 | «El que más»: `ORDER BY … DESC` y `LIMIT 1`. ¿Y si hay empate? |
| 9 | La pregunta 6 otra vez, con `GROUP BY … HAVING COUNT(…) = 0`. ¿Salen las mismas filas? ¿Cuál preferís y por qué? |

---

## Caso 1 · Gimnasio (rockfm)

Un gimnasio quiere guardar sus socios, sus actividades y quién se apunta a qué.

De cada **socio** se guarda el DNI, que no se puede repetir, el nombre, el teléfono, la fecha de
alta y la cuota que paga al mes. Ninguna cuota puede ser 0 ni negativa.

El gimnasio ofrece **actividades**: spinning, pilates, boxeo… De cada una se guarda el nombre, la
sala, el día de la semana, la hora y el número de plazas, que va de 1 a 30. Cada actividad la da un
**monitor**, del que se guarda el nombre y la especialidad. Un monitor puede dar varias actividades.

Los socios se **apuntan** a las actividades que quieren. De cada inscripción se guarda la fecha. Un
socio no se puede apuntar dos veces a la misma actividad.

**Datos mínimos.** 10 socios, 4 monitores, 6 actividades y 20 inscripciones. Al menos un socio sin
ninguna inscripción, una actividad a la que no se ha apuntado nadie, un monitor que no da ninguna
actividad y un socio apuntado a dos actividades del mismo monitor.

1. Las actividades del lunes: hora, nombre, sala y nombre del monitor, por hora.
2. El nombre y el teléfono de los socios apuntados a una actividad que elijáis, buscada por su nombre.
3. Cuántos socios hay apuntados a cada actividad, de más a menos.
4. Cuántos socios tiene en total cada monitor, sumando todas sus actividades. Solo los que tienen
   más de 5.
5. Todos los monitores con el número de actividades que dan. Tienen que salir todos, también los que
   dan 0.
6. Los socios que no están apuntados a ninguna actividad.
7. Los socios apuntados a alguna actividad de un monitor que elijáis, buscado por su nombre. Cada
   socio, una sola vez.
8. La actividad con más socios apuntados. ¿Qué pasa si hay dos empatadas?
9. La 6 con `GROUP BY … HAVING COUNT(…) = 0`, y cuál preferís.

## Caso 2 · Clínica veterinaria (castores)

Una clínica quiere guardar sus clientes, sus mascotas y las consultas.

De cada **cliente** se guarda el DNI, que no se puede repetir, el nombre y el teléfono. Un cliente
puede tener varias **mascotas**. De cada mascota se guarda el nombre, la especie (perro, gato,
conejo, ave u otro: no se admite otra cosa) y la fecha de nacimiento, que puede no saberse.

En la clínica trabajan **veterinarios**, de los que se guarda el nombre y el número de colegiado,
que no se puede repetir.

Cada **consulta** es una mascota atendida por un veterinario en una fecha, con el motivo y el
importe, que no puede ser negativo. Una mascota va muchas veces a consulta, y no siempre con el
mismo veterinario.

**Datos mínimos.** 8 clientes, 12 mascotas, 3 veterinarios y 20 consultas. Al menos una mascota que
no ha ido nunca a consulta, un cliente con tres mascotas o más, un cliente con dos gatos y una
mascota sin fecha de nacimiento.

1. Las mascotas de un cliente que elijáis, buscado por su nombre: nombre, especie y fecha de
   nacimiento.
2. Las consultas de diciembre: fecha, nombre de la mascota, nombre del dueño y nombre del
   veterinario, por fecha.
3. Cuántas consultas ha atendido cada veterinario, de más a menos.
4. Lo que ha pagado en total cada cliente. Solo los que han pagado más de 100 €.
5. Todas las mascotas con el número de veces que han ido a consulta. Tienen que salir todas, también
   las que han ido 0 veces.
6. Las mascotas que no han ido nunca a consulta, con el nombre del dueño.
7. Los clientes que tienen algún gato. Cada cliente, una sola vez.
8. La consulta más cara: fecha, mascota, dueño, veterinario e importe. ¿Y si hay dos con el mismo
   importe?
9. La 6 con `GROUP BY … HAVING COUNT(…) = 0`, y cuál preferís.

## Caso 3 · Festival de música (ggs)

Un festival de tres días quiere guardar los grupos, quién toca en cada uno y la programación.

De cada **grupo** se guarda el nombre, que no se puede repetir, el país y el estilo. Cada grupo
tiene varios **músicos**, de los que se guarda el nombre y el instrumento. Un músico es de un solo
grupo.

El festival tiene varios **escenarios**, cada uno con su nombre y su aforo, que tiene que ser mayor
que 0.

Cada **actuación** es un grupo en un escenario, un día y a una hora, con el caché que cobra, que no
puede ser negativo. Un grupo puede actuar más de una vez. El día tiene que ser uno de los tres del
festival: del 1 al 3 de julio de 2027. Dos grupos no pueden actuar a la vez en el mismo escenario.

**Datos mínimos.** 8 grupos, 20 músicos, 3 escenarios y 12 actuaciones. Al menos un grupo que no
actúa, un grupo que actúa dos veces en el mismo escenario y un escenario con más actuaciones que
los otros.

1. Los músicos de un grupo que elijáis, buscado por el nombre del grupo: nombre e instrumento.
2. La programación del 2 de julio: hora, escenario y grupo, por hora.
3. Cuántos músicos tiene cada grupo, de más a menos.
4. El caché total de cada grupo, sumando todas sus actuaciones. Solo los que cobran más de 5.000 €.
5. Todos los escenarios con su número de actuaciones. Tienen que salir todos, también los que tienen 0.
6. Los grupos que no actúan.
7. Los músicos de los grupos que actúan en un escenario que elijáis, buscado por su nombre. Cada
   músico, una sola vez.
8. La actuación con el caché más alto: grupo, día y escenario. ¿Y si hay dos con el mismo caché?
9. La 6 con `GROUP BY … HAVING COUNT(…) = 0`, y cuál preferís.

## Caso 4 · Academia de cursos en línea (equipoA)

Una academia en línea quiere guardar sus cursos, su alumnado y las notas.

De cada **alumno** se guarda el nombre, el correo, que no se puede repetir, y la fecha de alta. De
cada **profesor**, el nombre y la especialidad.

Cada **curso** tiene título, número de horas, que tiene que ser mayor que 0, y precio, que no puede
ser negativo. Cada curso lo da un profesor, y un profesor puede dar varios.

Un alumno se **matricula** en los cursos que quiere. De cada matrícula se guarda la fecha y la nota
final, de 0 a 10, que se queda vacía mientras el alumno no ha terminado el curso. Un alumno no se
puede matricular dos veces en el mismo curso.

**Datos mínimos.** 10 alumnos, 3 profesores, 6 cursos y 20 matrículas. Al menos un alumno sin
ninguna matrícula, un curso sin alumnos, cinco matrículas sin nota y un alumno con dos cursos sin
terminar.

1. Los cursos de un profesor que elijáis, buscado por su nombre: título, horas y precio.
2. El alumnado de un curso que elijáis, buscado por su título: nombre, fecha de matrícula y nota.
3. Cuántos alumnos hay matriculados en cada curso, de más a menos.
4. La nota media de cada curso. Solo los cursos con media de 5 o más. ¿Cuentan las matrículas sin
   nota en la media?
5. Todos los profesores con el número de alumnos que tienen entre todos sus cursos. Tienen que salir
   todos, también los que tienen 0.
6. Los alumnos que no están matriculados en ningún curso.
7. Los alumnos que tienen algún curso sin terminar, es decir, alguna matrícula sin nota. Cada
   alumno, una sola vez.
8. La nota más alta de la academia: alumno, curso y nota. ¿Y si la sacan dos?
9. La 6 con `GROUP BY … HAVING COUNT(…) = 0`, y cuál preferís.

## Caso 5 · Alquiler de bicicletas (bordalas)

Un servicio de alquiler de bicicletas quiere guardar sus estaciones, sus bicis y los alquileres.

De cada **estación** se guarda el nombre, la dirección y la capacidad, que tiene que ser mayor que 0.
Cada **bicicleta** tiene un código, que no se puede repetir, el tipo (paseo, montaña o eléctrica: no
se admite otra cosa) y el precio por hora, y pertenece a una estación.

De cada **cliente** se guarda el DNI, que no se puede repetir, el nombre y el correo.

Cada **alquiler** es un cliente que se lleva una bici en una fecha, durante unas horas, que van de 1
a 24. Un cliente alquila muchas veces, y la misma bici la alquilan muchos clientes.

**Datos mínimos.** 3 estaciones, 10 bicicletas, 8 clientes y 20 alquileres. Al menos una bici que
no se ha alquilado nunca, un cliente sin alquileres, bicis de los tres tipos y un cliente que ha
alquilado eléctricas más de una vez.

1. Las bicis de una estación que elijáis, buscada por su nombre: código, tipo y precio por hora.
2. Los alquileres de un cliente que elijáis, buscado por su nombre: fecha, código de la bici, tipo y
   estación.
3. Cuántos alquileres ha tenido cada tipo de bici, de más a menos.
4. Lo que ha pagado en total cada cliente: las horas de cada alquiler por el precio por hora de la
   bici. Solo los que han pagado más de 30 €.
5. Todas las estaciones con el número de alquileres de sus bicis. Tienen que salir todas, también las
   que tienen 0.
6. Las bicis que no se han alquilado nunca.
7. Los clientes que han alquilado alguna bici eléctrica. Cada cliente, una sola vez.
8. La bici que más veces se ha alquilado: código, tipo y número de alquileres. ¿Y si hay empate?
9. La 6 con `GROUP BY … HAVING COUNT(…) = 0`, y cuál preferís.
