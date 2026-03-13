DELIMITER $$

DROP PROCEDURE IF EXISTS sp_PedidoDetalle_Crear $$
CREATE PROCEDURE sp_PedidoDetalle_Crear(
    IN p_id_pedido BIGINT,
    IN p_id_producto BIGINT,
    IN p_cantidad INT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_estado VARCHAR(20);
    DECLARE v_precio DECIMAL(12,2);
    DECLARE v_activo TINYINT;
    DECLARE v_id_detalle BIGINT;

    IF p_id_pedido IS NULL OR p_id_pedido <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_pedido es invalido.';
    END IF;

    IF p_id_producto IS NULL OR p_id_producto <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_producto es invalido.';
    END IF;

    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La cantidad debe ser mayor a cero.';
    END IF;

    SELECT estado
      INTO v_estado
    FROM pedidos
    WHERE id_pedido = p_id_pedido
    LIMIT 1;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El pedido no existe.';
    END IF;

    IF v_estado <> 'CREADO' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede agregar detalle a un pedido no editable.';
    END IF;

    SELECT precio, activo
      INTO v_precio, v_activo
    FROM productos
    WHERE id_producto = p_id_producto
    LIMIT 1;

    IF v_precio IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto no existe.';
    END IF;

    IF v_activo <> 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto no esta activo.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM pedido_detalle
        WHERE id_pedido = p_id_pedido
          AND id_producto = p_id_producto
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto ya existe en el detalle del pedido.';
    END IF;

    INSERT INTO pedido_detalle (
        id_pedido,
        id_producto,
        cantidad,
        precio_unit,
        subtotal
    )
    VALUES (
        p_id_pedido,
        p_id_producto,
        p_cantidad,
        v_precio,
        p_cantidad * v_precio
    );

    SET v_id_detalle = LAST_INSERT_ID();

    CALL sp_PedidoDetalle_RecalcularTotal(p_id_pedido);

    CALL sp_AuditLog_Crear(
        'PEDIDO_DETALLE_CREAR',
        p_actor_email,
        p_ip_origen,
        'pedido_detalle',
        CAST(v_id_detalle AS CHAR),
        JSON_OBJECT(
            'id_pedido', p_id_pedido,
            'id_producto', p_id_producto,
            'cantidad', p_cantidad,
            'precio_unit', v_precio
        )
    );

    SELECT
        1 AS resultado,
        'Detalle agregado correctamente.' AS mensaje,
        v_id_detalle AS id_detalle;
END $$

DELIMITER ;