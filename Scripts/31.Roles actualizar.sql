DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Roles_Actualizar $$
CREATE PROCEDURE sp_Roles_Actualizar(
    IN p_id_role INT,
    IN p_nombre VARCHAR(50),
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_nombre_anterior VARCHAR(50);

    IF p_id_role IS NULL OR p_id_role <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_role es invalido.';
    END IF;

    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nombre del rol es obligatorio.';
    END IF;

    SELECT COUNT(*), MAX(nombre)
      INTO v_existe, v_nombre_anterior
    FROM roles
    WHERE id_role = p_id_role;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El rol no existe.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM roles
        WHERE UPPER(TRIM(nombre)) = UPPER(TRIM(p_nombre))
          AND id_role <> p_id_role
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ya existe otro rol con ese nombre.';
    END IF;

    UPDATE roles
    SET nombre = UPPER(TRIM(p_nombre))
    WHERE id_role = p_id_role;

    CALL sp_AuditLog_Crear(
        'ROL_ACTUALIZAR',
        p_actor_email,
        p_ip_origen,
        'roles',
        CAST(p_id_role AS CHAR),
        JSON_OBJECT(
            'nombre_anterior', v_nombre_anterior,
            'nombre_nuevo', UPPER(TRIM(p_nombre))
        )
    );

    SELECT
        1 AS resultado,
        'Rol actualizado correctamente.' AS mensaje,
        p_id_role AS id_role;
END $$

DELIMITER ;