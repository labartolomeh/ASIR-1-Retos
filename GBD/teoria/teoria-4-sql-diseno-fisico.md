# GBD · Teoría 4 · SQL: diseño físico

Teoría del RA3 (diseño físico): cómo se convierten las tablas en papel en una base de datos que
existe en MariaDB, con sus tipos, claves y restricciones, y cómo se comprueba y se documenta. Resume
el apartado 2 de la unidad 5 del IOC, *Llenguatge SQL per a la manipulació i definició de les
dades*, con MariaDB en lugar de MySQL y los ejemplos sobre la base de la liga.

| Apartado | Qué | RA3 | IOC, unidad 5 |
|---|---|---|---|
| [1](#1--del-diseño-lógico-al-físico) | Del diseño lógico al físico. Dónde y cómo guarda MariaDB los datos: ficheros y motores | a, g | 2.3 (págs. 321–322) |
| [2](#2--nombres-y-comentarios) | Nombres y comentarios | h | 2.1, 2.2 (págs. 319–321) |
| [3](#3--la-base-de-datos) | Crear, cambiar y borrar la base de datos | b, h | 2.11 (pág. 344) |
| [4](#4--crear-tablas) | Crear tablas: tipos, claves, restricciones, orden | b, c, d, e, h | 2.4 (págs. 322–331) |
| [5](#5--cambiar-y-borrar-tablas) | Cambiar y borrar tablas: `ALTER`, `DROP`, `RENAME`, `TRUNCATE` | h | 2.5, 2.6, 2.9, 2.10 (págs. 331–336, 343–344) |
| [6](#6--índices) | Índices | a, h | 2.7 (págs. 336–339) |
| [7](#7--vistas) | Vistas | h | 2.8 (págs. 339–343) |
| [8](#8--lo-que-el-gestor-sabe-de-sí-mismo) | Lo que el gestor sabe de sí mismo: `SHOW` e `information_schema` | i | 2.12 (págs. 344–346) |
| [9](#9--el-diccionario-de-datos) | El diccionario de datos | i | — |
| [10](#10--comprobar-con-datos-de-prueba) | Comprobar con datos de prueba | f | — |
| [11](#11--asistentes-drawdb-y-dbeaver) | Asistentes: DrawDB y DBeaver | g | — |

Al final, un [glosario](#glosario) y una [autoevaluación](#autoevaluación) con respuestas.

**Antes:** los tipos de datos están en la [teoría 3](teoria-3-sql-consultas.md), apartado 1.3; las
claves, la notación de tablas y las reglas de integridad, en la teoría 2, apartados 2 y 3. Meter,
cambiar y borrar **filas** (`INSERT`, `UPDATE`, `DELETE`) es del RA5: [teoría 5](teoria-5-sql-modificar.md).

**Para ampliar:** el material del IOC (en catalán, 2011), que tiene el profesor. Lo que ha cambiado
desde entonces está señalado con ⚠️ y resumido en
[lo que ha cambiado desde el IOC](#lo-que-ha-cambiado-desde-el-ioc).

---

## 1 · Del diseño lógico al físico

*IOC, unidad 5, apartado 2.3 (págs. 321–322). RA3.a y g.*

| Diseño | Qué decide | Producto | Depende del gestor |
|---|---|---|---|
| Conceptual | Qué hay que guardar | Diagrama E/R | No |
| Lógico | Cómo se organiza en tablas | Tablas en notación de texto: `JUGADOR(id_jugador PK, …)` | No: vale para cualquier gestor relacional |
| **Físico** | Cómo se crea en un gestor concreto | Script `crear.sql` con los `CREATE TABLE`, y la base creada | **Sí**: tipos, motor, sintaxis de MariaDB |

El diseño físico decide lo que el lógico deja abierto: el **tipo** exacto de cada columna, qué
restricciones aplica el gestor y cuáles no, qué **índices** hacen falta, dónde y con qué **motor** se
guardan las tablas. Se hace con el **lenguaje de definición de datos** (DDL: `CREATE`, `ALTER`,
`DROP`) o con **asistentes** que lo escriben por nosotros (DrawDB, DBeaver).

### 1.1 Dónde están los datos

Una base de datos de MariaDB es, en el disco del servidor, **una carpeta**, y cada tabla, **dos
ficheros**:

```text
/var/lib/mysql/                 ← carpeta de datos del servidor (variable datadir)
├── mysql/                      ← base interna: usuarios y permisos
├── liga/                       ← la base de datos liga
│   ├── db.opt                  ← juego de caracteres y colación de la base
│   ├── equipo.frm              ← la definición de la tabla equipo
│   ├── equipo.ibd              ← los datos y los índices de equipo
│   ├── jugador.frm
│   ├── jugador.ibd
│   └── …
├── ibdata1                     ← espacio compartido de InnoDB
└── ib_logfile0                 ← registro de cambios, para recuperarse tras un fallo
```

En Windows, la carpeta suele estar en `C:\Program Files\MariaDB xx\data\`. Se pregunta al gestor con
`SELECT @@datadir;`.

Esos ficheros **no se tocan a mano**: no se copian, ni se borran, ni se abren con un editor. Todo se
hace a través del gestor. Una copia de seguridad se hace con `mariadb-dump` o desde DBeaver, no
copiando la carpeta con el servidor en marcha.

### 1.2 Motores de almacenamiento

El **motor** (*storage engine*) es la parte del gestor que escribe y lee las tablas en el disco.
MariaDB tiene varios, y cada tabla puede usar uno distinto:

| Motor | Transacciones | Claves ajenas | Para qué |
|---|---|---|---|
| **InnoDB** | Sí | Sí | **El de por defecto y el que se usa.** Cumple ACID |
| MyISAM | No | No: las acepta al crear y no las comprueba | El antiguo por defecto. Rápido en lectura; se pierde datos si se va la luz |
| Aria | No | No | Sustituto de MyISAM que resiste caídas. MariaDB lo usa por dentro |
| MEMORY | No | No | Todo en RAM: se vacía al reiniciar. Tablas temporales |
| CSV | No | No | Cada tabla es un fichero CSV |

`SHOW ENGINES;` lista los que hay. Se elige al crear la tabla: `CREATE TABLE … (…) ENGINE = InnoDB;`.
Sin decir nada, InnoDB.

InnoDB es **transaccional**: cumple las propiedades **ACID**.

| Propiedad | Qué garantiza |
|---|---|
| **A**tomicidad | Un grupo de cambios se hace entero o no se hace nada |
| **C**onsistencia | Después de cada cambio se siguen cumpliendo las restricciones |
| A**i**slamiento | Dos usuarios a la vez no ven los cambios a medias del otro |
| **D**urabilidad | Lo confirmado no se pierde, aunque se vaya la luz justo después |

---

## 2 · Nombres y comentarios

*IOC, unidad 5, apartados 2.1 y 2.2 (págs. 319–321).*

### 2.1 Nombres

| Regla | Detalle |
|---|---|
| Únicos en su ámbito | Dos tablas de la misma base no se pueden llamar igual; dos columnas de la misma tabla, tampoco. En tablas distintas, sí: `jugador.nombre` y `equipo.nombre` |
| Hasta 64 caracteres | |
| Mayúsculas | En Linux, `Equipo` y `equipo` son **tablas distintas** (son ficheros distintos). En Windows, no. Las columnas, siempre iguales |
| Caracteres raros | Con espacios, tildes o guiones, o si es una palabra reservada (`order`, `year`), entre comillas invertidas: `` `año` ``. Funciona, pero hay que escribirlas siempre |

Criterios para el reto:

| Criterio | Así | No así |
|---|---|---|
| Minúsculas, sin tildes ni espacios, con guion bajo | `fecha_nacimiento` | `Fecha Nacimiento`, `fechaNacimiento` |
| La tabla, en singular: cada fila es **un** jugador | `jugador` | `jugadores` |
| La clave primaria, `id_` + tabla | `id_jugador` | `id`, `codigo` |
| La clave ajena, **igual** que la clave a la que apunta | `jugador.id_equipo` → `equipo.id_equipo` | `jugador.equipo`, `jugador.cod_eq` |
| Si hay dos claves ajenas a la misma tabla, el nombre dice el papel | `id_local`, `id_visitante` | `id_equipo1`, `id_equipo2` |
| La unidad, en el nombre | `ram_gb`, `precio_eur` | `ram`, `precio` |
| Nada de palabras reservadas | `anio`, `pedido` | `year`, `order` |

### 2.2 Comentarios

En un script hay tres formas:

```sql
-- hasta el final de la línea (dos guiones Y un espacio)
#  hasta el final de la línea (solo MariaDB y MySQL)
/* varias
   líneas */
```

Esos comentarios se quedan en el fichero. Para que queden **guardados en la base**, junto a la
columna o la tabla, se usa `COMMENT`:

```sql
CREATE TABLE gol (
  …
  minuto  TINYINT UNSIGNED NOT NULL COMMENT 'De 1 a 40',
  …
) COMMENT = 'Cada gol marcado: quién, en qué partido y en qué minuto';
```

Se ven con `SHOW FULL COLUMNS FROM gol;` y en DBeaver. Son la base del
[diccionario de datos](#9--el-diccionario-de-datos).

---

## 3 · La base de datos

*IOC, unidad 5, apartado 2.11 (pág. 344).*

```sql
CREATE DATABASE liga CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE liga;
```

| Parte | Qué |
|---|---|
| `CREATE DATABASE liga` | Crea la base vacía: la carpeta `liga/`. `CREATE SCHEMA` es lo mismo |
| `IF NOT EXISTS` | `CREATE DATABASE IF NOT EXISTS liga`: si ya existe, no da error ni hace nada |
| `CHARACTER SET utf8mb4` | Cómo se guardan los caracteres. `utf8mb4` admite tildes, eñes y emojis. ⚠️ El `utf8` a secas de MySQL y MariaDB es incompleto: no se usa |
| `COLLATE utf8mb4_spanish_ci` | Cómo se ordena y compara el texto. `spanish`: la ñ va tras la n. `ci`: no distingue mayúsculas ni tildes |
| `USE liga` | Las sentencias siguientes van contra `liga`. En DBeaver se elige arriba, en la barra del editor |

Cada tabla hereda el juego de caracteres y la colación de la base, salvo que diga otra cosa.

| Sentencia | Qué |
|---|---|
| `SHOW DATABASES;` | Lista las bases del servidor |
| `SHOW CREATE DATABASE liga;` | Con qué juego de caracteres y colación se creó |
| `ALTER DATABASE liga COLLATE utf8mb4_unicode_ci;` | Cambia los valores por defecto. Las tablas ya creadas no cambian |
| `DROP DATABASE liga;` | **Borra la base entera**, con todas sus tablas y datos, sin preguntar. `IF EXISTS` evita el error si no existe |

Un script que se puede ejecutar muchas veces empieza así: `DROP DATABASE IF EXISTS liga;` y
`CREATE DATABASE liga …`. Es lo que hace `liga.sql`. Es cómodo para practicar y peligroso si la base
tiene datos que no están en el script.

---

## 4 · Crear tablas

*IOC, unidad 5, apartado 2.4 (págs. 322–331). RA3.b, c, d, e y h.*

### 4.1 La sentencia

```sql
CREATE TABLE [IF NOT EXISTS] nombre_tabla (
  columna  TIPO  [restricciones de la columna],
  columna  TIPO  [restricciones de la columna],
  …
  [restricciones de la tabla]
) [ENGINE = InnoDB] [COMMENT = 'texto'];
```

Obligatorio: el nombre de la tabla y, de cada columna, nombre y tipo. Todo lo demás es opcional.
Las restricciones van de dos maneras:

| Dónde | Cuándo | Ejemplo |
|---|---|---|
| **En la columna**, detrás del tipo | Afecta a una sola columna | `nombre VARCHAR(50) NOT NULL UNIQUE` |
| **En la tabla**, detrás de todas las columnas | Afecta a varias columnas, o se le quiere poner nombre | `CONSTRAINT uk_jugador_dorsal UNIQUE (id_equipo, dorsal)` |

### 4.2 El tipo de cada columna

RA3.c. La lista de tipos está en la teoría 3, apartado 1.3. Cómo elegir:

| Si la columna… | Tipo | Ejemplo |
|---|---|---|
| Es un identificador | `INT` | `id_jugador` |
| Es un número pequeño que no puede ser negativo | `TINYINT UNSIGNED` (0 a 255) o `SMALLINT UNSIGNED` (0 a 65.535) | `dorsal`, `minuto`, `goles_local` |
| Es dinero | `DECIMAL(t, d)`, nunca `FLOAT` | `precio_eur DECIMAL(7,2)` |
| Es texto de longitud variable | `VARCHAR(n)`, con *n* algo mayor que el valor más largo previsible | `nombre VARCHAR(80)` |
| Es texto largo, sin límite claro | `TEXT` | `observaciones` |
| Parece un número pero no se calcula | `VARCHAR`: los ceros a la izquierda se pierden en un número | Código postal, teléfono, DNI |
| Es una fecha | `DATE`; con hora, `DATETIME` | `fecha_nacimiento` |
| Es sí o no | `BOOLEAN` | `lesionado` |
| Tiene pocos valores fijos | `VARCHAR` con un `CHECK … IN (…)`, o una tabla aparte. `ENUM` funciona, pero cambiar la lista obliga a cambiar la tabla | `posicion` |

Una clave ajena tiene que tener **el mismo tipo** que la clave a la que apunta. Si `equipo.id_equipo`
es `INT`, `jugador.id_equipo` es `INT`, no `SMALLINT` ni `VARCHAR`: si no, la tabla no se crea.

### 4.3 Las restricciones

RA3.d y e. Cada restricción es una regla que **el gestor comprueba en cada cambio**: la fila que no la
cumple, no entra.

| Restricción | Qué impide | En la columna | En la tabla |
|---|---|---|---|
| `PRIMARY KEY` | Repetir la clave o dejarla vacía (integridad de entidad). Solo una por tabla | `id_jugador INT PRIMARY KEY` | `PRIMARY KEY (a, b)`: obligatorio si es de dos columnas |
| `NOT NULL` | Dejar la columna vacía | `nombre VARCHAR(80) NOT NULL` | — |
| `UNIQUE` | Repetir el valor. Admite varios `NULL` | `nombre VARCHAR(50) UNIQUE` | `UNIQUE (id_equipo, dorsal)`: la **pareja** no se repite |
| `CHECK (condición)` | Valores que no cumplen la condición (integridad de dominio) | `minuto TINYINT CHECK (minuto BETWEEN 1 AND 40)` | `CHECK (id_local <> id_visitante)`: si compara dos columnas |
| `FOREIGN KEY … REFERENCES` | Apuntar a una fila que no existe (integridad referencial) | — | `FOREIGN KEY (id_equipo) REFERENCES equipo (id_equipo)` |
| `DEFAULT valor` | No es una restricción: el valor que se pone si no se da otro | `goles_local TINYINT NOT NULL DEFAULT 0` | — |
| `AUTO_INCREMENT` | Tampoco: el gestor numera solo, 1, 2, 3… Una por tabla, en la clave | `id_gol INT AUTO_INCREMENT PRIMARY KEY` | — |

Las columnas de la clave primaria ya son `NOT NULL` y únicas: no hace falta decirlo.

**Nombres de las restricciones.** `CONSTRAINT nombre` delante de la restricción le pone nombre. Si
no, el gestor se lo inventa (`jugador_ibfk_1`). Con nombre, los errores dicen qué regla se ha
incumplido, y quitarla después es más fácil:

```text
ERROR 4025: CONSTRAINT `ck_gol_minuto` failed for `liga`.`gol`
```

Una costumbre: `pk_`, `uk_`, `ck_`, `fk_` + tabla + lo que comprueba.

⚠️ El IOC dice que MySQL acepta `CHECK` pero no lo comprueba. Era así hasta 2018-2019. MariaDB los
comprueba desde la versión 10.2 y MySQL desde la 8.0.16.

### 4.4 Claves ajenas: qué pasa al borrar o cambiar la madre

Si se borra un equipo que tiene jugadores, ¿qué pasa con los jugadores? Se decide al crear la clave
ajena, con `ON DELETE` (al borrar la fila madre) y `ON UPDATE` (al cambiar su clave):

| Acción | Qué hace con las filas hijas | En la liga |
|---|---|---|
| `RESTRICT` o `NO ACTION` | **Impide** borrar o cambiar la madre mientras tenga hijas. Es lo que pasa si no se dice nada | No se puede borrar un equipo con jugadores |
| `CASCADE` | Borra las hijas con la madre, o les cambia la clave | Se borra un partido y se borran sus goles |
| `SET NULL` | Deja la clave ajena de las hijas a `NULL`. Tiene que admitir nulos | Se borra el equipo y el jugador se queda sin equipo |
| `SET DEFAULT` | ⚠️ MariaDB lo acepta al crear la tabla, pero InnoDB no lo aplica: actúa como `RESTRICT` | — |

```sql
CONSTRAINT fk_gol_partido FOREIGN KEY (id_partido) REFERENCES partido (id_partido)
  ON DELETE CASCADE
```

`ON DELETE CASCADE` es cómodo y peligroso: un `DELETE` de una fila puede borrar cientos en otras
tablas sin avisar. Tiene sentido cuando las hijas no significan nada sin la madre (los goles de un
partido, las líneas de un pedido). No lo tiene cuando las hijas tienen vida propia: borrar un equipo
no debería borrar a sus jugadores. `ON UPDATE CASCADE` es más inofensivo y se usa más.

⚠️ El IOC dice que hay que crear a mano un índice sobre la clave ajena para que funcione. InnoDB lo
crea solo si no lo hay.

### 4.5 La liga, entera

El `liga.sql` de clase, con las restricciones que el diseño pedía y el primero no tenía: posiciones
válidas, dorsales del 1 al 99, minutos del 1 al 40, un equipo no juega contra sí mismo, y los goles
se borran con su partido.

```sql
DROP DATABASE IF EXISTS liga;
CREATE DATABASE liga CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE liga;

CREATE TABLE equipo (
  id_equipo  INT          PRIMARY KEY,
  nombre     VARCHAR(50)  NOT NULL UNIQUE,
  ciudad     VARCHAR(50)  NOT NULL,
  pabellon   VARCHAR(80)  COMMENT 'Puede faltar: equipo sin pabellón propio'
) COMMENT = 'Equipos de la liga';

CREATE TABLE jugador (
  id_jugador        INT          PRIMARY KEY,
  nombre            VARCHAR(80)  NOT NULL,
  posicion          VARCHAR(10)  NOT NULL,
  dorsal            TINYINT UNSIGNED NOT NULL,
  fecha_nacimiento  DATE         NOT NULL,
  id_equipo         INT          NOT NULL,
  CONSTRAINT uk_jugador_dorsal   UNIQUE (id_equipo, dorsal),
  CONSTRAINT ck_jugador_posicion CHECK (posicion IN ('portero', 'cierre', 'ala', 'pívot')),
  CONSTRAINT ck_jugador_dorsal   CHECK (dorsal BETWEEN 1 AND 99),
  CONSTRAINT fk_jugador_equipo   FOREIGN KEY (id_equipo) REFERENCES equipo (id_equipo)
);

CREATE TABLE partido (
  id_partido       INT     PRIMARY KEY,
  jornada          TINYINT UNSIGNED NOT NULL,
  fecha            DATE    NOT NULL,
  id_local         INT     NOT NULL,
  id_visitante     INT     NOT NULL,
  goles_local      TINYINT UNSIGNED NOT NULL DEFAULT 0,
  goles_visitante  TINYINT UNSIGNED NOT NULL DEFAULT 0,
  CONSTRAINT ck_partido_rivales   CHECK (id_local <> id_visitante),
  CONSTRAINT fk_partido_local     FOREIGN KEY (id_local)     REFERENCES equipo (id_equipo),
  CONSTRAINT fk_partido_visitante FOREIGN KEY (id_visitante) REFERENCES equipo (id_equipo)
);

CREATE TABLE gol (
  id_gol      INT     PRIMARY KEY,
  id_partido  INT     NOT NULL,
  id_jugador  INT     NOT NULL,
  minuto      TINYINT UNSIGNED NOT NULL COMMENT 'De 1 a 40',
  CONSTRAINT ck_gol_minuto  CHECK (minuto BETWEEN 1 AND 40),
  CONSTRAINT fk_gol_partido FOREIGN KEY (id_partido) REFERENCES partido (id_partido)
    ON DELETE CASCADE,
  CONSTRAINT fk_gol_jugador FOREIGN KEY (id_jugador) REFERENCES jugador (id_jugador)
);
```

Con los `INSERT` de `liga.sql`, carga los 6 equipos, 48 jugadores, 15 partidos y 68 goles sin
ningún error: el modelo y los datos cuadran.

Del papel al SQL:

| En papel (teoría 2, §2.3) | En SQL |
|---|---|
| `PK` | `PRIMARY KEY` |
| Columna sin `?` | `NOT NULL` |
| Columna con `?` | Nada: admite nulos por defecto |
| `UK` | `UNIQUE` |
| `UK(a, b)` | `UNIQUE (a, b)`, en la tabla |
| `FK → TABLA` | `FOREIGN KEY (col) REFERENCES tabla (col)`, en la tabla |
| Una restricción de la lista «lo que el diagrama no puede decir» | Un `CHECK`, si es de la propia fila |

### 4.6 Lo que el gestor no puede comprobar

Un `CHECK` solo ve **la fila que se está escribiendo**. No puede mirar otras filas ni otras tablas:

| Regla de la liga | ¿`CHECK`? | Por qué |
|---|---|---|
| El minuto está entre 1 y 40 | Sí | Es un valor de la fila |
| Un equipo no juega contra sí mismo | Sí | Son dos columnas de la misma fila |
| Un gol lo marca un jugador de uno de los dos equipos del partido | **No** | Hay que mirar `jugador` y `partido` |
| Un equipo no juega dos partidos en la misma jornada | **No** | Hay que mirar otras filas de `partido` |
| Los goles guardados en `partido` cuadran con las filas de `gol` | **No** | Es un dato derivado (teoría 2, §1.6) |

Esas reglas se apuntan en la documentación y se comprueban con consultas, o con **disparadores**
(*triggers*: código que el gestor ejecuta solo al insertar o cambiar), que son del Reto 1. Es la
lista E5 del encargo: «dónde se garantizaría cada una».

### 4.7 El orden importa

Una clave ajena solo puede apuntar a una tabla **que ya existe**. Primero las tablas madre, que no
apuntan a nadie, y después las que apuntan a ellas:

```mermaid
flowchart LR
  E[1 · equipo] --> J[2 · jugador]
  E --> P[3 · partido]
  J --> G[4 · gol]
  P --> G
```

Si no, error 150:

```text
ERROR 1005: Can't create table `liga`.`gol` (errno: 150 "Foreign key constraint is incorrectly formed")
```

El mensaje es el mismo para tres causas: la tabla madre no existe todavía, la columna no es del
mismo tipo que la clave, o la columna a la que apunta no es clave ni única.

**Referencias circulares.** Si cada equipo tiene un capitán (`equipo.id_capitan → jugador`) y cada
jugador un equipo (`jugador.id_equipo → equipo`), ninguna de las dos tablas se puede crear la
primera. Se crea `equipo` sin esa clave ajena, después `jugador`, y al final se añade con
`ALTER TABLE` (apartado 5). Con las relaciones reflexivas pasa algo parecido al cargar datos: el
jefe tiene que estar antes que el empleado.

Para **borrar** tablas, el orden es el inverso: primero `gol`, al final `equipo`.

### 4.8 Crear una tabla a partir de una consulta

```sql
CREATE TABLE goleadores AS
SELECT id_jugador, COUNT(*) AS goles FROM gol GROUP BY id_jugador;   -- 31 filas
```

Crea la tabla con las columnas y los datos de la consulta, en ese momento. No copia claves ni
restricciones: hay que añadirlas. Si los goles cambian después, `goleadores` no se entera. Sirve para
copias rápidas y pruebas; para ver siempre los datos al día, una [vista](#7--vistas).

---

## 5 · Cambiar y borrar tablas

*IOC, unidad 5, apartados 2.5, 2.6, 2.9 y 2.10 (págs. 331–336 y 343–344).*

### 5.1 `ALTER TABLE`

Cambia una tabla que ya existe, con sus datos dentro.

| Qué | Sentencia |
|---|---|
| Añadir una columna | `ALTER TABLE equipo ADD COLUMN fundacion YEAR;` (al final; o `AFTER ciudad`, `FIRST`) |
| Quitar una columna, con sus datos | `ALTER TABLE equipo DROP COLUMN fundacion;` |
| Cambiar el tipo o las restricciones | `ALTER TABLE equipo MODIFY ciudad VARCHAR(80) NOT NULL;` (se escribe la definición entera) |
| Cambiar el nombre de una columna | `ALTER TABLE equipo RENAME COLUMN pabellon TO pabellon_local;` |
| Las dos cosas a la vez | `ALTER TABLE equipo CHANGE pabellon pabellon_local VARCHAR(100);` |
| Poner o quitar un valor por defecto | `ALTER TABLE partido ALTER COLUMN jornada SET DEFAULT 1;` (o `DROP DEFAULT`) |
| Añadir una restricción | `ALTER TABLE gol ADD CONSTRAINT ck_gol_minuto CHECK (minuto BETWEEN 1 AND 40);` |
| Añadir una clave ajena | `ALTER TABLE equipo ADD CONSTRAINT fk_equipo_capitan FOREIGN KEY (id_capitan) REFERENCES jugador (id_jugador);` |
| Quitar una restricción | `ALTER TABLE partido DROP CONSTRAINT ck_partido_rivales;` |
| Quitar una clave ajena | `ALTER TABLE gol DROP FOREIGN KEY fk_gol_jugador;` |
| Varias a la vez | Separadas por comas en el mismo `ALTER TABLE` |

**Con datos dentro, el gestor comprueba que el cambio cabe:**

| Cambio | Si hay datos que no cumplen |
|---|---|
| Añadir un `CHECK` | `ALTER TABLE gol ADD CHECK (minuto BETWEEN 1 AND 39)` falla: hay goles en el minuto 40 |
| Poner `NOT NULL` | Falla si hay nulos |
| Acortar un `VARCHAR` | `ERROR 1265: Data truncated for column …` si algún valor no cabe |
| Añadir una clave ajena | Falla si alguna fila apunta a algo que no existe |

`ALTER IGNORE TABLE …` fuerza el cambio y **estropea los datos** para que quepan: recorta los textos,
cambia los nulos por vacíos. Sigue existiendo en MariaDB (en MySQL ya no). Casi nunca es lo que se
quiere: mejor arreglar los datos primero.

### 5.2 `DROP TABLE`

```sql
DROP TABLE [IF EXISTS] gol;
```

Borra la tabla, su definición y todos sus datos. No hay papelera. Si otra tabla le apunta con una
clave ajena, falla: hay que borrar antes las hijas, en el orden inverso al de creación.

### 5.3 `RENAME TABLE` y `TRUNCATE TABLE`

| Sentencia | Qué |
|---|---|
| `RENAME TABLE goleadores TO tabla_goleadores;` | Cambia el nombre de la tabla. Las claves ajenas que le apuntan se actualizan solas |
| `TRUNCATE TABLE gol;` | Vacía la tabla: se queda la estructura, sin filas |

`TRUNCATE` frente a `DELETE FROM gol` (sin `WHERE`):

| | `DELETE FROM gol;` | `TRUNCATE TABLE gol;` |
|---|---|---|
| Qué es | DML: borra fila a fila | DDL: tira la tabla y la vuelve a crear vacía |
| Velocidad, con millones de filas | Lenta | Inmediata |
| `AUTO_INCREMENT`, si la tabla lo tiene | Sigue donde iba | Vuelve a 1 |
| Si otra tabla le apunta | Funciona si las hijas lo permiten | Falla: `Cannot truncate a table referenced in a foreign key constraint` |
| Admite `WHERE` | Sí | No: todo o nada |

---

## 6 · Índices

*IOC, unidad 5, apartado 2.7 (págs. 336–339).*

Un **índice** es una estructura aparte, ordenada, que permite encontrar filas sin leer la tabla
entera, como el índice de un libro. Sin él, para buscar a «Víctor Gil» el gestor lee los 48
jugadores; con él, va directo.

MariaDB los guarda como **árboles B** (*B-tree*): ordenados, sirven para buscar un valor, un rango
(`BETWEEN`, `<`) y para ordenar. Las tablas MEMORY usan índices **hash**: van directos a un valor
exacto, pero no sirven para rangos.

**Índices que se crean solos:** uno por la clave primaria, uno por cada `UNIQUE` y uno por cada clave
ajena (si no lo había). Los demás, a mano:

```sql
CREATE INDEX idx_jugador_nombre ON jugador (nombre);
SHOW INDEX FROM jugador;
DROP INDEX idx_jugador_nombre ON jugador;
```

`EXPLAIN` delante de una consulta dice si el gestor usará un índice:

```sql
EXPLAIN SELECT * FROM jugador WHERE nombre = 'Víctor Gil';
-- Sin el índice: type ALL, rows 48 (lee toda la tabla)
-- Con el índice: type ref, key idx_jugador_nombre, rows 1
```

| Conviene un índice en… | No conviene… |
|---|---|
| Columnas por las que se busca o se ordena a menudo (`nombre`, `fecha`) | En tablas pequeñas: leerlas enteras es igual de rápido |
| Columnas por las que se une (`JOIN`): las claves ajenas ya lo tienen | En columnas con pocos valores distintos (`posicion`, un `BOOLEAN`) |
| | De más: cada `INSERT`, `UPDATE` y `DELETE` tiene que actualizar todos los índices de la tabla, y ocupan disco |

Un índice de varias columnas, `(id_equipo, dorsal)`, sirve para buscar por `id_equipo` y por los dos
juntos, pero no por `dorsal` solo: como una guía telefónica ordenada por apellido y nombre no sirve
para buscar por el nombre.

Un índice `UNIQUE` es a la vez una restricción y un índice: `CREATE UNIQUE INDEX … ON …` es otra forma
de escribir un `UNIQUE`.

---

## 7 · Vistas

*IOC, unidad 5, apartado 2.8 (págs. 339–343).*

Una **vista** es una consulta guardada con nombre, que se usa como si fuera una tabla. No guarda
datos: cada vez que se consulta, ejecuta su `SELECT` sobre los datos de ese momento.

```sql
CREATE VIEW resultado AS
SELECT p.id_partido, p.jornada,
       l.nombre AS local, p.goles_local, p.goles_visitante, v.nombre AS visitante
FROM partido p
JOIN equipo l ON p.id_local     = l.id_equipo
JOIN equipo v ON p.id_visitante = v.id_equipo;

SELECT * FROM resultado WHERE jornada = 5;   -- tres partidos, ya con los nombres
```

| Para qué | Ejemplo |
|---|---|
| No repetir una consulta complicada | La clasificación, los resultados con nombres |
| Dar a alguien solo una parte de los datos | Una vista sin la fecha de nacimiento, y permiso solo sobre la vista |
| Que las aplicaciones no dependan de cómo están hechas las tablas | Si cambia el diseño, se cambia la vista y la aplicación sigue igual |

| Sentencia | Qué |
|---|---|
| `CREATE VIEW nombre AS SELECT …;` | Crea la vista |
| `CREATE OR REPLACE VIEW nombre AS …;` | La crea o la sustituye |
| `DROP VIEW nombre;` | La borra. Los datos de las tablas no se tocan |
| `SHOW CREATE VIEW nombre;` | Su `SELECT` |

**Vistas en las que se puede escribir.** Si la vista es sencilla (de una tabla, sin `GROUP BY`,
`DISTINCT` ni funciones de grupo), un `UPDATE` sobre la vista cambia la tabla de debajo. Con
`GROUP BY`, no: `ERROR 1288: The target table … is not updatable`.

`WITH CHECK OPTION` impide que, escribiendo a través de la vista, una fila se salga de ella:

```sql
CREATE VIEW porteros AS
SELECT id_jugador, nombre, dorsal, id_equipo, posicion
FROM jugador WHERE posicion = 'portero'
WITH CHECK OPTION;

UPDATE porteros SET dorsal = 25 WHERE id_jugador = 2;          -- bien
UPDATE porteros SET posicion = 'ala' WHERE id_jugador = 2;     -- ERROR 1369: CHECK OPTION failed
```

---

## 8 · Lo que el gestor sabe de sí mismo

*IOC, unidad 5, apartado 2.12 (págs. 344–346). RA3.i.*

El gestor guarda la descripción de todas las bases, tablas, columnas y restricciones: es su
**diccionario de datos interno** (el catálogo). Se consulta de dos maneras.

Con `SHOW`, propio de MariaDB y MySQL:

| Sentencia | Qué |
|---|---|
| `SHOW DATABASES;` | Las bases |
| `SHOW TABLES;` | Las tablas (y vistas) de la base en uso |
| `DESCRIBE jugador;` | Columnas: tipo, si admite nulo, clave, valor por defecto |
| `SHOW FULL COLUMNS FROM jugador;` | Lo mismo, con los comentarios y la colación |
| `SHOW CREATE TABLE jugador;` | El `CREATE TABLE` que tiene guardado, con todas las restricciones y sus nombres |
| `SHOW INDEX FROM jugador;` | Los índices |
| `SHOW ENGINES;` | Los motores |

Con **`information_schema`**, una base de datos especial, de solo lectura, que es estándar (también
existe en PostgreSQL y SQL Server) y se consulta con `SELECT` como cualquier otra:

| Tabla de `information_schema` | Qué tiene |
|---|---|
| `TABLES` | Una fila por tabla: base, nombre, motor, filas aproximadas, comentario |
| `COLUMNS` | Una fila por columna: tipo, nulo, clave, defecto, comentario |
| `TABLE_CONSTRAINTS` | Una fila por restricción: nombre y tipo (`PRIMARY KEY`, `UNIQUE`, `FOREIGN KEY`, `CHECK`) |
| `KEY_COLUMN_USAGE` | Qué columnas forman cada clave, y a qué tabla y columna apunta cada clave ajena |
| `CHECK_CONSTRAINTS` | La condición de cada `CHECK` |

```sql
-- Todas las claves ajenas de la liga, con su destino
SELECT table_name, column_name, referenced_table_name, referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema = 'liga' AND referenced_table_name IS NOT NULL;
-- jugador.id_equipo → equipo.id_equipo, partido.id_local → equipo.id_equipo, …
```

---

## 9 · El diccionario de datos

*RA3.i. No está en el IOC.*

El catálogo del gestor dice **cómo** es cada columna. El **diccionario de datos** del proyecto dice,
además, **qué significa**: lo que necesita alguien que llega nuevo para usar la base sin preguntar.
Es un documento que se entrega con el diseño y se mantiene al día con él.

Una fila por columna, con estos campos:

| Campo | Qué | Sale del gestor |
|---|---|---|
| Tabla | | Sí |
| Columna | | Sí |
| Tipo | `INT`, `VARCHAR(80)`… | Sí |
| Nulo | Sí o no | Sí |
| Clave | PK, FK → tabla, UK | Sí |
| Significado | Qué guarda, en una frase | Del `COMMENT`, si se puso |
| Dominio o unidad | Valores válidos, unidad, formato | En parte, de los `CHECK` |
| Ejemplo | Un valor real | No |

La tabla `jugador`:

| Columna | Tipo | Nulo | Clave | Significado | Dominio | Ejemplo |
|---|---|---|---|---|---|---|
| `id_jugador` | `INT` | No | PK | Identificador del jugador en la liga | Entero positivo | `32` |
| `nombre` | `VARCHAR(80)` | No | | Nombre y apellidos | | `Víctor Gil` |
| `posicion` | `VARCHAR(10)` | No | | Posición en el campo | `portero`, `cierre`, `ala`, `pívot` | `pívot` |
| `dorsal` | `TINYINT UNSIGNED` | No | UK con `id_equipo` | Número de la camiseta. No se repite dentro de un equipo | 1 a 99 | `3` |
| `fecha_nacimiento` | `DATE` | No | | | Año-mes-día | `1995-12-14` |
| `id_equipo` | `INT` | No | FK → `equipo` | Equipo en el que juega | Un `id_equipo` que exista | `4` |

Si las columnas tienen `COMMENT`, casi todo sale de una consulta, y el diccionario no se queda viejo:

```sql
SELECT table_name AS tabla, column_name AS columna, column_type AS tipo,
       is_nullable AS nulo, column_key AS clave, column_comment AS significado
FROM information_schema.columns
WHERE table_schema = 'liga'
ORDER BY table_name, ordinal_position;
```

En `column_key`, `PRI` es clave primaria, `UNI` única y `MUL` una columna con índice que admite
repetidos: las claves ajenas suelen salir como `MUL`. DBeaver exporta el resultado a CSV o a
Markdown.

---

## 10 · Comprobar con datos de prueba

*RA3.f. No está en el IOC.*

Un diseño físico está bien cuando **los datos buenos entran y los malos no**. Se comprueba en dos
pasos.

**1. Los datos reales cargan sin cambiar el modelo.** Si para que entren hay que quitar un
`NOT NULL`, ensanchar un `VARCHAR` o borrar una restricción, o el modelo estaba mal o los datos. Se
apunta qué se cambió y por qué.

**2. Los datos malos se rechazan.** Por cada restricción, una fila que la incumple, y se comprueba
que el gestor da error. En la liga:

| Se intenta | Error |
|---|---|
| Un jugador con un `id_jugador` que ya existe | `1062 Duplicate entry '1' for key 'PRIMARY'` |
| Un equipo sin nombre | `1048 Column 'nombre' cannot be null` |
| Un equipo que se llama como otro | `1062 Duplicate entry 'CD Moncayo' for key 'nombre'` |
| Dos jugadores del mismo equipo con el mismo dorsal | `1062 Duplicate entry '1-10' for key 'uk_jugador_dorsal'` |
| Un gol en un partido que no existe | `1452 Cannot add or update a child row: a foreign key constraint fails` |
| Borrar un equipo que tiene jugadores | `1451 Cannot delete or update a parent row: a foreign key constraint fails` |
| Un gol en el minuto 41 | `4025 CONSTRAINT 'ck_gol_minuto' failed` |
| Un partido de un equipo contra sí mismo | `4025 CONSTRAINT 'ck_partido_rivales' failed` |
| Una posición `delantero` | `4025 CONSTRAINT 'ck_jugador_posicion' failed` |
| Una fecha `2000-02-30` | `1292 Incorrect date value` |
| El dorsal `'diez'` | `1366 Incorrect integer value` |
| Un nombre de 60 caracteres en un `VARCHAR(50)` | `1406 Data too long for column 'nombre'` |

Los tres últimos los da el **tipo**, sin restricción: elegir bien el tipo ya es una regla. Funcionan
porque MariaDB trabaja en **modo estricto** (`STRICT_TRANS_TABLES`). Sin él, el gestor recorta o
convierte el valor y solo da un aviso.

Es lo que pide el encargo: que la base cargue los datos del inventario, y una lista de pruebas con lo
que se intentó y lo que respondió el gestor.

---

## 11 · Asistentes: DrawDB y DBeaver

*RA3.g.*

| Herramienta | Qué hace | Ojo |
|---|---|---|
| **DrawDB** ([drawdb.app](https://drawdb.app)) | Se dibujan las tablas y las relaciones, y exporta el `CREATE TABLE` para MariaDB | Guarda solo en ese navegador: hay que exportar el JSON |
| **DBeaver**, editor de tablas | Botón derecho sobre la base → *Crear* → *Tabla*: columnas, claves e índices con formularios. Al guardar, enseña el SQL que va a ejecutar | Leer ese SQL antes de aceptar |
| **DBeaver**, diagrama | Pestaña *Diagrama ER* de la base: dibuja las tablas que ya existen, con sus claves ajenas | Sirve para comprobar que lo creado es lo diseñado |

El asistente escribe el DDL, pero **lo firma quien lo entrega**. Hay que saber leer cada línea. Lo que
más falla en los scripts exportados de DrawDB:

| Fallo | Qué pasa |
|---|---|
| `UNSIGNED` en una columna de texto (`VARCHAR(50) UNSIGNED`) | El script no se ejecuta: error de sintaxis. `UNSIGNED` es solo para números |
| Relaciones sin dibujar, o dibujadas al revés (de la PK a la FK) | No hay claves ajenas, o están en la tabla equivocada. Las tablas se crean, pero no se comprueba nada |
| Tipos por defecto: todo `VARCHAR(255)` o `INTEGER` | Funciona, pero no se ha elegido el tipo (RA3.c) |
| `CREATE OR REPLACE TABLE` | Borra la tabla y sus datos si ya existía, sin avisar |
| Mayúsculas en los nombres (`EQUIPO`, `Equipo`) | En Linux, `equipo` y `Equipo` son tablas distintas: las consultas fallan según quién las escriba |
| `UNIQUE` en una sola columna cuando el diseño decía la pareja | Los datos reales no cargan: el dorsal 1 se repite en seis equipos |

---

## Lo que ha cambiado desde el IOC

| Dice el IOC (2011, MySQL 5) | Hoy, en MariaDB |
|---|---|
| `CHECK` se acepta pero no se comprueba | Se comprueba: MariaDB desde la 10.2, MySQL desde la 8.0.16 |
| Para que una clave ajena funcione hay que crear su índice a mano | InnoDB lo crea solo |
| `DEFAULT` solo admite constantes, no `NOW()` ni `CURRENT_DATE` | Admite expresiones: `DEFAULT CURRENT_TIMESTAMP`, `DEFAULT (CURDATE())` |
| `INT(4)`, `TINYINT(2)`: el número entre paréntesis | Es solo un ancho de visualización, no limita nada. En MySQL 8 está obsoleto. Se escribe `INT` |
| Juego de caracteres `utf8` | `utf8mb4`. El `utf8` de MySQL y MariaDB no admite todos los caracteres |
| Herramienta: MySQL Workbench | DrawDB y DBeaver |

---

## Glosario

| Término | Qué es |
|---|---|
| **Diseño físico** | La implementación del diseño lógico en un gestor concreto: tipos, restricciones, índices, almacenamiento |
| **DDL** | *Data Definition Language*. Las sentencias que crean, cambian y borran la estructura: `CREATE`, `ALTER`, `DROP`, `RENAME`, `TRUNCATE` |
| **Motor de almacenamiento** | Parte del gestor que guarda las tablas en disco. En MariaDB, InnoDB |
| **ACID** | Atomicidad, consistencia, aislamiento y durabilidad: lo que garantiza un motor transaccional |
| **Restricción** (*constraint*) | Regla que el gestor comprueba en cada cambio: `PRIMARY KEY`, `NOT NULL`, `UNIQUE`, `CHECK`, `FOREIGN KEY` |
| **Integridad de entidad** | Cada fila se distingue por su clave primaria, que no se repite ni es nula |
| **Integridad referencial** | Cada clave ajena apunta a una fila que existe |
| **Integridad de dominio** | Cada valor está entre los válidos para su columna: tipo y `CHECK` |
| **Acción referencial** | Qué hace el gestor con las filas hijas al borrar o cambiar la madre: `RESTRICT`, `CASCADE`, `SET NULL` |
| **Índice** | Estructura ordenada que permite encontrar filas sin leer la tabla entera |
| **Vista** | Consulta guardada con nombre, que se usa como una tabla y no guarda datos |
| **Catálogo**, `information_schema` | Lo que el gestor sabe de sus bases, tablas y columnas, consultable con `SELECT` |
| **Diccionario de datos** | Documento del proyecto que describe cada columna: tipo, nulo, clave, significado, dominio |
| **Modo estricto** | Configuración en la que el gestor rechaza los valores que no caben en el tipo, en lugar de recortarlos |

---

## Autoevaluación

1. ¿Qué diferencia hay entre el diseño lógico y el físico? ¿Cuál de los dos cambia si se pasa de
   MariaDB a PostgreSQL?
2. ¿Dónde están, en el disco del servidor, los datos de la tabla `jugador`? ¿Por qué no se copian
   esos ficheros para hacer una copia de seguridad?
3. ¿Qué motor usaríais para la base del inventario, y por qué no MyISAM?
4. ¿Por qué es mala idea llamar a una columna `year`, o a una tabla `Equipo` y escribir en las
   consultas `equipo`?
5. ¿Qué tipo le pondríais a: el precio de un componente, el código postal de un proveedor, la RAM en
   GB, la fecha de compra, si el equipo está prestado?
6. Escribid la restricción: en `jugador`, el dorsal no se repite dentro de un equipo. ¿Por qué no
   vale `dorsal INT UNIQUE`?
7. Escribid un `CHECK` para que un partido no tenga goles negativos. ¿Hace falta si la columna es
   `TINYINT UNSIGNED`?
8. «Un jugador solo marca goles en partidos de su equipo». ¿Se puede poner como `CHECK`? ¿Por qué?
9. Se borra el partido 15. ¿Qué pasa con sus goles si `fk_gol_partido` tiene `ON DELETE CASCADE`? ¿Y
   si no dice nada?
10. ¿Le pondríais `ON DELETE CASCADE` a la clave ajena de `jugador` a `equipo`? ¿Por qué?
11. Un script da `errno: 150` al crear `gol`. Decid tres causas posibles.
12. ¿En qué orden se crean las cuatro tablas de la liga? ¿Y en qué orden se borran?
13. ¿Qué pasa si se ejecuta `ALTER TABLE gol ADD CHECK (minuto <= 39);` con los datos de la liga?
14. ¿Qué diferencia hay entre `DELETE FROM gol;` y `TRUNCATE TABLE gol;`?
15. ¿Qué índices tiene la tabla `gol` sin haber creado ninguno a mano? ¿Pondríais uno en
    `jugador.posicion`?
16. ¿Qué diferencia hay entre `CREATE TABLE goleadores AS SELECT …` y `CREATE VIEW goleadores AS
    SELECT …`?
17. ¿Qué tiene el diccionario de datos que no tiene `DESCRIBE jugador`?
18. Proponed tres filas de prueba que el gestor tenga que rechazar en `partido`, y el error que
    esperáis de cada una.

<details>
<summary>Respuestas</summary>

1. El lógico dice qué tablas, columnas y claves hay, y vale para cualquier gestor relacional. El
   físico lo escribe para un gestor concreto: tipos exactos, motor, sintaxis, índices. Al cambiar de
   gestor cambia el físico; el lógico, no.
2. En la carpeta de datos del servidor (`SELECT @@datadir;`), en `liga/jugador.ibd` (los datos) y
   `liga/jugador.frm` (la definición). Con el servidor en marcha, los ficheros pueden estar a medio
   escribir y la copia saldría inconsistente; además, parte de la información está en los ficheros
   comunes de InnoDB. Se usa `mariadb-dump` o la exportación de DBeaver.
3. InnoDB: es el único que comprueba las claves ajenas y tiene transacciones. MyISAM acepta las
   claves ajenas al crear la tabla y no las comprueba: la integridad referencial desaparece sin
   avisar.
4. `year` es una palabra reservada: hay que escribirla siempre entre comillas invertidas. En Linux,
   `Equipo` y `equipo` son tablas distintas: una consulta escrita en minúsculas no la encuentra.
5. Precio: `DECIMAL(7,2)`. Código postal: `CHAR(5)` o `VARCHAR(5)` (texto: los ceros a la izquierda
   cuentan). RAM: `SMALLINT UNSIGNED`, con la unidad en el nombre (`ram_gb`). Fecha de compra:
   `DATE`. Prestado: `BOOLEAN`.
6. `CONSTRAINT uk_jugador_dorsal UNIQUE (id_equipo, dorsal)`, en la tabla. `dorsal INT UNIQUE`
   impediría que dos equipos tuvieran un jugador con el 1: los datos reales no cargarían.
7. `CHECK (goles_local >= 0 AND goles_visitante >= 0)`. Con `TINYINT UNSIGNED` no hace falta: el tipo
   ya rechaza los negativos.
8. No. Un `CHECK` solo ve la fila que se escribe, y la regla necesita mirar el equipo del jugador y
   los dos equipos del partido, en otras tablas. Se apunta como restricción no representable y se
   comprueba con una consulta o con un disparador.
9. Con `CASCADE`, se borran sus 8 goles con él. Sin decir nada (`RESTRICT`), el `DELETE` del partido
   falla con el error 1451 mientras tenga goles.
10. No: los jugadores existen sin el equipo, y un `DELETE` de un equipo se llevaría por delante a sus
    jugadores y, si `gol` no lo impide, sus goles. Mejor `RESTRICT` (no se borra un equipo con
    jugadores) o `SET NULL` si `id_equipo` admite nulos.
11. La tabla `partido` o `jugador` no existe todavía; `id_partido` o `id_jugador` de `gol` no es del
    mismo tipo que la clave a la que apunta; la columna a la que apunta no es clave primaria ni única.
12. Crear: `equipo`; después `jugador` y `partido` (en cualquier orden); al final `gol`. Borrar, al
    revés: `gol`, `jugador` y `partido`, `equipo`.
13. Falla con el error 4025: hay dos goles en el minuto 40, uno en el partido 6 y otro en el 15, y no
    cumplen la condición. La restricción no se añade.
14. `DELETE` es DML, borra fila a fila, admite `WHERE` y no reinicia el `AUTO_INCREMENT`. `TRUNCATE`
    es DDL, vacía la tabla de golpe, reinicia el contador y falla si otra tabla le apunta con una
    clave ajena.
15. Tres: el de la clave primaria (`id_gol`) y uno por cada clave ajena (`id_partido`, `id_jugador`).
    En `posicion`, no: solo tiene cuatro valores y la tabla es pequeña; leerla entera es igual de
    rápido.
16. La tabla copia los datos en ese momento y ya no cambia aunque cambien los goles; ocupa espacio.
    La vista no guarda nada: cada vez que se consulta, ejecuta el `SELECT` y da los datos al día.
17. El significado de cada columna, su dominio o unidad y un ejemplo: lo que hace falta para usar la
    base sin preguntar. `DESCRIBE` solo da tipo, nulo, clave y defecto.
18. Por ejemplo: un partido de un equipo contra sí mismo (4025, `ck_partido_rivales`); un partido con
    `id_local = 9`, que no existe (1452, clave ajena); un partido con `fecha` a `NULL` (1048,
    `cannot be null`; si ni se escribe la fecha, 1364, `doesn't have a default value`);
    un partido con un `id_partido` repetido (1062, `PRIMARY`).

</details>
