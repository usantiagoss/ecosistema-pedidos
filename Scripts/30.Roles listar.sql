DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Roles_Listar $$
CREATE PROCEDURE sp_Roles_Listar(
    IN p_nombre VARCHAR(50)
)
BEGIN
    SELECT
        id_role,
        nombre
    FROM roles
    WHERE
        p_nombre IS NULL
        OR TRIM(p_nombre) = ''
        OR nombre LIKE CONCAT('%', UPPER(TRIM(p_nombre)), '%')
    ORDER BY nombre ASC;
END $$

DELIMITER ;