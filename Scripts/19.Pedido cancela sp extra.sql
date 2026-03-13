DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Pedidos_Cancelar $$
CREATE PROCEDURE sp_Pedidos_Cancelar(
    IN p_id_pedido BIGINT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_estado VARCHAR(20);

    IF p_id_pedido IS NULL OR p_id_pedido <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_pedido es invalido.';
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
        SET MESSAGE_TEXT = 'Solo se puede cancelar un pedido en estado CREADO.';
    END IF;

    UPDATE pedidos
    SET estado = 'CANCELADO'
    WHERE id_pedido = p_id_pedido;

    CALL sp_AuditLog_Crear(
        'PEDIDO_CANCELAR',
        p_actor_email,
        p_ip_origen,
        'pedidos',
        CAST(p_id_pedido AS CHAR),
        JSON_OBJECT(
            'estado_anterior', 'CREADO',
            'estado_nuevo', 'CANCELADO'
        )
    );

    SELECT
        1 AS resultado,
        'Pedido cancelado correctamente.' AS mensaje,
        p_id_pedido AS id_pedido;
END $$

DELIMITER ;