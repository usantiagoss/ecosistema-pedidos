DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Usuarios_Desactivar $$
CREATE PROCEDURE sp_Usuarios_Desactivar(
    IN p_id_usuario BIGINT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    UPDATE usuarios
    SET activo = 0
    WHERE id_usuario = p_id_usuario;

    CALL sp_AuditLog_Crear(
        'USUARIO_DESACTIVAR',
        p_actor_email,
        p_ip_origen,
        'usuarios',
        CAST(p_id_usuario AS CHAR),
        JSON_OBJECT(
            'activo_nuevo',0
        )
    );

    SELECT
        1 AS resultado,
        'Usuario desactivado.';
END $$

DELIMITER ;