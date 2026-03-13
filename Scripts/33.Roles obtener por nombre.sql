DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Roles_ObtenerPorNombre $$
CREATE PROCEDURE sp_Roles_ObtenerPorNombre(
    IN p_nombre VARCHAR(50)
)
BEGIN
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nombre del rol es obligatorio.';
    END IF;

    SELECT
        id_role,
        nombre
    FROM roles
    WHERE UPPER(TRIM(nombre)) = UPPER(TRIM(p_nombre))
    LIMIT 1;
END $$

DELIMITER ;