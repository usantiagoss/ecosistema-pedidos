DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Pedidos_ConfirmarTransaccion $$
CREATE PROCEDURE sp_Pedidos_ConfirmarTransaccion(
    IN p_id_pedido BIGINT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_estado VARCHAR(20);
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_detalles INT DEFAULT 0;

    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id_producto BIGINT;
    DECLARE v_cantidad INT;
    DECLARE v_stock_actual INT;

    DECLARE cur_detalle CURSOR FOR
        SELECT id_producto, cantidad
        FROM pedido_detalle
        WHERE id_pedido = p_id_pedido;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    START TRANSACTION;

    SELECT estado, total
      INTO v_estado, v_total
    FROM pedidos
    WHERE id_pedido = p_id_pedido
    FOR UPDATE;

    IF v_estado IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El pedido no existe.';
    END IF;

    IF v_estado <> 'CREADO' THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo se puede confirmar un pedido en estado CREADO.';
    END IF;

    SELECT COUNT(*)
      INTO v_detalles
    FROM pedido_detalle
    WHERE id_pedido = p_id_pedido;

    IF v_detalles = 0 THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El pedido no tiene productos.';
    END IF;

    CALL sp_PedidoDetalle_RecalcularTotal(p_id_pedido);

    SELECT total
      INTO v_total
    FROM pedidos
    WHERE id_pedido = p_id_pedido;

    IF v_total IS NULL OR v_total <= 0 THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El total del pedido no es valido.';
    END IF;

    OPEN cur_detalle;

    read_loop: LOOP
        FETCH cur_detalle INTO v_id_producto, v_cantidad;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT stock
          INTO v_stock_actual
        FROM productos
        WHERE id_producto = v_id_producto
        FOR UPDATE;

        IF v_stock_actual IS NULL THEN
            CLOSE cur_detalle;
            ROLLBACK;
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Uno de los productos del pedido no existe.';
        END IF;

        IF v_stock_actual < v_cantidad THEN
            CLOSE cur_detalle;
            ROLLBACK;
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock insuficiente para confirmar el pedido.';
        END IF;

        UPDATE productos
        SET stock = stock - v_cantidad
        WHERE id_producto = v_id_producto;
    END LOOP;

    CLOSE cur_detalle;

    UPDATE pedidos
    SET estado = 'PAGADO'
    WHERE id_pedido = p_id_pedido;

    CALL sp_AuditLog_Crear(
        'PEDIDO_CONFIRMAR_TRANSACCION',
        p_actor_email,
        p_ip_origen,
        'pedidos',
        CAST(p_id_pedido AS CHAR),
        JSON_OBJECT(
            'estado_nuevo', 'PAGADO',
            'total', v_total,
            'cantidad_detalles', v_detalles
        )
    );

    COMMIT;

    SELECT
        1 AS resultado,
        'Pedido confirmado correctamente.' AS mensaje,
        p_id_pedido AS id_pedido,
        v_total AS total;
END $$

DELIMITER ;