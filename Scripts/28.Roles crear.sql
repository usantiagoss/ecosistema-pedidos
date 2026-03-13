DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Roles_Crear $$
CREATE PROCEDURE sp_Roles_Crear(
    IN p_nombre VARCHAR(50),
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_id_role INT;

    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nombre del rol es obligatorio.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM roles
        WHERE UPPER(TRIM(nombre)) = UPPER(TRIM(p_nombre))
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ya existe un rol con ese nombre.';
    END IF;

    INSERT INTO roles(nombre)
    VALUES (UPPER(TRIM(p_nombre)));

    SET v_id_role = LAST_INSERT_ID();

    CALL sp_AuditLog_Crear(
        'ROL_CREAR',
        p_actor_email,
        p_ip_origen,
        'roles',
        CAST(v_id_role AS CHAR),
        JSON_OBJECT(
            'nombre', UPPER(TRIM(p_nombre))
        )
    );

    SELECT
        1 AS resultado,
        'Rol creado correctamente.' AS mensaje,
        v_id_role AS id_role;
END $$

DELIMITER ;