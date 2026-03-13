DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Usuarios_Listar $$
CREATE PROCEDURE sp_Usuarios_Listar(
    IN p_busqueda VARCHAR(150),
    IN p_activo TINYINT,
    IN p_id_role INT
)
BEGIN
    SELECT
        u.id_usuario,
        u.email,
        u.nombre,
        u.id_role,
        r.nombre AS rol,
        u.activo,
        DATE_FORMAT(u.creado_en,'%Y-%m-%dT%H:%i:%s') AS creado_en
    FROM usuarios u
    INNER JOIN roles r
        ON r.id_role = u.id_role
    WHERE
        (
            p_busqueda IS NULL OR TRIM(p_busqueda) = ''
            OR u.email LIKE CONCAT('%',TRIM(p_busqueda),'%')
            OR u.nombre LIKE CONCAT('%',TRIM(p_busqueda),'%')
        )
        AND (p_activo IS NULL OR u.activo = p_activo)
        AND (p_id_role IS NULL OR u.id_role = p_id_role)
    ORDER BY u.id_usuario DESC;
END $$

DELIMITER ;