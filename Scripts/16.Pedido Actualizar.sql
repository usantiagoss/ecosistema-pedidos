DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Pedidos_ActualizarEstado $$
CREATE PROCEDURE sp_Pedidos_ActualizarEstado(
    IN p_id_pedido BIGINT,
    IN p_nuevo_estado VARCHAR(20),
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_estado_actual VARCHAR(20);
    DECLARE v_total DECIMAL(12,2);

    IF p_id_pedido IS NULL OR p_id_pedido <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_pedido es invalido.';
    END IF;

    IF p_nuevo_estado IS NULL OR TRIM(p_nuevo_estado) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nuevo estado es obligatorio.';
    END IF;

    SET p_nuevo_estado = UPPER(TRIM(p_nuevo_estado));

    SELECT estado, total
      INTO v_estado_actual, v_total
    FROM pedidos
    WHERE id_pedido = p_id_pedido
    LIMIT 1;

    IF v_estado_actual IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El pedido no existe.';
    END IF;

    IF p_nuevo_estado NOT IN ('CREADO', 'PAGADO', 'CANCELADO', 'ENVIADO') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Estado no valido.';
    END IF;

    IF v_estado_actual = p_nuevo_estado THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El pedido ya tiene ese estado.';
    END IF;

    IF p_nuevo_estado = 'PAGADO' AND v_total <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede pagar un pedido sin detalles.';
    END IF;

    IF NOT (
        (v_estado_actual = 'CREADO' AND p_nuevo_estado IN ('PAGADO', 'CANCELADO'))
        OR
        (v_estado_actual = 'PAGADO' AND p_nuevo_estado = 'ENVIADO')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transicion de estado no permitida.';
    END IF;

    UPDATE pedidos
    SET estado = p_nuevo_estado
    WHERE id_pedido = p_id_pedido;

    CALL sp_AuditLog_Crear(
        'PEDIDO_ACTUALIZAR_ESTADO',
        p_actor_email,
        p_ip_origen,
        'pedidos',
        CAST(p_id_pedido AS CHAR),
        JSON_OBJECT(
            'estado_anterior', v_estado_actual,
            'estado_nuevo', p_nuevo_estado,
            'total', v_total
        )
    );

    SELECT
        1 AS resultado,
        'Estado del pedido actualizado correctamente.' AS mensaje,
        p_id_pedido AS id_pedido;
END $$

DELIMITER ;