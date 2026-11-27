-- Pepe Rodriguez, hecho entre el día 26 y 27 de Noviembre
-- ASGBD 

USE videojuegos;

--  1
DROP PROCEDURE IF EXISTS ej1;
DELIMITER $$
CREATE PROCEDURE ej1()
BEGIN
    SELECT j.nombre_juego
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE g.nombre_genero = 'MOBA';
END $$
DELIMITER ;


--  2
DROP PROCEDURE IF EXISTS ej2;
DELIMITER $$
CREATE PROCEDURE ej2()
BEGIN
    SELECT j.nombre_juego
    FROM juego j
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = 'Supercell';
END $$
DELIMITER ;


--  3
DROP PROCEDURE IF EXISTS ej3;
DELIMITER $$
CREATE PROCEDURE ej3()
BEGIN
    SELECT j.nombre_juego, g.nombre_genero
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN plataforma_juego pj ON dj.id_desarrollador_juego = pj.id_desarrollador_juego
    INNER JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE p.nombre_plataforma = 'PlayStation';
END $$
DELIMITER ;


--  4
DROP PROCEDURE IF EXISTS ej4;
DELIMITER $$
CREATE PROCEDURE ej4(OUT num_juegos INT)
BEGIN
    SELECT COUNT(DISTINCT dj.id_juego) INTO num_juegos
    FROM plataforma_juego pj
    INNER JOIN desarrollador_juego dj ON pj.id_desarrollador_juego = dj.id_desarrollador_juego
    WHERE pj.anio_lanzamiento = 2022;
END $$
DELIMITER ;


--  5
DROP PROCEDURE IF EXISTS ej5;
DELIMITER $$
CREATE PROCEDURE ej5()
BEGIN
    DECLARE juegos2022 INT;
    DECLARE total INT;
    DECLARE porcentaje FLOAT;

    CALL ej4(juegos2022);
    SELECT COUNT(*) INTO total FROM juego;

    SET porcentaje = (juegos2022 * 100) / total;
    SELECT porcentaje;
END $$
DELIMITER ;


--  6
DROP PROCEDURE IF EXISTS ej6;
DELIMITER $$
CREATE PROCEDURE ej6(IN cadena1 VARCHAR(50), IN cadena2 VARCHAR(50), OUT resultado VARCHAR(100))
BEGIN
    SET resultado = CONCAT(cadena1, cadena2);
END $$
DELIMITER ;


--  7
DROP PROCEDURE IF EXISTS ej7;
DELIMITER $$
CREATE PROCEDURE ej7(IN nom_genero VARCHAR(50), OUT num_juegos INT)
BEGIN
    SELECT COUNT(*) INTO num_juegos
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE g.nombre_genero = nom_genero;
END $$
DELIMITER ;


--  8
DROP PROCEDURE IF EXISTS ej8;
DELIMITER $$
CREATE PROCEDURE ej8(INOUT nombre VARCHAR(250))
BEGIN
    DECLARE gen VARCHAR(50);

    SELECT g.nombre_genero INTO gen
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = nombre;

    SET nombre = CONCAT(nombre, ' ', gen);
END $$
DELIMITER ;


--  9
DROP PROCEDURE IF EXISTS ej9;
DELIMITER $$
CREATE PROCEDURE ej9(IN nom_plat VARCHAR(50), IN anio1 INT, IN anio2 INT, OUT total INT)
BEGIN
    SELECT COUNT(*) INTO total
    FROM plataforma_juego pj
    INNER JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE p.nombre_plataforma = nom_plat
      AND pj.anio_lanzamiento BETWEEN anio1 AND anio2;
END $$
DELIMITER ;


--  10
DROP PROCEDURE IF EXISTS ej10;
DELIMITER $$
CREATE PROCEDURE ej10(IN nom_des VARCHAR(100), OUT total INT)
BEGIN
    SELECT COUNT(*) INTO total
    FROM desarrollador_juego dj
    INNER JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = nom_des;
END $$
DELIMITER ;


--  11
DROP PROCEDURE IF EXISTS ej11;
DELIMITER $$
CREATE PROCEDURE ej11(IN id_des INT, IN nuevo_nom VARCHAR(100))
BEGIN
    UPDATE desarrollador
    SET nombre_desarrollador = nuevo_nom
    WHERE id_desarrollador = id_des;
END $$
DELIMITER ;


