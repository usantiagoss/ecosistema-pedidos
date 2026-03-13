DELIMITER $$

DROP PROCEDURE IF EXISTS sp_PedidoDetalle_ObtenerPorId $$
CREATE PROCEDURE sp_PedidoDetalle_ObtenerPorId(
    IN p_id_detalle BIGINT
)
BEGIN
    IF p_id_detalle IS NULL OR p_id_detalle <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_detalle es invalido.';
    END IF;

    SELECT
        pd.id_detalle,
        pd.id_pedido,
        pd.id_producto,
        p.sku,
        p.nombre AS producto,
        pd.cantidad,
        pd.precio_unit,
        pd.subtotal
    FROM pedido_detalle pd
    INNER JOIN productos p
        ON p.id_producto = pd.id_producto
    WHERE pd.id_detalle = p_id_detalle;
END $$

DELIMITER ;