DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Usuarios_ObtenerPorId $$
CREATE PROCEDURE sp_Usuarios_ObtenerPorId(
    IN p_id_usuario BIGINT
)
BEGIN
    IF p_id_usuario IS NULL OR p_id_usuario <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_usuario es invalido.';
    END IF;

    SELECT
        u.id_usuario,
        u.email,
        u.nombre,
        u.id_role,
        r.nombre AS rol,
        u.activo,
        DATE_FORMAT(u.creado_en,'%Y-%m-%dT%H:%i:%s') AS creado_en,
        DATE_FORMAT(u.actualizado_en,'%Y-%m-%dT%H:%i:%s') AS actualizado_en
    FROM usuarios u
    INNER JOIN roles r
        ON r.id_role = u.id_role
    WHERE u.id_usuario = p_id_usuario;
END $$

DELIMITER ;