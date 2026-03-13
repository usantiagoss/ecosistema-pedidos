DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Usuarios_Desbloquear $$
CREATE PROCEDURE sp_Usuarios_Desbloquear(
    IN p_id_usuario BIGINT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN

    UPDATE usuarios
    SET
        bloqueado = 0,
        intentos_fallidos = 0
    WHERE id_usuario = p_id_usuario;

    CALL sp_AuditLog_Crear(
        'USUARIO_DESBLOQUEADO',
        p_actor_email,
        p_ip_origen,
        'usuarios',
        CAST(p_id_usuario AS CHAR),
        JSON_OBJECT(
            'accion','desbloqueo manual'
        )
    );

    SELECT
        1 AS resultado,
        'Usuario desbloqueado correctamente.';

END $$

DELIMITER ;