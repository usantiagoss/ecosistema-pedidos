DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Usuarios_Crear $$
CREATE PROCEDURE sp_Usuarios_Crear(
    IN p_email VARCHAR(150),
    IN p_pass_hash VARCHAR(255),
    IN p_nombre VARCHAR(120),
    IN p_id_role INT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_id_usuario BIGINT;

    IF p_email IS NULL OR TRIM(p_email) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El email es obligatorio.';
    END IF;

    IF p_pass_hash IS NULL OR TRIM(p_pass_hash) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El password hash es obligatorio.';
    END IF;

    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nombre es obligatorio.';
    END IF;

    IF p_id_role IS NULL OR p_id_role <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El rol es obligatorio.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM usuarios
        WHERE UPPER(email) = UPPER(TRIM(p_email))
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ya existe un usuario con ese email.';
    END IF;

    INSERT INTO usuarios(
        email,
        pass_hash,
        nombre,
        id_role,
        activo
    )
    VALUES(
        LOWER(TRIM(p_email)),
        p_pass_hash,
        TRIM(p_nombre),
        p_id_role,
        1
    );

    SET v_id_usuario = LAST_INSERT_ID();

    CALL sp_AuditLog_Crear(
        'USUARIO_CREAR',
        p_actor_email,
        p_ip_origen,
        'usuarios',
        CAST(v_id_usuario AS CHAR),
        JSON_OBJECT(
            'email', LOWER(TRIM(p_email)),
            'nombre', TRIM(p_nombre),
            'id_role', p_id_role
        )
    );

    SELECT
        1 AS resultado,
        'Usuario creado correctamente.' AS mensaje,
        v_id_usuario AS id_usuario;
END $$

DELIMITER ;