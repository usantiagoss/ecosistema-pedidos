DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Pedidos_Confirmar $$
CREATE PROCEDURE sp_Pedidos_Confirmar(
    IN p_id_pedido BIGINT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_estado VARCHAR(20);
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_detalles INT DEFAULT 0;

    IF p_id_pedido IS NULL OR p_id_pedido <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_pedido es invalido.';
    END IF;

    SELECT estado, total
      INTO v_estado, v_total
    FROM pedidos
    WHERE id_pedido = p_id_pedido
    LIMIT 1;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El pedido no existe.';
    END IF;

    IF v_estado <> 'CREADO' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo se puede confirmar un pedido en estado CREADO.';
    END IF;

    SELECT COUNT(*)
      INTO v_detalles
    FROM pedido_detalle
    WHERE id_pedido = p_id_pedido;

    IF v_detalles = 0 OR v_total <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El pedido no tiene detalle o total valido.';
    END IF;

    UPDATE pedidos
    SET estado = 'PAGADO'
    WHERE id_pedido = p_id_pedido;

    CALL sp_AuditLog_Crear(
        'PEDIDO_CONFIRMAR',
        p_actor_email,
        p_ip_origen,
        'pedidos',
        CAST(p_id_pedido AS CHAR),
        JSON_OBJECT(
            'estado_anterior', 'CREADO',
            'estado_nuevo', 'PAGADO',
            'total', v_total,
            'detalles', v_detalles
        )
    );

    SELECT
        1 AS resultado,
        'Pedido confirmado correctamente.' AS mensaje,
        p_id_pedido AS id_pedido;
END $$

DELIMITER ;