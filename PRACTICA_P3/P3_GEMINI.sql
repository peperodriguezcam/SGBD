-- ==============================================================================
-- ASIGNATURA: Administración de Sistemas Gestores de Bases de Datos (ASGBD)
-- CICLO: 2º CFGS ASIR
-- PRÁCTICA 3: Creación de usuarios, vistas, roles y políticas de seguridad
-- DESCRIPCIÓN: Script integral para endurecimiento de directivas de acceso,
--              creación de roles, vistas enmascaradas, control de integridad
--              con WITH CHECK OPTION y auditoría en MariaDB / MySQL.
-- ==============================================================================

-- Seleccionamos la base de datos de trabajo
USE tienda_informatica;


-- ==============================================================================
-- TAREA 1: Creación de usuarios y políticas de conexión y caducidad
-- ==============================================================================

-- 1.1. Creación de la cuenta 'gestor_tienda'@'localhost'
-- Requisitos para que la contraseña sea considerada segura en entornos profesionales:
-- - Longitud mínima de 12 caracteres.
-- - Uso combinado de letras mayúsculas, minúsculas, números y símbolos especiales.
-- - Ausencia de patrones predecibles o información personal.
CREATE USER 'gestor_tienda'@'localhost' IDENTIFIED BY 'Gestor#2026_Secure!';

-- Creación del usuario 'auditor_externo' con acceso desde cualquier IP de la red (comodín '%')[cite: 7]
CREATE USER 'auditor_externo'@'%' IDENTIFIED BY 'AuditorPass*2026_Ext';


-- 1.2. Directiva de caducidad de credenciales para 'auditor_externo'
-- Obliga a restablecer la contraseña cada 30 días para evitar brechas por credenciales estáticas[cite: 3, 9].
ALTER USER 'auditor_externo'@'%' PASSWORD EXPIRE INTERVAL 30 DAY;


-- 1.3. Directiva de control de sesión para 'gestor_tienda'
-- Restricción técnica para limitar el tiempo de vida activo o inactividad de la sesión.
-- Nota en MariaDB/MySQL: Se configura a nivel de recursos del usuario o mediante variables globales de inactividad (wait_timeout)[cite: 9].
-- Limitación de conexiones simultáneas o tiempo de sesión si el SGBD lo soporta por perfil/recurso:
ALTER USER 'gestor_tienda'@'localhost' CONNECTION_LIMIT 3;
-- Para asegurar el cierre por inactividad a 1 hora (3600 segundos) a nivel global o de sesión[cite: 9]:
SET GLOBAL wait_timeout = 3600;
SET GLOBAL interactive_timeout = 3600;



-- ==============================================================================
-- TAREA 2: Creación y asignación de roles
-- ==============================================================================

-- 2.1. Definición del rol operativo
CREATE ROLE 'rol_consultor';


-- 2.2. Concesión de privilegios de solo lectura sobre toda la base de datos al rol
GRANT SELECT ON tienda_informatica.* TO 'rol_consultor';


-- 2.3. Asignación del rol al usuario 'auditor_externo' y configuración como rol por defecto
GRANT 'rol_consultor' TO 'auditor_externo'@'%';

-- Establecer el rol por defecto para que se active automáticamente al iniciar sesión[cite: 11]
SET DEFAULT ROLE 'rol_consultor' FOR 'auditor_externo'@'%';



-- ==============================================================================
-- TAREA 3: Seguridad mediante Vistas y Privilegios Granulares
-- ==============================================================================

-- 3.1. Creación de la vista de enmascaramiento (ocultando salarios)[cite: 12]
CREATE VIEW v_tecnicos_activos AS
SELECT id, nombre, especialidad 
FROM tecnicos;


-- 3.2. Concesión de privilegio granular exclusivo sobre la vista al gestor
GRANT SELECT ON tienda_informatica.v_tecnicos_activos TO 'gestor_tienda'@'localhost';
FLUSH PRIVILEGES;


-- 3.3. Prueba de denegación (Explicación técnica):
-- Si el usuario 'gestor_tienda'@'localhost' ejecuta:
-- SELECT * FROM tecnicos;
-- El SGBD devolverá un error de permisos del tipo: 
-- "ERROR 1142 (42000): SELECT command denied to user 'gestor_tienda'@'localhost' for table 'tecnicos'"
-- Esto ocurre porque el principio de seguridad deniega el acceso directo a la tabla base, 
-- obligando al usuario a utilizar únicamente la vista autorizada `v_tecnicos_activos`.



-- ==============================================================================
-- TAREA 4: Consistencia y control con WITH CHECK OPTION
-- ==============================================================================

-- 4.1. Creación de la vista con restricción de dominio y CHECK OPTION[cite: 14]
CREATE VIEW v_articulos_gama_baja AS
SELECT id, nombre, precio, fabricante_id 
FROM articulos
WHERE precio <= 50.00
WITH CHECK OPTION;


-- 4.2. Demostración técnica ante una inserción inválida (Precio = 75.00):
-- Si se intenta ejecutar:
-- INSERT INTO v_articulos_gama_baja (id, nombre, precio, fabricante_id) VALUES (101, 'Teclado Mecánico Pro', 75.00, 1);
-- El SGBD rechazará la operación inmediatamente devolviendo un error del tipo:
-- "ERROR 1369 (HY000): CHECK OPTION failed 'tienda_informatica.v_articulos_gama_baja'"
-- Razón técnica: La cláusula `WITH CHECK OPTION` evalúa que los datos insertados o actualizados 
-- a través de la vista cumplan obligatoriamente con la condición del WHERE (`precio <= 50.00`). 
-- Al valer 75.00, viola la regla lógica de la vista y protege la tabla base de inconsistencias.



-- ==============================================================================
-- TAREA 5: Auditoría, Resolución de Incidencias y Reflexión Crítica
-- ==============================================================================

-- 5.1. Sentencia SQL para auditar los privilegios efectivos y roles de 'auditor_externo':
SHOW GRANTS FOR 'auditor_externo'@'%';

-- Para comprobar los roles activos en la sesión actual del usuario:
-- SELECT CURRENT_ROLE();


-- 5.2. Reflexión sobre el Principio de Mínimo Privilegio:
-- Otorgar `ALL PRIVILEGES` a usuarios finales o aplicaciones web es una mala práctica crítica 
-- porque si la aplicación sufre una vulnerabilidad de tipo **Inyección SQL (SQL Injection)**, 
-- el atacante no solo podrá leer los datos de la consulta vulnerable, sino que heredará 
-- privilegios administrativos (como DROP TABLE, DELETE, o GRANT), permitiéndole destruir la 
-- base de datos completa, crear puertas traseras (backdoors) o robar credenciales del sistema. 
-- El principio de mínimo privilegio limita el daño al estrictamente necesario para la labor operativa.


-- 5.3. Análisis de comportamiento si se elimina la cláusula WITH CHECK OPTION:
-- Si un analista elimina `WITH CHECK OPTION` buscando optimizar el rendimiento, introduce 
-- una **vulnerabilidad lógica grave** conocida como inserción fuera de rango (Dirty / Invisible Insert). 
-- Permitiría insertar un artículo con precio de 75.00 € a través de la vista `v_articulos_gama_baja`. 
-- El registro se guardaría de forma silenciosa en la tabla base `articulos`, pero **desaparecería 
-- instantáneamente de la vista** (ya que esta filtra `precio <= 50.00`). Esto genera 
-- inconsistencias de datos, registros huérfanos lógicos y pérdida de control sobre los filtros del negocio.