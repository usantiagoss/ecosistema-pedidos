DELIMITER $$

DROP PROCEDURE IF EXISTS sp_PedidoDetalle_RecalcularTotal $$
CREATE PROCEDURE sp_PedidoDetalle_RecalcularTotal(
    IN p_id_pedido BIGINT
)
BEGIN
    UPDATE pedidos
    SET total = (
        SELECT IFNULL(SUM(subtotal), 0)
        FROM pedido_detalle
        WHERE id_pedido = p_id_pedido
    )
    WHERE id_pedido = p_id_pedido;
END $$

DELIMITER ;