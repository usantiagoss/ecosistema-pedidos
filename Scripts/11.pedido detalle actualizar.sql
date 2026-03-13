DELIMITER $$

DROP PROCEDURE IF EXISTS sp_PedidoDetalle_Actualizar $$
CREATE PROCEDURE sp_PedidoDetalle_Actualizar(
    IN p_id_detalle BIGINT,
    IN p_cantidad INT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_id_pedido BIGINT;
    DECLARE v_id_producto BIGINT;
    DECLARE v_estado VARCHAR(20);
    DECLARE v_precio DECIMAL(12,2);

    IF p_id_detalle IS NULL OR p_id_detalle <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_detalle es invalido.';
    END IF;

    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La cantidad debe ser mayor a cero.';
    END IF;

    SELECT id_pedido, id_producto
      INTO v_id_pedido, v_id_producto
    FROM pedido_detalle
    WHERE id_detalle = p_id_detalle
    LIMIT 1;

    IF v_id_pedido IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El detalle no existe.';
    END IF;

    SELECT estado
      INTO v_estado
    FROM pedidos
    WHERE id_pedido = v_id_pedido
    LIMIT 1;

    IF v_estado <> 'CREADO' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede actualizar un detalle de un pedido no editable.';
    END IF;

    SELECT precio
      INTO v_precio
    FROM productos
    WHERE id_producto = v_id_producto
    LIMIT 1;

    UPDATE pedido_detalle
    SET
        cantidad = p_cantidad,
        precio_unit = v_precio,
        subtotal = p_cantidad * v_precio
    WHERE id_detalle = p_id_detalle;

    CALL sp_PedidoDetalle_RecalcularTotal(v_id_pedido);

    CALL sp_AuditLog_Crear(
        'PEDIDO_DETALLE_ACTUALIZAR',
        p_actor_email,
        p_ip_origen,
        'pedido_detalle',
        CAST(p_id_detalle AS CHAR),
        JSON_OBJECT(
            'id_pedido', v_id_pedido,
            'id_producto', v_id_producto,
            'nueva_cantidad', p_cantidad,
            'precio_unit', v_precio
        )
    );

    SELECT
        1 AS resultado,
        'Detalle actualizado correctamente.' AS mensaje,
        p_id_detalle AS id_detalle;
END $$

DELIMITER ;