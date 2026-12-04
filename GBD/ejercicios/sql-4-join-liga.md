# GBD · SQL 4 · Consultas sobre varias tablas en la liga

Sobre la base `liga` (`sql-1/liga.sql`). Antes de empezar, comprobad que tenéis los datos:

```sql
SELECT COUNT(*) FROM equipo;    -- 6
SELECT COUNT(*) FROM jugador;   -- 48
SELECT COUNT(*) FROM partido;   -- 15
SELECT COUNT(*) FROM gol;       -- 68
```

Individual, en DBeaver. Cada consulta va a `bd/liga/sql-4-join-liga.sql`, con el número del
ejercicio y cuántas filas salen en un comentario encima:

```sql
-- 1 · Cada jugador con el nombre de su equipo · 48 filas
SELECT …
```

Teoría: [teoría 3, apartado 6](../teoria/teoria-3-sql-consultas.md#6--combinaciones-join).

## Las claves ajenas de la liga

Cada `JOIN` sigue una de estas flechas. `partido` tiene dos hacia `equipo`.

```text
gol.id_jugador        →  jugador.id_jugador
gol.id_partido        →  partido.id_partido
jugador.id_equipo     →  equipo.id_equipo
partido.id_local      →  equipo.id_equipo
partido.id_visitante  →  equipo.id_equipo
```

## Composición interna: `INNER JOIN`

```sql
SELECT j.nombre, e.nombre AS equipo
FROM jugador j
INNER JOIN equipo e ON j.id_equipo = e.id_equipo
WHERE …
ORDER BY …;
```

Solo salen las filas que tienen pareja en las dos tablas. Si una columna se llama igual en las dos
tablas, hay que poner delante el alias de la tabla.

1. Cada jugador con el nombre de su equipo, ordenado por equipo y dorsal.
2. Porteros de los equipos de Zaragoza: nombre, dorsal y equipo.
3. Goles de la jornada 3: minuto, goleador y equipo del goleador, ordenados por minuto.
4. Los partidos con el nombre del local, el del visitante y el resultado.
5. Los partidos de Delicias FS, en casa o fuera, con los dos nombres.
6. Goles marcados por cada equipo, de más a menos.
7. Los máximos goleadores con su equipo y su número de goles.
8. Goles marcados por porteros o cierres: jugador, equipo, jornada y minuto.

## Composición externa: `LEFT JOIN`

```sql
SELECT j.nombre, COUNT(g.id_gol) AS goles
FROM jugador j
LEFT JOIN gol g ON j.id_jugador = g.id_jugador
GROUP BY j.id_jugador, j.nombre;
```

Salen todas las filas de la tabla del `FROM`. Si no tienen pareja, las columnas de la otra tabla
salen a `NULL`.

- Para quedarse solo con las que no tienen pareja: `WHERE clave_de_la_otra_tabla IS NULL`.
- Para contar: `COUNT(columna de la otra tabla)`, no `COUNT(*)`.
- Para poner un valor en lugar de `NULL`: `COALESCE(valor, 0)`.

9. Todos los jugadores con su número de goles, también los que tienen 0.
10. Jugadores que no han marcado ningún gol.
11. Cada equipo con los partidos jugados en casa y los goles marcados como local; 0 si no ha jugado
    en casa.
12. Cada pabellón con los goles marcados en él, incluidos los pabellones sin partidos.

## Para pensar

- En el 7, ¿cuántos son «los máximos goleadores»? ¿Qué pasa si se pone `LIMIT 5`?
- En el 11 y el 12, una condición en el `WHERE` sobre la tabla del `LEFT JOIN`, o un
  `INNER JOIN` detrás, puede quitar filas sin dar ningún error. Contad las filas: ¿salen los seis
  equipos?
- MariaDB no tiene `FULL JOIN`. ¿Cómo se sacaría con `LEFT JOIN`, `RIGHT JOIN` y `UNION`? ¿Serviría
  de algo en la liga?
