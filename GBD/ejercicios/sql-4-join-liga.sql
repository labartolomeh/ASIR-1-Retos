-- GBD · SQL 4 · JOIN en la liga
-- Base: liga (sql-1/liga.sql). Teoría: teoría 3, apartado 6.
-- Individual, en DBeaver. Debajo de cada enunciado, la consulta y cuántas filas salen.
-- Ctrl+Intro ejecuta la consulta donde está el cursor.
--
-- Claves ajenas de la liga: cada JOIN sigue una.
--   gol.id_jugador        ->  jugador.id_jugador
--   gol.id_partido        ->  partido.id_partido
--   jugador.id_equipo     ->  equipo.id_equipo
--   partido.id_local      ->  equipo.id_equipo
--   partido.id_visitante  ->  equipo.id_equipo
USE liga;

-- Comprobación: 6 / 48 / 15 / 68
SELECT COUNT(*) FROM equipo;
SELECT COUNT(*) FROM jugador;
SELECT COUNT(*) FROM partido;
SELECT COUNT(*) FROM gol;

-- =====================================================================
-- Composición interna: INNER JOIN
-- =====================================================================

-- 1 · Los goles del partido 6, ordenados por minuto: minuto, nombre y dorsal del goleador · filas:


-- 2 · Los jugadores de los equipos de Zaragoza: equipo, dorsal, nombre y posición,
--     ordenados por equipo y dorsal · filas:


-- 3 · Los partidos de la jornada 4 con el nombre del local, el resultado y el nombre del
--     visitante · filas:


-- 4 · Los partidos que ha ganado el equipo local: jornada, los dos nombres y el resultado,
--     ordenados por jornada · filas:


-- 5 · Goles marcados por cada equipo, con el nombre del equipo, de más a menos · filas:


-- 6 · Los jugadores con 3 goles o más: nombre, equipo y goles, de más a menos · filas:


-- =====================================================================
-- Composición externa: LEFT JOIN
-- =====================================================================

-- 7 · Cada equipo con los partidos que ha jugado en casa y los goles que ha marcado como
--     local. Tienen que salir los seis, con 0 y no con NULL · filas:


-- 8 · Los jugadores que no han marcado ningún gol: equipo, nombre y posición · filas:

