DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Productos_ActualizarStock $$
CREATE PROCEDURE sp_Productos_ActualizarStock(
    IN p_id_producto BIGINT,
    IN p_stock INT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_stock_anterior INT;

    IF p_id_producto IS NULL OR p_id_producto <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_producto es invalido.';
    END IF;

    IF p_stock IS NULL OR p_stock < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El stock es invalido.';
    END IF;

    SELECT COUNT(*), IFNULL(MAX(stock), 0)
      INTO v_existe, v_stock_anterior
    FROM productos
    WHERE id_producto = p_id_producto;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto no existe.';
    END IF;

    UPDATE productos
    SET stock = p_stock
    WHERE id_producto = p_id_producto;

    CALL sp_AuditLog_Crear(
        'PRODUCTO_ACTUALIZAR_STOCK',
        p_actor_email,
        p_ip_origen,
        'productos',
        CAST(p_id_producto AS CHAR),
        JSON_OBJECT(
            'stock_anterior', v_stock_anterior,
            'stock_nuevo', p_stock
        )
    );

    SELECT
        1 AS resultado,
        'Stock actualizado correctamente.' AS mensaje,
        p_id_producto AS id_producto;
END $$

DELIMITER ;