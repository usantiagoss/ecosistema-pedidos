DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Usuarios_Actualizar $$
CREATE PROCEDURE sp_Usuarios_Actualizar(
    IN p_id_usuario BIGINT,
    IN p_email VARCHAR(150),
    IN p_nombre VARCHAR(120),
    IN p_id_role INT,
    IN p_activo TINYINT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_email_anterior VARCHAR(150);

    IF p_id_usuario IS NULL OR p_id_usuario <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Usuario invalido.';
    END IF;

    IF EXISTS(
        SELECT 1
        FROM usuarios
        WHERE email = LOWER(TRIM(p_email))
        AND id_usuario <> p_id_usuario
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El email ya esta registrado.';
    END IF;

    SELECT email
    INTO v_email_anterior
    FROM usuarios
    WHERE id_usuario = p_id_usuario;

    UPDATE usuarios
    SET
        email = LOWER(TRIM(p_email)),
        nombre = TRIM(p_nombre),
        id_role = p_id_role,
        activo = p_activo
    WHERE id_usuario = p_id_usuario;

    CALL sp_AuditLog_Crear(
        'USUARIO_ACTUALIZAR',
        p_actor_email,
        p_ip_origen,
        'usuarios',
        CAST(p_id_usuario AS CHAR),
        JSON_OBJECT(
            'email_anterior', v_email_anterior,
            'email_nuevo', LOWER(TRIM(p_email)),
            'rol', p_id_role,
            'activo', p_activo
        )
    );

    SELECT
        1 AS resultado,
        'Usuario actualizado correctamente.' AS mensaje;
END $$

DELIMITER ;