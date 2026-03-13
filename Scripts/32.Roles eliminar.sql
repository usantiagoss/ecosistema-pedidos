DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Roles_Eliminar $$
CREATE PROCEDURE sp_Roles_Eliminar(
    IN p_id_role INT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_usuarios_asociados INT DEFAULT 0;
    DECLARE v_nombre VARCHAR(50);

    IF p_id_role IS NULL OR p_id_role <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_role es invalido.';
    END IF;

    SELECT COUNT(*), MAX(nombre)
      INTO v_existe, v_nombre
    FROM roles
    WHERE id_role = p_id_role;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El rol no existe.';
    END IF;

    SELECT COUNT(*)
      INTO v_usuarios_asociados
    FROM usuarios
    WHERE id_role = p_id_role;

    IF v_usuarios_asociados > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede eliminar el rol porque esta asignado a usuarios.';
    END IF;

    DELETE FROM roles
    WHERE id_role = p_id_role;

    CALL sp_AuditLog_Crear(
        'ROL_ELIMINAR',
        p_actor_email,
        p_ip_origen,
        'roles',
        CAST(p_id_role AS CHAR),
        JSON_OBJECT(
            'nombre', v_nombre
        )
    );

    SELECT
        1 AS resultado,
        'Rol eliminado correctamente.' AS mensaje,
        p_id_role AS id_role;
END $$

DELIMITER ;