DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Roles_ObtenerPorId $$
CREATE PROCEDURE sp_Roles_ObtenerPorId(
    IN p_id_role INT
)
BEGIN
    IF p_id_role IS NULL OR p_id_role <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_role es invalido.';
    END IF;

    SELECT
        id_role,
        nombre
    FROM roles
    WHERE id_role = p_id_role;
END $$

DELIMITER ;