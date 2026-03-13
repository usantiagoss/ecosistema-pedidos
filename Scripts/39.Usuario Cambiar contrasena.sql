DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Usuarios_CambiarPassword $$
CREATE PROCEDURE sp_Usuarios_CambiarPassword(
    IN p_id_usuario BIGINT,
    IN p_pass_hash VARCHAR(255),
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    UPDATE usuarios
    SET pass_hash = p_pass_hash
    WHERE id_usuario = p_id_usuario;

    CALL sp_AuditLog_Crear(
        'USUARIO_CAMBIAR_PASSWORD',
        p_actor_email,
        p_ip_origen,
        'usuarios',
        CAST(p_id_usuario AS CHAR),
        JSON_OBJECT(
            'password_modificado',1
        )
    );

    SELECT
        1 AS resultado,
        'Password actualizado.';
END $$

DELIMITER ;