DELIMITER $$

DROP PROCEDURE IF EXISTS sp_LoginUsuario $$
CREATE PROCEDURE sp_LoginUsuario(
    IN p_nombre VARCHAR(120),
    IN p_password VARCHAR(255),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_id_usuario BIGINT;
    DECLARE v_email VARCHAR(150);
    DECLARE v_pass_hash VARCHAR(255);
    DECLARE v_id_role INT;
    DECLARE v_rol VARCHAR(50);
    DECLARE v_intentos INT;
    DECLARE v_bloqueado TINYINT;

    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nombre es obligatorio.';
    END IF;

    IF p_password IS NULL OR TRIM(p_password) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La contraseña es obligatoria.';
    END IF;

    SELECT
        u.id_usuario,
        u.email,
        u.pass_hash,
        u.id_role,
        r.nombre,
        u.intentos_fallidos,
        u.bloqueado
    INTO
        v_id_usuario,
        v_email,
        v_pass_hash,
        v_id_role,
        v_rol,
        v_intentos,
        v_bloqueado
    FROM usuarios u
    INNER JOIN roles r
        ON r.id_role = u.id_role
    WHERE TRIM(u.nombre) = TRIM(p_nombre)
    LIMIT 1;

    IF v_id_usuario IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Usuario no existe.';
    END IF;

    IF v_bloqueado = 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Usuario bloqueado. Contacte al administrador.';
    END IF;

    IF v_pass_hash = SHA2(TRIM(p_password),256) THEN

        UPDATE usuarios
        SET intentos_fallidos = 0
        WHERE id_usuario = v_id_usuario;

        CALL sp_AuditLog_Crear(
            'LOGIN_EXITOSO',
            v_email,
            p_ip_origen,
            'usuarios',
            CAST(v_id_usuario AS CHAR),
            JSON_OBJECT(
                'nombre', p_nombre,
                'rol', v_rol
            )
        );

        SELECT
            1 AS resultado,
            'Inicio de sesion correcto.' AS mensaje,
            v_id_usuario AS id_usuario,
            v_email AS email,
            p_nombre AS nombre,
            v_id_role AS id_role,
            v_rol AS rol;

    ELSE

        SET v_intentos = v_intentos + 1;

        UPDATE usuarios
        SET intentos_fallidos = v_intentos
        WHERE id_usuario = v_id_usuario;

        CALL sp_AuditLog_Crear(
            'LOGIN_FALLIDO',
            v_email,
            p_ip_origen,
            'usuarios',
            CAST(v_id_usuario AS CHAR),
            JSON_OBJECT(
                'intento', v_intentos
            )
        );

        IF v_intentos >= 5 THEN

            UPDATE usuarios
            SET bloqueado = 1
            WHERE id_usuario = v_id_usuario;

            CALL sp_AuditLog_Crear(
                'USUARIO_BLOQUEADO',
                v_email,
                p_ip_origen,
                'usuarios',
                CAST(v_id_usuario AS CHAR),
                JSON_OBJECT(
                    'motivo','demasiados intentos fallidos'
                )
            );

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Usuario bloqueado por demasiados intentos.';

        ELSE

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Credenciales incorrectas.';

        END IF;

    END IF;

END $$

DELIMITER ;