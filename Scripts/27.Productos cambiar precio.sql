DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Productos_ActualizarPrecio $$
CREATE PROCEDURE sp_Productos_ActualizarPrecio(
    IN p_id_producto BIGINT,
    IN p_precio DECIMAL(12,2),
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_precio_anterior DECIMAL(12,2);

    IF p_id_producto IS NULL OR p_id_producto <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_producto es invalido.';
    END IF;

    IF p_precio IS NULL OR p_precio < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El precio es invalido.';
    END IF;

    SELECT COUNT(*), IFNULL(MAX(precio), 0)
      INTO v_existe, v_precio_anterior
    FROM productos
    WHERE id_producto = p_id_producto;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto no existe.';
    END IF;

    UPDATE productos
    SET precio = p_precio
    WHERE id_producto = p_id_producto;

    CALL sp_AuditLog_Crear(
        'PRODUCTO_ACTUALIZAR_PRECIO',
        p_actor_email,
        p_ip_origen,
        'productos',
        CAST(p_id_producto AS CHAR),
        JSON_OBJECT(
            'precio_anterior', v_precio_anterior,
            'precio_nuevo', p_precio
        )
    );

    SELECT
        1 AS resultado,
        'Precio actualizado correctamente.' AS mensaje,
        p_id_producto AS id_producto;
END $$

DELIMITER ;