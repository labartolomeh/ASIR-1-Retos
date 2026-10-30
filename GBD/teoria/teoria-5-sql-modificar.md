# GBD · Teoría 5 · SQL: modificar datos y transacciones

Teoría del RA5 (modificar la información): cómo se meten, cambian y borran filas con `INSERT`,
`UPDATE` y `DELETE`, cómo se agrupan los cambios en transacciones que se hacen enteras o no se hacen,
y qué pasa cuando dos personas cambian los mismos datos a la vez. Resume los apartados 1 y 3 de la
unidad 5 del IOC, *Llenguatge SQL per a la manipulació i definició de les dades. Control de
transaccions i concurrència*, con MariaDB en lugar de MySQL y los ejemplos sobre la base de la liga.

| Apartado | Qué | RA5 | IOC, unidad 5 |
|---|---|---|---|
| [1](#1--herramientas-y-sentencias) | Herramientas y sentencias para modificar datos | a | 1 (págs. 309–310) |
| [2](#2--insert) | `INSERT`, también con el resultado de una consulta | b, c | 1.1 (págs. 310–315) |
| [3](#3--update) | `UPDATE` | b | 1.2 (págs. 315–316) |
| [4](#4--delete) | `DELETE` | b | 1.3 (págs. 316–317) |
| [5](#5--replace-y-otras-extensiones-de-mariadb) | `REPLACE` y otras extensiones de MariaDB | b | 1.4, 1.5 (págs. 317–318) |
| [6](#6--integridad-y-consistencia) | Integridad y consistencia: lo que el gestor protege y lo que no | d | — |
| [7](#7--guiones-de-sentencias) | Guiones de sentencias | e | — |
| [8](#8--transacciones) | Transacciones: `COMMIT`, `ROLLBACK`, `SAVEPOINT` | f, g | 3.1–3.3 (págs. 347–349) |
| [9](#9--concurrencia-y-bloqueos) | Concurrencia: bloqueos y niveles de aislamiento | h | 3.4, 3.5 (págs. 349–352) |

Al final, un [glosario](#glosario) y una [autoevaluación](#autoevaluación) con respuestas.

**Antes:** las consultas están en la [teoría 3](teoria-3-sql-consultas.md); las restricciones y las
acciones `ON DELETE`, en la [teoría 4](teoria-4-sql-diseno-fisico.md), apartados 4.3 y 4.4.

**Para ampliar:** el material del IOC (en catalán, 2011), que tiene el profesor. Lo que ha cambiado
está señalado con ⚠️ y resumido en [lo que ha cambiado desde el IOC](#lo-que-ha-cambiado-desde-el-ioc).

**Para probar los ejemplos**, se parte siempre de la liga recién cargada: `liga.sql` la borra y la
vuelve a crear. Los ejemplos cambian datos; si algo no cuadra, se vuelve a ejecutar.

---

## 1 · Herramientas y sentencias

*IOC, unidad 5, apartado 1 (págs. 309–310). RA5.a.*

Las sentencias que cambian datos son el **DML** (*Data Manipulation Language*):

| Sentencia | Qué hace |
|---|---|
| `INSERT` | Añade filas |
| `UPDATE` | Cambia valores de filas que ya existen |
| `DELETE` | Borra filas |

Y las que deciden **cuándo** esos cambios son definitivos, el **TCL** (*Transaction Control
Language*): `START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVEPOINT` (apartado 8).

Las herramientas gráficas hacen lo mismo por debajo:

| En DBeaver | Qué genera |
|---|---|
| Editar una celda en la pestaña *Datos* de una tabla y pulsar *Guardar* | Un `UPDATE … WHERE clave = …` |
| Botón *Añadir fila* en la pestaña *Datos* | Un `INSERT` |
| Botón *Borrar fila* | Un `DELETE … WHERE clave = …` |
| *Importar datos* desde un CSV | Un `INSERT` por fila del fichero |

Antes de guardar, DBeaver enseña el SQL que va a ejecutar (*Generar SQL*). Para corregir una fila
suelta, la rejilla es cómoda; para corregir catorce, o para que quede constancia de lo que se cambió,
se escribe la sentencia (apartado 7).

**Cuándo es definitivo un cambio.** MariaDB trabaja en modo **autocommit**: cada sentencia que
termina bien se guarda en ese momento y ya no se puede deshacer. Oracle, al revés: los cambios quedan
pendientes hasta que se confirman. Cómo se cambia esto, en el apartado 8.

---

## 2 · `INSERT`

*IOC, unidad 5, apartado 1.1 (págs. 310–315). RA5.b y c.*

### 2.1 Con valores

```sql
INSERT INTO equipo (id_equipo, nombre, ciudad, pabellon)
VALUES (7, 'Alcañiz FS', 'Alcañiz', 'Pabellón Municipal de Alcañiz');

-- Varias filas en una sola sentencia
INSERT INTO equipo (id_equipo, nombre, ciudad) VALUES
  (8, 'Barbastro FS', 'Barbastro'),
  (9, 'Monzón FS', 'Monzón');
```

| Regla | Detalle |
|---|---|
| Se escriben las columnas | Así la sentencia no depende del orden en que se crearon, y se lee qué valor va a cada una |
| Los valores, en el mismo orden que las columnas | El primero va a la primera |
| Una columna que no se nombra | Toma su `DEFAULT`, se numera si es `AUTO_INCREMENT`, o queda a `NULL`. Si es `NOT NULL` y no tiene `DEFAULT`: `ERROR 1364: Field 'x' doesn't have a default value` |
| Sin lista de columnas | Hay que dar **todas**, en el orden de la tabla. Si falta una: `ERROR 1136: Column count doesn't match value count` |
| Texto y fechas entre comillas simples; `NULL` sin comillas | `'Alcañiz'`, `'2026-10-24'`, `NULL` |
| Varias filas a la vez | Es más rápido, y la sentencia es **todo o nada**: si una fila falla, no entra ninguna |

```sql
-- La segunda fila repite un nombre: no entra ninguna de las dos
INSERT INTO equipo (id_equipo, nombre, ciudad) VALUES
  (7, 'Alcañiz FS', 'Alcañiz'),
  (8, 'CD Moncayo', 'Tarazona');
-- ERROR 1062: Duplicate entry 'CD Moncayo' for key 'nombre'. Siguen 6 equipos
```

**El orden de las tablas.** Una fila hija solo entra si su madre ya existe: primero `equipo`, luego
`jugador` y `partido`, al final `gol`. Es el mismo orden que el de creación (teoría 4, §4.7), y es lo
que falla al importar los CSV en otro orden.

### 2.2 Con el resultado de una consulta

RA5.c. En lugar de `VALUES`, un `SELECT` que dé las mismas columnas, en el mismo orden:

```sql
CREATE TABLE goleador (
  id_jugador INT PRIMARY KEY,
  nombre     VARCHAR(80) NOT NULL,
  goles      INT NOT NULL
);

INSERT INTO goleador (id_jugador, nombre, goles)
SELECT j.id_jugador, j.nombre, COUNT(*)
FROM gol g
JOIN jugador j ON j.id_jugador = g.id_jugador
GROUP BY j.id_jugador, j.nombre;          -- 31 filas
```

Frente a `CREATE TABLE … AS SELECT` (teoría 4, §4.8), así la tabla se crea antes, con sus tipos y su
clave primaria. En los dos casos, es una **foto**: si después cambian los goles, `goleador` no se
entera. Sirve para archivar (la clasificación al final de cada jornada), para copias antes de un
cambio arriesgado y para pasar datos de una tabla a otra cuando cambia el diseño.

### 2.3 Cargar ficheros

| Cómo | Qué |
|---|---|
| DBeaver, *Importar datos* | Asistente: elige el CSV, empareja columnas y hace los `INSERT`. Es lo que se usa en clase |
| `LOAD DATA [LOCAL] INFILE 'fichero.csv' INTO TABLE equipo FIELDS TERMINATED BY ',' IGNORE 1 LINES;` | La sentencia de MariaDB para cargar un CSV. Muy rápida, pero el fichero tiene que estar en el servidor, o activar `LOCAL` en el cliente y en el servidor |
| `LOAD XML …` | Lo mismo con un fichero XML (es lo que trae el IOC). Hoy es más habitual JSON o CSV |

---

## 3 · `UPDATE`

*IOC, unidad 5, apartado 1.2 (págs. 315–316). RA5.b.*

```sql
UPDATE tabla
SET columna = valor, columna = valor, …
[WHERE condición];
```

```sql
-- El jugador 8 cambia de dorsal
UPDATE jugador SET dorsal = 21 WHERE id_jugador = 8;

-- El valor nuevo puede calcularse a partir del viejo
UPDATE partido SET goles_local = goles_local + 1 WHERE id_partido = 1;

-- Varias columnas a la vez
UPDATE equipo SET ciudad = 'Ejea', pabellon = 'Pabellón Ejea' WHERE id_equipo = 6;
```

> **Sin `WHERE`, cambia todas las filas.** `UPDATE jugador SET dorsal = 21;` intenta ponerle el 21 a
> los 48 jugadores. Esta vez se salva por el `UNIQUE (id_equipo, dorsal)`, que falla en el segundo
> jugador de cada equipo. Sin esa restricción, habría cambiado los 48. Antes de un `UPDATE`, se
> ejecuta un `SELECT` **con el mismo `WHERE`** y se mira qué filas salen.

**Con una subconsulta.** El valor puede salir de otra consulta. Recalcular los goles de cada partido
a partir de la tabla `gol`:

```sql
UPDATE partido p
SET goles_local = (SELECT COUNT(*)
                   FROM gol g JOIN jugador j ON g.id_jugador = j.id_jugador
                   WHERE g.id_partido = p.id_partido AND j.id_equipo = p.id_local);
-- 0 filas cambiadas: el dato guardado ya cuadraba con los goles
```

DBeaver dice cuántas filas ha cambiado (*Updated Rows*). Un `0` con un `WHERE` que debería encontrar
algo suele ser una condición mal escrita.

**Con varias tablas.** MariaDB y MySQL admiten un `JOIN` en el `UPDATE`, que no es estándar:

```sql
-- A todos los jugadores de equipos de Zaragoza, el nombre en mayúsculas
UPDATE jugador j
JOIN equipo e ON j.id_equipo = e.id_equipo
SET j.nombre = UPPER(j.nombre)
WHERE e.ciudad = 'Zaragoza';                -- 16 filas
```

Si se cambia una clave a la que apuntan otras filas, decide la clave ajena: con `ON UPDATE CASCADE`
cambian las hijas; sin nada, el `UPDATE` falla (`ERROR 1451`).

---

## 4 · `DELETE`

*IOC, unidad 5, apartado 1.3 (págs. 316–317). RA5.b.*

```sql
DELETE FROM tabla [WHERE condición];
```

```sql
DELETE FROM gol WHERE id_gol = 68;                   -- un gol

DELETE FROM goleador
WHERE goles < (SELECT AVG(goles) FROM goleador);     -- los de menos goles que la media: 20 filas
```

> **Sin `WHERE`, borra todas las filas.** `DELETE FROM gol;` deja la tabla vacía. Igual que con
> `UPDATE`: primero el `SELECT` con el mismo `WHERE`.

**Borrar una fila madre.** Lo decide la clave ajena de las hijas (teoría 4, §4.4):

| La clave ajena tiene | `DELETE FROM equipo WHERE id_equipo = 1;` |
|---|---|
| Nada (`RESTRICT`) | Falla: `ERROR 1451: Cannot delete or update a parent row`. Hay que borrar o mover antes sus jugadores |
| `ON DELETE CASCADE` | Borra el equipo **y** sus jugadores, y lo que dependa de ellos |
| `ON DELETE SET NULL` | Borra el equipo y deja a sus jugadores sin equipo |

Por eso se borra en el orden **inverso** al de inserción: primero las hijas.

`DELETE` sin `WHERE` frente a `TRUNCATE TABLE`: en la teoría 4, §5.3.

---

## 5 · `REPLACE` y otras extensiones de MariaDB

*IOC, unidad 5, apartados 1.4 y 1.5 (págs. 317–318).*

No son SQL estándar, pero son útiles al cargar datos que pueden estar repetidos.

| Sentencia | Si la clave ya existe | Si no existe |
|---|---|---|
| `INSERT` | Error 1062 | Inserta |
| `INSERT IGNORE` | Se salta la fila, con un aviso (*warning*), y sigue con las demás | Inserta |
| `INSERT … ON DUPLICATE KEY UPDATE col = …` | **Cambia** la fila que había | Inserta |
| `REPLACE` | **Borra** la fila que había e inserta la nueva | Inserta |

```sql
-- Si el equipo 8 existe, se le cambia el nombre; si no, se crea
INSERT INTO equipo (id_equipo, nombre, ciudad) VALUES (8, 'Barbastro FS', 'Barbastro')
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre);
```

**`REPLACE` es un `DELETE` más un `INSERT`**, no un `UPDATE`. Por eso:

```sql
REPLACE INTO equipo (id_equipo, nombre, ciudad) VALUES (1, 'CD Moncayo', 'Tarazona');
-- ERROR 1451: Cannot delete or update a parent row
```

El equipo 1 tiene jugadores y no se puede borrar. Si la clave ajena tuviera `ON DELETE CASCADE`, el
`REPLACE` **borraría a sus jugadores** sin decir nada. Para cambiar una fila que existe, `UPDATE` o
`ON DUPLICATE KEY UPDATE`.

`INSERT IGNORE` también tiene trampa: se salta **cualquier** error de la fila (un texto demasiado
largo entra recortado; una fila cuya clave ajena no existe se salta), no solo los repetidos. Hay que leer los
avisos: `SHOW WARNINGS;`.

---

## 6 · Integridad y consistencia

*RA5.d.*

| | Qué es | Quién la protege |
|---|---|---|
| **Integridad** | Cada fila, por separado, cumple las reglas: clave única, sin nulos donde no puede, clave ajena que existe, `CHECK` | **El gestor**, con las restricciones de la teoría 4: la fila que no cumple, no entra |
| **Consistencia** | El conjunto de los datos dice cosas que encajan entre sí | En parte el gestor; en parte, **quien escribe los cambios** |

En la liga, cada fila puede ser correcta y el conjunto no: si se anula el gol 68 (de Pau Domínguez,
del visitante, en el partido 15), hay que borrarlo de `gol` **y** restar uno a `goles_visitante` del
partido 15. Ninguna restricción obliga a hacer las dos cosas: es un dato derivado (teoría 2, §1.6).
Si solo se hace una, la base queda incoherente, y ningún error avisa.

Medidas, de menos a más:

| Medida | Qué evita |
|---|---|
| Restricciones en las tablas (teoría 4) | Que entren filas imposibles |
| `SELECT` con el mismo `WHERE` antes de cada `UPDATE` o `DELETE` | Cambiar filas que no se querían cambiar |
| Modo de actualización segura: `SET sql_safe_updates = 1;` | `UPDATE` y `DELETE` sin un `WHERE` por una columna con índice: `ERROR 1175: You are using safe update mode` |
| Copia de la tabla antes de un cambio grande: `CREATE TABLE gol_copia AS SELECT * FROM gol;` | Perderlo todo si sale mal |
| Guiones guardados, no cambios a mano (apartado 7) | Que nadie sepa qué se cambió |
| **Transacciones** (apartado 8) | Que un cambio de varios pasos quede a medias |
| No guardar datos derivados, o recalcularlos con una consulta | Que el dato guardado y el calculado digan cosas distintas |

---

## 7 · Guiones de sentencias

*RA5.e.*

Un **guion** (*script*) es un fichero `.sql` con varias sentencias que hacen juntas una tarea: cargar
datos, corregir errores, pasar de una versión del diseño a otra. Frente a cambiar los datos a mano:

- queda escrito **qué** se cambió y **por qué**;
- se puede **revisar** antes de ejecutarlo, y **repetir** en otra base (la de pruebas, la de otro
  equipo);
- si se mete en una transacción, se hace **entero o nada**.

Un guion de corrección:

```sql
-- correcciones.sql · liga · 2026-10-30
-- El acta del partido 15 tenía un gol de más: el del minuto 40 (id_gol 68) se anula.

USE liga;

-- 1 · Qué se va a tocar
SELECT * FROM gol WHERE id_gol = 68;                       -- Pau Domínguez, minuto 40
SELECT goles_local, goles_visitante FROM partido WHERE id_partido = 15;   -- 6–2

-- 2 · El cambio, entero o nada
START TRANSACTION;
DELETE FROM gol WHERE id_gol = 68;
UPDATE partido SET goles_visitante = goles_visitante - 1 WHERE id_partido = 15;
COMMIT;

-- 3 · Comprobación
SELECT COUNT(*) FROM gol;                                   -- 67
SELECT goles_local, goles_visitante FROM partido WHERE id_partido = 15;   -- 6–1
```

| Buena costumbre | Por qué |
|---|---|
| Comentario arriba: qué hace, sobre qué base, cuándo y por qué | Dentro de un mes nadie se acuerda |
| `USE base` al principio | Que no se ejecute contra otra base |
| Un `SELECT` antes y otro después | Ver qué había y comprobar qué queda |
| Los cambios relacionados, dentro de una transacción | Que no se queden a medias |
| Que se pueda ejecutar dos veces sin estropear nada, si es posible | Si se ejecuta sin querer otra vez. Este no cumple: la segunda vez restaría otro gol |

En DBeaver, el guion entero se ejecuta con **Alt+X**. Si una sentencia falla, DBeaver pregunta si
seguir: en un guion de cambios, se para.

Para tareas que se repiten, el gestor puede guardar el guion dentro de la base: **procedimientos
almacenados** y **disparadores** (*triggers*). Son del Reto 1.

---

## 8 · Transacciones

*IOC, unidad 5, apartados 3.1 a 3.3 (págs. 347–349). RA5.f y g.*

### 8.1 Qué es una transacción

Una **transacción** es un grupo de sentencias que el gestor trata como una sola: o se hacen **todas**
o **ninguna**. El ejemplo de siempre es una transferencia: sacar 100 € de una cuenta y meterlos en
otra. Si el sistema se cae entre los dos pasos, el dinero no puede desaparecer.

Las propiedades **ACID** (teoría 4, §1.2) son lo que garantiza el gestor de una transacción: se hace
entera (atomicidad), deja los datos cumpliendo las reglas (consistencia), no la ven a medias los
demás (aislamiento) y, una vez confirmada, no se pierde (durabilidad).

Solo funcionan con un motor transaccional: **InnoDB**. En una tabla MyISAM, `ROLLBACK` no deshace
nada.

### 8.2 `START TRANSACTION`, `COMMIT` y `ROLLBACK`

| Sentencia | Qué hace |
|---|---|
| `START TRANSACTION;` (o `BEGIN;`) | Empieza una transacción. A partir de aquí, nada es definitivo |
| `COMMIT;` | Confirma: todos los cambios desde el `START` se guardan y los ven los demás |
| `ROLLBACK;` | Deshace todos los cambios desde el `START`, como si no se hubieran hecho |

```sql
START TRANSACTION;
DELETE FROM gol WHERE id_gol = 68;
UPDATE partido SET goles_visitante = goles_visitante - 1 WHERE id_partido = 15;
-- Hasta aquí, solo esta conexión ve los cambios
ROLLBACK;
-- Como si nada: 68 goles, y el partido 15 sigue 6–2
```

| Situación | Qué pasa con la transacción abierta |
|---|---|
| `COMMIT` | Se confirma |
| `ROLLBACK` | Se deshace |
| Se cierra la conexión, o se cae | **Se deshace** |
| Una sentencia DDL (`CREATE`, `ALTER`, `DROP`, `TRUNCATE`) en medio | ⚠️ **Se confirma sola** antes de ejecutarla (*commit implícito*). Un `ROLLBACK` posterior ya no deshace lo anterior |
| Una sentencia falla (por ejemplo, un 1062) | Esa sentencia no se hace; **las anteriores siguen pendientes**. Hay que decidir: `ROLLBACK` o arreglar y `COMMIT` |

**Autocommit.** Por defecto (`@@autocommit = 1`), cada sentencia suelta es una transacción que se
confirma sola. `START TRANSACTION` lo suspende hasta el `COMMIT` o el `ROLLBACK`. Con
`SET autocommit = 0;`, ninguna sentencia es definitiva hasta un `COMMIT`, como en Oracle.

En DBeaver, el botón de la barra de herramientas *Auto-Commit* / *Manual Commit* cambia el modo de
ese editor. En modo manual aparecen los botones *Commit* y *Rollback*, y un contador de sentencias
pendientes. Si se cierra el editor con cambios pendientes, pregunta.

### 8.3 Puntos de guardado: `SAVEPOINT`

RA5.g. Dentro de una transacción se pueden marcar puntos, y deshacer **solo hasta uno de ellos**:

```sql
START TRANSACTION;
DELETE FROM gol WHERE id_gol = 68;
UPDATE partido SET goles_visitante = goles_visitante - 1 WHERE id_partido = 15;
SAVEPOINT gol_anulado;                        -- 67 goles

DELETE FROM gol WHERE id_partido = 14;        -- 64 goles: ¡partido equivocado!
ROLLBACK TO SAVEPOINT gol_anulado;            -- vuelve a 67: se deshace solo lo de después

COMMIT;                                       -- se confirma lo de antes del punto
```

| Sentencia | Qué hace |
|---|---|
| `SAVEPOINT nombre;` | Marca un punto. Si ya había uno con ese nombre, lo sustituye |
| `ROLLBACK TO SAVEPOINT nombre;` | Deshace lo hecho **después** del punto. La transacción sigue abierta |
| `RELEASE SAVEPOINT nombre;` | Quita el punto, sin deshacer ni confirmar nada |
| `ROLLBACK;` | Deshace **toda** la transacción, con puntos o sin ellos |

---

## 9 · Concurrencia y bloqueos

*IOC, unidad 5, apartados 3.4 y 3.5 (págs. 349–352). RA5.h.*

### 9.1 El problema

Varias conexiones trabajan a la vez sobre los mismos datos. Sin control:

- dos personas apuntan el resultado del mismo partido a la vez y una pisa a la otra;
- dos personas reservan el último hueco del pabellón a la vez y las dos creen que lo tienen
  (la **reserva doble**);
- alguien lee un dato que otro está cambiando y que luego deshace.

El gestor lo evita con **bloqueos**: mientras una transacción cambia una fila, la fila queda
bloqueada y las demás **esperan**.

Para probarlo hacen falta **dos conexiones**: dos editores de DBeaver, cada uno con su propia conexión
(opción *Abrir una conexión separada para cada editor*, en la configuración de la conexión) y en modo
*Manual Commit*; o DBeaver y la consola `mariadb`. Se llaman A y B.

### 9.2 Bloqueos de fila

InnoDB bloquea **solo las filas** que toca un `UPDATE` o un `DELETE`, hasta el `COMMIT` o el
`ROLLBACK`.

| Paso | A | B |
|---|---|---|
| 1 | `START TRANSACTION;`<br>`UPDATE partido SET goles_local = 9 WHERE id_partido = 1;` | |
| 2 | | `UPDATE partido SET goles_local = 1 WHERE id_partido = 2;` → **bien, al momento**: es otra fila |
| 3 | | `UPDATE partido SET goles_local = 7 WHERE id_partido = 1;` → **se queda esperando** |
| 4 | `COMMIT;` o `ROLLBACK;` | El `UPDATE` de B se hace en ese momento |

Si A no termina, B espera hasta 50 segundos (`innodb_lock_wait_timeout`) y se rinde:

```text
ERROR 1205: Lock wait timeout exceeded; try restarting transaction
```

Lección práctica: las transacciones, **cortas**. Una transacción abierta mientras alguien se va a
comer deja filas bloqueadas para todos.

**Leer y bloquear: `SELECT … FOR UPDATE`.** Un `SELECT` normal no bloquea ni espera. Para la reserva
doble, hay que leer **y** bloquear a la vez, para que nadie cambie la fila entre que se mira y se
escribe:

```sql
START TRANSACTION;
SELECT libre FROM hueco WHERE id_hueco = 12 FOR UPDATE;   -- bloquea la fila
-- si está libre:
UPDATE hueco SET libre = FALSE, id_equipo = 4 WHERE id_hueco = 12;
COMMIT;
```

Si B hace el mismo `SELECT … FOR UPDATE` mientras tanto, espera a que A termine, y entonces ya ve el
hueco ocupado.

### 9.3 Interbloqueos

Dos transacciones que se esperan **la una a la otra**:

| Paso | A | B |
|---|---|---|
| 1 | Bloquea el partido 4 | |
| 2 | | Bloquea el partido 5 |
| 3 | Pide el partido 5: espera a B | |
| 4 | | Pide el partido 4: espera a A. **Nadie puede seguir** |

InnoDB lo detecta en el acto, deshace una de las dos y deja seguir a la otra:

```text
ERROR 1213: Deadlock found when trying to get lock; try restarting transaction
```

La transacción deshecha hay que repetirla. Se evitan haciendo que todas las transacciones bloqueen
las filas **en el mismo orden**.

### 9.4 Bloqueo de tablas: `LOCK TABLES`

Bloquea tablas enteras, no filas:

| Sentencia | La sesión que bloquea | Las demás |
|---|---|---|
| `LOCK TABLES equipo READ;` | Puede leer `equipo`. No puede escribir en ella | Pueden leer. Si escriben, esperan |
| `LOCK TABLES equipo WRITE;` | Puede leer y escribir | No pueden ni leer: esperan |
| `UNLOCK TABLES;` | Libera todas | |

Mientras tiene tablas bloqueadas, una sesión solo puede usar esas tablas:
`SELECT COUNT(*) FROM jugador;` da `ERROR 1100: Table 'jugador' was not locked with LOCK TABLES`.
Además, `LOCK TABLES` confirma la transacción abierta.

Con InnoDB casi nunca hace falta: los bloqueos de fila de las transacciones son más finos y dejan
trabajar a los demás. `LOCK TABLES` se usa con motores sin transacciones o para operaciones de
mantenimiento.

### 9.5 Niveles de aislamiento

¿Qué ve B de lo que A está haciendo? Lo decide el **nivel de aislamiento**. Hay tres problemas que
se pueden permitir o no:

| Problema | Qué pasa |
|---|---|
| **Lectura sucia** | B lee un cambio de A que todavía no está confirmado, y A después lo deshace: B ha visto un dato que nunca existió |
| **Lectura no repetible** | B lee una fila dos veces dentro de su transacción, A la cambia y confirma entre medias, y B lee dos valores distintos |
| **Fila fantasma** | B cuenta filas dos veces, A inserta una y confirma entre medias, y B cuenta distinto |

| Nivel | Lectura sucia | No repetible | Fantasma |
|---|---|---|---|
| `READ UNCOMMITTED` | Sí | Sí | Sí |
| `READ COMMITTED` | No | Sí | Sí |
| **`REPEATABLE READ`** (el de MariaDB por defecto) | No | No | No en InnoDB, en la práctica |
| `SERIALIZABLE` | No | No | No |

Cuanto más arriba, más rápido y menos fiable; cuanto más abajo, más esperas.

```sql
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;   -- para esta conexión
SELECT @@tx_isolation;                                     -- el nivel actual
```

En la liga, con A cambiando `goles_local` del partido 1 de 4 a 9 sin confirmar:

| B, con el nivel… | Lee |
|---|---|
| `READ UNCOMMITTED` | **9**: una lectura sucia. Si A hace `ROLLBACK`, ese 9 nunca existió |
| `READ COMMITTED` | 4 |

Y con B dentro de una transacción que lee el partido 3 dos veces, mientras A cambia sus goles de 2 a
7 y confirma entre las dos lecturas:

| B, con el nivel… | Primera lectura | Segunda lectura | Después del `COMMIT` de B |
|---|---|---|---|
| `REPEATABLE READ` | 2 | **2**: ve los datos como estaban al empezar | 7 |
| `READ COMMITTED` | 2 | **7**: una lectura no repetible | 7 |

---

## Lo que ha cambiado desde el IOC

| Dice el IOC (2011, MySQL 5) | Hoy, en MariaDB |
|---|---|
| Iniciar una transacción implica un `LOCK TABLES` | No: InnoDB bloquea **filas**, y solo las que se tocan. Al revés, `START TRANSACTION` libera los `LOCK TABLES` que hubiera |
| `LOAD XML` para cargar ficheros | Sigue existiendo, pero lo habitual es CSV: el asistente de DBeaver o `LOAD DATA INFILE` |
| `SERIALIZABLE` protege «aunque no estemos dentro de una transacción» | Fuera de una transacción explícita, cada sentencia es su propia transacción con autocommit: el nivel se aplica a cada una |
| Herramienta: MySQL Workbench | DBeaver: modo *Manual Commit* y botones *Commit* y *Rollback* |

---

## Glosario

| Término | Qué es |
|---|---|
| **DML** | *Data Manipulation Language*: `INSERT`, `UPDATE`, `DELETE` |
| **TCL** | *Transaction Control Language*: `START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVEPOINT` |
| **Guion** (*script*) | Fichero con varias sentencias que hacen juntas una tarea |
| **Consistencia** | Que el conjunto de los datos encaje, no solo cada fila por separado |
| **Transacción** | Grupo de sentencias que se hacen todas o ninguna |
| **Autocommit** | Modo en que cada sentencia se confirma sola al terminar. El de MariaDB por defecto |
| **`COMMIT`** | Confirmar: los cambios de la transacción pasan a ser definitivos y visibles |
| **`ROLLBACK`** | Deshacer los cambios de la transacción |
| **Punto de guardado** (*savepoint*) | Marca dentro de una transacción hasta la que se puede deshacer |
| **Commit implícito** | Confirmación automática que provocan las sentencias DDL y `LOCK TABLES` |
| **Concurrencia** | Varias conexiones trabajando a la vez sobre los mismos datos |
| **Bloqueo** | Reserva que hace una transacción sobre una fila o una tabla para que otras esperen |
| **Interbloqueo** (*deadlock*) | Dos transacciones que se esperan mutuamente. El gestor deshace una |
| **Nivel de aislamiento** | Qué ve una transacción de los cambios de las demás |
| **Lectura sucia** | Leer un cambio que todavía no está confirmado |

---

## Autoevaluación

Sobre la liga recién cargada.

1. ¿Qué pasa con `INSERT INTO equipo VALUES (7, 'Alcañiz FS', 'Alcañiz');`? ¿Y con
   `INSERT INTO equipo (id_equipo, nombre, ciudad) VALUES (7, 'Alcañiz FS', 'Alcañiz');`?
2. Un `INSERT` de tres filas falla en la tercera por un nombre repetido. ¿Cuántas filas han entrado?
3. ¿En qué orden se cargan los CSV de la liga, y por qué?
4. Escribid la sentencia: guardar en una tabla `clasificacion_j5`, ya creada con las columnas
   `id_equipo` y `puntos`, los puntos de cada equipo tras la jornada 5.
5. ¿Qué hace `UPDATE jugador SET posicion = 'ala';`? ¿Qué tendríais que haber hecho antes?
6. Escribid la sentencia: todos los goles del minuto 40 pasan al minuto 39.
7. `DELETE FROM equipo WHERE id_equipo = 3;` da el error 1451. ¿Por qué? ¿Qué habría pasado con
   `ON DELETE CASCADE` en las claves ajenas que apuntan a `equipo`?
8. ¿Por qué `REPLACE INTO equipo (id_equipo, nombre, ciudad) VALUES (1, 'CD Moncayo', 'Tarazona');`
   da el error 1451, si solo se quiere «cambiar» el equipo 1?
9. ¿Qué diferencia hay entre integridad y consistencia? Poned un ejemplo de la liga de datos íntegros
   pero inconsistentes.
10. ¿Por qué el guion de corrección del gol 68 mete el `DELETE` y el `UPDATE` en una transacción?
    ¿Qué podría pasar sin ella?
11. Se ejecuta esto con autocommit activado. ¿Cuántos goles quedan?
    `START TRANSACTION; DELETE FROM gol WHERE id_gol = 68; CREATE TABLE copia (a INT); ROLLBACK;`
12. Dentro de una transacción: `DELETE` del gol 68, `SAVEPOINT p`, `DELETE` de los goles del
    partido 14 (3 goles), `ROLLBACK TO SAVEPOINT p`, `COMMIT`. ¿Cuántos goles quedan?
13. A ha cambiado el partido 1 sin confirmar. B intenta cambiar el partido 1 y el partido 2. ¿Qué pasa
    con cada uno?
14. ¿Qué es un interbloqueo, cómo lo resuelve MariaDB y cómo se evita?
15. ¿Para qué sirve `SELECT … FOR UPDATE`? Explicadlo con una reserva de pabellón.
16. ¿Qué es una lectura sucia? ¿Con qué nivel de aislamiento puede pasar?
17. ¿Qué nivel de aislamiento usa MariaDB por defecto, y qué garantiza dentro de una transacción?

<details>
<summary>Respuestas</summary>

1. La primera falla con el error 1136: sin lista de columnas hay que dar las cuatro, y falta el
   pabellón. La segunda entra, con el pabellón a `NULL`.
2. Ninguna: una sentencia es todo o nada.
3. `equipo`, después `jugador` y `partido`, al final `gol`. Una fila hija solo entra si su madre ya
   existe (integridad referencial).
4. `INSERT INTO clasificacion_j5 (id_equipo, puntos) SELECT …` con la consulta de la clasificación de
   la teoría 3, §7.6, sacando `id_equipo` y `puntos`. Es una foto: no cambia aunque cambien los
   partidos.
5. Pone a los 48 jugadores de ala: no tiene `WHERE`. Antes, un `SELECT` con el `WHERE` que se quería
   (por ejemplo `WHERE id_jugador = 8`) para ver qué filas iba a cambiar; y mejor, dentro de una
   transacción para poder deshacerlo.
6. `UPDATE gol SET minuto = 39 WHERE minuto = 40;` (2 filas).
7. Porque el equipo 3 tiene jugadores y partidos que le apuntan, y la clave ajena no dice nada:
   `RESTRICT`. Con `ON DELETE CASCADE` se habrían borrado el equipo, sus 8 jugadores y sus partidos
   y, si `gol` también tuviera cascada, los goles de esos jugadores y partidos.
8. Porque `REPLACE` borra la fila y la vuelve a insertar, y el equipo 1 no se puede borrar mientras
   tenga jugadores. Para cambiarlo, `UPDATE`.
9. Integridad: cada fila cumple sus reglas. Consistencia: los datos encajan entre sí. Borrar el gol 68
   sin restar el gol en el partido 15: cada fila es correcta, pero el partido dice 6–2 y en `gol` hay
   solo uno del visitante.
10. Para que se hagan las dos o ninguna. Sin transacción, si el `UPDATE` falla o se corta la conexión
    entre las dos, el gol queda borrado y el resultado sin corregir.
11. 67. El `CREATE TABLE` confirma la transacción antes de ejecutarse (commit implícito), y el
    `ROLLBACK` ya no tiene nada que deshacer.
12. 67: el `ROLLBACK TO SAVEPOINT` deshace solo el borrado del partido 14, y el `COMMIT` confirma el
    del gol 68.
13. El partido 2, al momento: es otra fila. El partido 1 espera a que A termine; si A no termina en
    50 segundos, error 1205.
14. Dos transacciones que se esperan mutuamente, cada una con una fila que la otra necesita.
    MariaDB lo detecta, deshace una (error 1213) y deja seguir a la otra. Se evita bloqueando las
    filas siempre en el mismo orden.
15. Para leer una fila y bloquearla a la vez, de modo que nadie la cambie entre la lectura y la
    escritura. A lee el hueco 12 con `FOR UPDATE`, ve que está libre y lo reserva; si B lo lee
    también con `FOR UPDATE`, espera, y cuando A confirma ya lo ve ocupado. Sin `FOR UPDATE`, los
    dos podrían verlo libre y reservarlo.
16. Leer un cambio que otra transacción no ha confirmado, y que puede deshacer. Solo con
    `READ UNCOMMITTED`.
17. `REPEATABLE READ`. Dentro de una transacción, una fila leída dos veces da el mismo valor, aunque
    otra transacción la cambie y confirme entre medias.

</details>
