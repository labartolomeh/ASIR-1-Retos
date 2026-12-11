# GBD · Material de Gestión de Bases de Datos

Teoría, ejercicios y encargo del módulo **0372. Gestión de bases de datos**. Esta carpeta la
mantiene el profesor y es la misma para toda la clase, estéis en el equipo que estéis. Vuestras
entregas no van aquí: van en `bd/`, en la raíz del repositorio de vuestro equipo, como dice el
encargo.

La carpeta `GBD/` que hay en el repositorio de cada equipo es una copia antigua de este material.
A partir de ahora, la versión al día es esta. Lo que hayáis guardado vosotros dentro de esa
carpeta, movedlo a `bd/`; después la podéis borrar.

```text
encargo.md, rubrica.md      el reto
teoria/                     teorías 1 a 5
teoria/traducciones/        las teorías 1 y 2 en inglés (.en.md) y árabe (.ar.md)
ejercicios/                 ejercicios, investigación y ejercicios de equipo con sus soluciones
ejercicios/traducciones/    (aún vacía)
presentaciones/             las presentaciones de clase (se abren con el navegador)
```

## El reto

| Documento | Qué es |
|---|---|
| [`encargo.md`](encargo.md) | Parte de bases de datos del Reto 0: las preguntas que tiene que contestar vuestra base de datos, las fases, los entregables E1–E10 y las herramientas. Las fechas de entrega se anuncian en clase |
| [`rubrica.md`](rubrica.md) | Cómo se evalúa cada criterio, con qué entregable y cuándo es apto |

## Teoría

| Documento | Qué es | Para qué |
|---|---|---|
| [`teoria-1-introduccion-bd.md`](teoria/teoria-1-introduccion-bd.md) | Datos y entidades, ficheros y CSV, organización y acceso, qué es un SGBD y qué hay dentro, modelos de datos (incluido NoSQL), dónde vive una base de datos y los criterios para clasificar un gestor. Con glosario, autoevaluación resuelta y anexo de tipos de datos | Prueba escrita del RA1 |
| [`teoria-2-er-y-relacional.md`](teoria/teoria-2-er-y-relacional.md) | El diagrama entidad/relación, el paso a tablas (reglas 1 a 11), el modelo relacional y sus reglas de integridad, y los casos menos habituales: relaciones reflexivas, ternarias, entidades débiles, jerarquías y tipos de atributo | El E/R y las tablas del inventario |
| [`teoria-3-sql-consultas.md`](teoria/teoria-3-sql-consultas.md) | **RA4.** SQL para consultar: `SELECT`, `WHERE`, funciones, `GROUP BY` y `HAVING`, `UNION`, `JOIN` y subconsultas. Todos los ejemplos con la liga. Anexo de DBeaver | Las preguntas de la liga y del inventario |
| [`teoria-4-sql-diseno-fisico.md`](teoria/teoria-4-sql-diseno-fisico.md) | **RA3.** SQL para crear la base: `CREATE TABLE` con tipos, claves y restricciones, `ALTER`, índices, vistas, diccionario de datos y cómo se comprueba con datos de prueba. Con la liga | El `crear.sql` del inventario |
| [`teoria-5-sql-modificar.md`](teoria/teoria-5-sql-modificar.md) | **RA5.** SQL para cambiar datos: `INSERT`, `UPDATE`, `DELETE`, guiones de corrección, transacciones y bloqueos. Con la liga | Cargar y corregir los datos del inventario |

Las teorías 3, 4 y 5 siguen el orden del material del IOC: la 3 es el RA4 y la 4, el RA3. Están también en PDF en Moodle.

**Traducciones.** Las teorías 1 y 2 están también en inglés y en árabe. La versión de referencia es la
española, y los nombres de tablas y columnas se dejan en español para que coincidan con los
ejercicios.

| Teoría | English | العربية |
|---|---|---|
| 1 · Introducción a las bases de datos | [`teoria-1-introduccion-bd.en.md`](teoria/traducciones/teoria-1-introduccion-bd.en.md) | [`teoria-1-introduccion-bd.ar.md`](teoria/traducciones/teoria-1-introduccion-bd.ar.md) |
| 2 · E/R y modelo relacional | [`teoria-2-er-y-relacional.en.md`](teoria/traducciones/teoria-2-er-y-relacional.en.md) | [`teoria-2-er-y-relacional.ar.md`](teoria/traducciones/teoria-2-er-y-relacional.ar.md) |

## Ejercicios

