DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Pedidos_Eliminar $$
CREATE PROCEDURE sp_Pedidos_Eliminar(
    IN p_id_pedido BIGINT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_estado VARCHAR(20);
    DECLARE v_id_usuario BIGINT;
    DECLARE v_total DECIMAL(12,2);

    IF p_id_pedido IS NULL OR p_id_pedido <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_pedido es invalido.';
    END IF;

    SELECT id_usuario, estado, total
      INTO v_id_usuario, v_estado, v_total
    FROM pedidos
    WHERE id_pedido = p_id_pedido
    LIMIT 1;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El pedido no existe.';
    END IF;

    IF v_estado <> 'CREADO' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo se pueden eliminar pedidos en estado CREADO.';
    END IF;

    DELETE FROM pedidos
    WHERE id_pedido = p_id_pedido;

    CALL sp_AuditLog_Crear(
        'PEDIDO_ELIMINAR',
        p_actor_email,
        p_ip_origen,
        'pedidos',
        CAST(p_id_pedido AS CHAR),
        JSON_OBJECT(
            'id_usuario', v_id_usuario,
            'estado', v_estado,
            'total', v_total
        )
    );

    SELECT
        1 AS resultado,
        'Pedido eliminado correctamente.' AS mensaje,
        p_id_pedido AS id_pedido;
END $$

DELIMITER ;