# GBD · SQL 4 · Extra · `JOIN` básicos en la liga

Ejercicios de refuerzo de [sql-4-join-liga.sql](sql-4-join-liga.sql), más cortos: casi todos unen dos
tablas. Sobre la base `liga` (`sql-1/liga.sql`), con los mismos datos:

```sql
SELECT COUNT(*) FROM equipo;    -- 6
SELECT COUNT(*) FROM jugador;   -- 48
SELECT COUNT(*) FROM partido;   -- 15
SELECT COUNT(*) FROM gol;       -- 68
```

Individual, en DBeaver. Cada consulta va a `bd/liga/sql-4-join-liga-extra.sql`, con el número del
ejercicio y cuántas filas salen en un comentario encima:

```sql
-- 1 · Jugadores de Huesca Sala · 8 filas
SELECT …
```

Teoría: [teoría 3, apartado 6](../teoria/teoria-3-sql-consultas.md#6--combinaciones-join).

## Las claves ajenas de la liga

```text
gol.id_jugador        →  jugador.id_jugador
gol.id_partido        →  partido.id_partido
jugador.id_equipo     →  equipo.id_equipo
partido.id_local      →  equipo.id_equipo
partido.id_visitante  →  equipo.id_equipo
```

## `INNER JOIN` entre dos tablas

1. Los jugadores de Huesca Sala: dorsal, nombre y posición, ordenados por dorsal.
2. Los porteros de cada equipo: nombre del equipo, nombre del portero y dorsal.
3. Los jugadores nacidos antes de 1995, con el nombre y la ciudad de su equipo, del mayor al más
   joven.
4. Los partidos de la jornada 1 con el nombre y el pabellón del equipo local y el resultado.
5. Los partidos que Huesca Sala ha jugado en casa: jornada, fecha y resultado.
6. Los goles de Gonzalo Lafuente: número de partido y minuto.
7. Los goles marcados en los cinco primeros minutos: minuto, goleador y posición del goleador.
8. Los partidos que ha ganado el equipo visitante, con el nombre del visitante y el resultado.

## `INNER JOIN` con `GROUP BY`

9. Cuántos jugadores tiene cada equipo, con el nombre del equipo.
10. Cuántos goles ha marcado cada posición (portero, cierre, ala, pívot).
11. Cuántos goles se han marcado en cada jornada.
12. Cuántos goles han marcado los equipos de cada ciudad. Hacen falta tres tablas.

## `LEFT JOIN`

13. Cada equipo con el número de partidos que ha jugado fuera de casa.
14. Los porteros con su número de goles, aunque sea 0.
15. Los jugadores de Delicias FS con su número de goles, también los que no han marcado.
16. Los jugadores que no son porteros y no han marcado ningún gol: nombre, posición y equipo.
17. La fecha del primer partido en casa de cada equipo. Tienen que salir los seis.

## Antes de ejecutar: ¿qué sale?

Escribid primero qué creéis que va a pasar (error, cuántas filas, qué datos) y después ejecutadla.
Debajo, la consulta corregida.

18. ```sql
    SELECT nombre, dorsal
    FROM jugador
    INNER JOIN equipo ON jugador.id_equipo = equipo.id_equipo;
    ```

19. ```sql
    SELECT j.nombre, e.nombre AS equipo
    FROM jugador j
    INNER JOIN equipo e ON j.id_jugador = e.id_equipo;
    ```

20. ```sql
    SELECT j.nombre, COUNT(*) AS goles
    FROM jugador j
    LEFT JOIN gol g ON j.id_jugador = g.id_jugador
    WHERE j.posicion = 'portero'
    GROUP BY j.id_jugador, j.nombre;
    ```

## Para pensar

- En el 10, ¿por qué no sale la posición portero? ¿Qué habría que cambiar para que saliera con 0?
- En el 13, ¿sale lo mismo con `INNER JOIN`? ¿Por qué aquí da igual y en el 17 no?
- En el 14, ¿cuántas filas salen si se cambia `LEFT` por `INNER`?
