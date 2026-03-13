DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Productos_Activar $$
CREATE PROCEDURE sp_Productos_Activar(
    IN p_id_producto BIGINT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;

    IF p_id_producto IS NULL OR p_id_producto <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_producto es invalido.';
    END IF;

    SELECT COUNT(*)
      INTO v_existe
    FROM productos
    WHERE id_producto = p_id_producto;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto no existe.';
    END IF;

    UPDATE productos
    SET activo = 1
    WHERE id_producto = p_id_producto;

    CALL sp_AuditLog_Crear(
        'PRODUCTO_ACTIVAR',
        p_actor_email,
        p_ip_origen,
        'productos',
        CAST(p_id_producto AS CHAR),
        JSON_OBJECT(
            'activo_nuevo', 1
        )
    );

    SELECT
        1 AS resultado,
        'Producto activado correctamente.' AS mensaje,
        p_id_producto AS id_producto;
END $$

DELIMITER ;