| Documento | Qué es |
|---|---|
| [`ejercicios-er-1.md`](ejercicios/ejercicios-er-1.md) | Cuatro ejercicios de E/R y paso a tablas, de dificultad creciente. Se entregan |
| [`ejercicios-er-2.md`](ejercicios/ejercicios-er-2.md) | Los siete ejercicios que se corrigieron en la pizarra (P1–P7), con la solución debajo de cada uno. Para repasar |
| [`ejercicios-er-3-equipos/`](ejercicios/ejercicios-er-3-equipos/) | Los cinco ejercicios de equipo (G1–G5). El vuestro es el que se repartió en clase; los otros cuatro están aquí para que podáis seguir las presentaciones de los demás. Las soluciones de los cinco, en [`soluciones.md`](ejercicios/ejercicios-er-3-equipos/soluciones.md), corregidas en clase |
| [`ejercicios-er-4.md`](ejercicios/ejercicios-er-4.md) | Nueve ejercicios de paso a tablas (reglas 1 a 3), por parejas en clase: siete con el E/R ya dado, uno en el que hacéis vosotros el E/R y uno al revés, de las tablas al E/R |
| [`ejercicios-er-5-liga.md`](ejercicios/ejercicios-er-5-liga.md) | Liga de fútbol sala, por equipos: E/R, tablas y las preguntas que tendrá que contestar. El lunes, a MariaDB con DBeaver y a SQL |
| [`sql-1/`](ejercicios/sql-1/) | La liga: los cuatro CSV y [`liga.sql`](ejercicios/sql-1/liga.sql), que crea la base `liga` con sus tablas y datos de una vez. En DBeaver, se abre y se ejecuta entero con **Alt+X** |
| [`sql-2-select-liga.md`](ejercicios/sql-2-select-liga.md) | Preguntas a la liga, de `SELECT` a `GROUP BY` y `HAVING`: las de clase y la **entrega individual** (I1 a I6), que va por Moodle |
| [`sql-4-join-liga.sql`](ejercicios/sql-4-join-liga.sql) | Consultas sobre varias tablas en la liga: 6 de `INNER JOIN` y 2 de `LEFT JOIN`, individuales, en DBeaver. Los enunciados van como comentarios: se abre en DBeaver y se escribe cada consulta debajo del suyo |
| [`sql-4-join-liga-extra.md`](ejercicios/sql-4-join-liga-extra.md) | Más `JOIN` sobre la liga, para practicar: 17 consultas, casi todas de dos tablas, y 3 consultas con error para predecir qué sale antes de ejecutarlas |
| [`proyecto-1-bd-por-grupos.md`](ejercicios/proyecto-1-bd-por-grupos.md) | **Proyecto 1, por grupos**: una base de datos entera sobre el caso de vuestro grupo. Diseño, `crear.sql`, `datos.sql`, consultas con `JOIN` y un documento que lo explica. Diseño a Moodle el lunes 14; entrega antes del lunes 21 a las 23:59; exposición a la vuelta de Navidad |
| [`investigacion-1-gestores.md`](ejercicios/investigacion-1-gestores.md) | Investigación del gestor asignado a vuestro equipo: ficha de 17 campos y prueba en línea. Es el entregable **E2** del reto |

## Presentaciones

Se descargan y se abren con el navegador (necesitan conexión a internet). Se pasa de diapositiva
con las flechas: izquierda y derecha, la teoría; abajo, los ejercicios de cada apartado con su
solución.

| Documento | Qué es |
|---|---|
| [`s12v-join.html`](presentaciones/s12v-join.html) | `JOIN`: `INNER`, `LEFT`, `RIGHT` y `FULL`, con los datos de una tienda y de la liga, y 7 ejercicios resueltos |
| [`s13v-crear-tablas.html`](presentaciones/s13v-crear-tablas.html) | Crear las tablas: `CREATE DATABASE`, `CREATE TABLE`, tipos, restricciones, claves ajenas, la tabla de una N:M, `INSERT` y los errores de cada restricción, con 2 ejercicios resueltos |

## Cómo se usa

1. Se lee la teoría que toca, apartado por apartado.
2. Se hacen los ejercicios de ese apartado.
3. Lo que se entrega, se entrega en `bd/` del repositorio de vuestro equipo.

La autoevaluación de `teoria-1-introduccion-bd.md` lleva las respuestas: intentad contestar antes
de mirarlas.

El apartado 6 de `teoria-1-introduccion-bd.md` (y de sus traducciones) se amplía después de la presentación del 9 de
octubre, con la tabla de los gestores que habéis investigado entre todos. Ahora no está porque
es lo que tenéis que averiguar vosotros.

Si encontráis un error o algo que no se entiende, decídselo al profesor o abrid una incidencia.