--  12
DROP PROCEDURE IF EXISTS ej12;
DELIMITER $$
CREATE PROCEDURE ej12(IN mes INT, OUT trimestre VARCHAR(30))
BEGIN
    IF mes >= 1 AND mes <= 3 THEN
        SET trimestre = 'Primer trimestre';
    ELSEIF mes >= 4 AND mes <= 6 THEN
        SET trimestre = 'Segundo trimestre';
    ELSEIF mes >= 7 AND mes <= 9 THEN
        SET trimestre = 'Tercer trimestre';
    ELSEIF mes >= 10 AND mes <= 12 THEN
        SET trimestre = 'Cuarto trimestre';
    END IF;
END $$
DELIMITER ;


--  13
DROP PROCEDURE IF EXISTS ej13;
DELIMITER $$
CREATE PROCEDURE ej13(IN nom_des VARCHAR(100), IN nom_plat VARCHAR(50), OUT msg VARCHAR(100))
BEGIN
    DECLARE num INT;

    SELECT COUNT(*) INTO num
    FROM desarrollador_juego dj
    INNER JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    INNER JOIN plataforma_juego pj ON dj.id_desarrollador_juego = pj.id_desarrollador_juego
    INNER JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE d.nombre_desarrollador = nom_des
      AND p.nombre_plataforma = nom_plat;

    IF num = 0 THEN
        SET msg = 'No ha desarrollado ninguno';
    ELSE
        SET msg = CONCAT('Ha desarrollado ', num, ' juegos');
    END IF;
END $$
DELIMITER ;


--  14 (con IF)
DROP PROCEDURE IF EXISTS ej14_if;
DELIMITER $$
CREATE PROCEDURE ej14_if(IN nom_juego VARCHAR(200), OUT edad INT)
BEGIN
    DECLARE gen VARCHAR(50);

    SELECT g.nombre_genero INTO gen
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = nom_juego;

    IF gen = 'Estrategia' THEN
        SET edad = 7;
    ELSEIF gen = 'MOBA' THEN
        SET edad = 13;
    ELSEIF gen = 'ARPG' THEN
        SET edad = 16;
    ELSEIF gen = 'Mundo abierto' THEN
        SET edad = 18;
    END IF;
END $$
DELIMITER ;

--  14 (con CASE)
DROP PROCEDURE IF EXISTS ej14_case;
DELIMITER $$
CREATE PROCEDURE ej14_case(IN nom_juego VARCHAR(200), OUT edad INT)
BEGIN
    DECLARE gen VARCHAR(50);

    SELECT g.nombre_genero INTO gen
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = nom_juego;

    CASE gen
        WHEN 'Estrategia' THEN SET edad = 7;
        WHEN 'MOBA' THEN SET edad = 13;
        WHEN 'ARPG' THEN SET edad = 16;
        WHEN 'Mundo abierto' THEN SET edad = 18;
    END CASE;
END $$
DELIMITER ;


--  15
DROP PROCEDURE IF EXISTS ej15;
DELIMITER $$
CREATE PROCEDURE ej15(IN nom_plat VARCHAR(50), IN anio INT, OUT msg VARCHAR(150))
BEGIN
    DECLARE num INT;

    SELECT COUNT(*) INTO num
    FROM plataforma_juego pj
    INNER JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE p.nombre_plataforma = nom_plat
      AND pj.anio_lanzamiento <= anio;

    IF num = 0 THEN
        SET msg = CONCAT('No hay juegos para la plataforma ', nom_plat, ' antes del año ', anio);
    ELSE
        SET msg = CONCAT('Hay ', num, ' juegos');
    END IF;
END $$
DELIMITER ;


--  16 (con IF)
DROP PROCEDURE IF EXISTS ej16_if;
DELIMITER $$
CREATE PROCEDURE ej16_if(IN nom_juego VARCHAR(200), OUT msg VARCHAR(20))
BEGIN
    DECLARE num INT;

    SELECT COUNT(*) INTO num
    FROM juego j
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN plataforma_juego pj ON dj.id_desarrollador_juego = pj.id_desarrollador_juego
    WHERE j.nombre_juego = nom_juego;

    IF num <= 1 THEN
        SET msg = 'Pocas';
    ELSEIF num = 2 THEN
        SET msg = 'Algunas';
    ELSE
        SET msg = 'Muchas';
    END IF;
END $$
DELIMITER ;

--  16 (con CASE)
DROP PROCEDURE IF EXISTS ej16_case;
DELIMITER $$
CREATE PROCEDURE ej16_case(IN nom_juego VARCHAR(200), OUT msg VARCHAR(20))
BEGIN
    DECLARE num INT;

    SELECT COUNT(*) INTO num
    FROM juego j
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN plataforma_juego pj ON dj.id_desarrollador_juego = pj.id_desarrollador_juego
    WHERE j.nombre_juego = nom_juego;

    CASE num
        WHEN 0 THEN SET msg = 'Pocas';
        WHEN 1 THEN SET msg = 'Pocas';
        WHEN 2 THEN SET msg = 'Algunas';
        ELSE SET msg = 'Muchas';
    END CASE;
