-- PEPE RODRIGUEZ CAMARENA
-- PRACTICA 3 DE ASGBD & 05/11/2026

-- TAREA 1. CREACION DE USUARIOS Y POLITICAS 
-- 1. CREACION DE CUENTAS
CREATE USER 'gestor_tienda'@'localhost' IDENTIFIED BY 'gEsTor2026!';

CREATE USER 'auditor_externo'@'%' IDENTIFIED BY '2026aUdItOr_';
-- Los requisitos que pongo en las contrasenhas son: 
--        Tener mas de 8 caracteres
--        Contenga mayusculas y minusculas
--        Contenga algun caracter especial

-- 2. DIRECTIVA DE CADUCIDAD DE CREDENCIALES
ALTER USER 'auditor_externo'@'%' PASSWORD EXPIRE INTERVAL 30 DAY;

-- 3. DIRECTIVA DE CONTROL DE SESION
SET GLOBAL wait_timeout = 3600



-- TAREA 2. CREACION Y ASIGNACION DE ROLES
-- 1. DEFINICION DE ROL OPERATIVO 
CREATE ROLE 'rol_consultor';

-- 2. CONCESION DE PRIVILEGIOS AL ROL
GRANT SELECT ON tecnicos TO 'rol_consultor';

-- 3. ASIGNACION Y ROL POR DEFECTO
GRANT 'rol_consultor' TO 'auditor_externo'@'%';



-- TAREA 3. SEGURIDAD MEDIANTE VISTAS Y PRIVILEGIOS GRANULARES
-- 1. CREACION DE LA VISTA DE ENMASCARAMIENTO
CREATE VIEW v_tecnicos_activos AS SELECT nombre, especialidad FROM tecnicos;

-- 2. PRIVILEGIO GRANULAR
GRANT SELECT ON tienda_informatica.v_tecnicos_activos TO 'gestor_tienda'@'localhost';

-- 3. PRUEBA DE DENEGACIÓN
-- Da un fallo de permisos si ejecuta el gestor_tienda haciendo un select


-- TAREA 4. CONSISTENCISA Y CONTROL CON WITH CHECK OPTION
-- 1. VISTA CON RESTRICCION DE DOMINIO
CREATE VIEW v_articulos_gama_baja AS 
SELECT id, nombre, precio, fabricante_id FROM articulos
WHERE precio <= 50.00
WITH CHECK OPTION;

-- 2. DEMOSTRACION TECNICA 
-- Si pone 75 está "violando" la regla de la vista de que el precio sea inferior o igual que 50



-- TAREA 5. AUDITORIA, RESOLUCION DE INCIDENCIAS Y REFLEXION CRITICA
-- 1. AUDITORIA DE PRIVILEGIOS EFECTIVOS
SELECT * FROM USER_SYS_PRIVS;

-- 2. REFLEXION SOBRE EL PRINCIPIO DE MINIMO PRIVILEGIO
-- Si damos todos los privilegios es peligroso ya que el atacante obtiene el control total de las BD

-- 3. ANALISIS DE COMPORTAMIENTO DEL CHECK OPTION
-- Si quitamos with check option es un error ya que permite insertar registros qu no cumplen el filtro