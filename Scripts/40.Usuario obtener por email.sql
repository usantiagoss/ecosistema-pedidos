DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Usuarios_ObtenerPorEmail $$
CREATE PROCEDURE sp_Usuarios_ObtenerPorEmail(
    IN p_email VARCHAR(150)
)
BEGIN
    SELECT
        u.id_usuario,
        u.email,
        u.pass_hash,
        u.nombre,
        u.id_role,
        r.nombre AS rol,
        u.activo
    FROM usuarios u
    INNER JOIN roles r
        ON r.id_role = u.id_role
    WHERE u.email = LOWER(TRIM(p_email))
    LIMIT 1;
END $$

DELIMITER ;