END $$
DELIMITER ;


--  17
ALTER TABLE juego ADD edad_recomendada INT;

DROP PROCEDURE IF EXISTS ej17;
DELIMITER $$
CREATE PROCEDURE ej17(IN nom_juego VARCHAR(200))
BEGIN
    DECLARE gen VARCHAR(50);
    DECLARE edad INT;

    SELECT g.nombre_genero INTO gen
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = nom_juego;

    IF gen = 'Estrategia' THEN
        SET edad = 7;
    ELSEIF gen = 'MOBA' THEN
        SET edad = 13;
    ELSEIF gen = 'ARPG' THEN
        SET edad = 16;
    ELSEIF gen = 'Mundo abierto' THEN
        SET edad = 18;
    END IF;

    UPDATE juego
    SET edad_recomendada = edad
    WHERE nombre_juego = nom_juego;
END $$
DELIMITER ;


--  18
DROP PROCEDURE IF EXISTS ej18;
DELIMITER $$
CREATE PROCEDURE ej18()
BEGIN
    SELECT nombre_juego, edad_recomendada,
           IF(edad_recomendada >= 18, 'Adultos', 'Otros') AS rango_edad
    FROM juego;
END $$
DELIMITER ;


--  19
DROP PROCEDURE IF EXISTS ej19;
DELIMITER $$
CREATE PROCEDURE ej19()
BEGIN
    SELECT j.nombre_juego, d.nombre_desarrollador, p.nombre_plataforma, pj.anio_lanzamiento,
           CASE
               WHEN pj.anio_lanzamiento <= 2015 THEN 'Antiguo'
               WHEN pj.anio_lanzamiento BETWEEN 2016 AND 2020 THEN 'Moderno'
               ELSE 'Nuevo'
           END AS rango_antiguedad
    FROM juego j
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    INNER JOIN plataforma_juego pj ON dj.id_desarrollador_juego = pj.id_desarrollador_juego
    INNER JOIN plataforma p ON pj.id_plataforma = p.id_plataforma;
END $$
DELIMITER ;


--  20
DROP PROCEDURE IF EXISTS ej20;
DELIMITER $$
CREATE PROCEDURE ej20(IN nom_des VARCHAR(100), IN nom_gen VARCHAR(50), OUT msg VARCHAR(200))
BEGIN
    DECLARE num_juegos INT;

    SELECT COUNT(*) INTO num_juegos
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = nom_des
      AND g.nombre_genero = nom_gen;

    SET msg = IF(num_juegos > 0,
        CONCAT('El desarrollador ', nom_des, ' ha creado ', num_juegos, ' juegos del género ', nom_gen),
        CONCAT('El desarrollador ', nom_des, ' no ha desarrollado ningún juego del género ', nom_gen)
    );
END $$
DELIMITER ;


--  21
DROP PROCEDURE IF EXISTS ej21;
DELIMITER $$
CREATE PROCEDURE ej21()
BEGIN
    SELECT nombre_juego, IFNULL(edad_recomendada, 99) AS edad_recomendada
    FROM juego;
END $$
DELIMITER ;


--  22
DROP PROCEDURE IF EXISTS ej22;
DELIMITER $$
CREATE PROCEDURE ej22(IN nom_juego VARCHAR(200))
BEGIN
    UPDATE juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    SET j.edad_recomendada = CASE g.nombre_genero
        WHEN 'Estrategia' THEN 7
        WHEN 'MOBA' THEN 13
        WHEN 'ARPG' THEN 16
        WHEN 'Mundo abierto' THEN 18
    END
    WHERE j.nombre_juego = nom_juego;
END $$
DELIMITER ;


--  23
DROP PROCEDURE IF EXISTS ej23;
DELIMITER $$
CREATE PROCEDURE ej23(IN nom_juego VARCHAR(200), IN edad INT)
BEGIN
    UPDATE juego
    SET edad_recomendada = edad
    WHERE nombre_juego = nom_juego
      AND edad_recomendada IS NULL;
END $$
DELIMITER ;


--  24
DROP PROCEDURE IF EXISTS ej24;
DELIMITER $$
CREATE PROCEDURE ej24(IN nom_gen VARCHAR(50))
BEGIN
    SELECT j.nombre_juego, NULLIF(g.nombre_genero, nom_gen) AS genero
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero;
END $$
DELIMITER ;