DELIMITER $$

DROP PROCEDURE IF EXISTS sp_GenerarFacturaPedido_Detalle $$
CREATE PROCEDURE sp_GenerarFacturaPedido_Detalle(
    IN p_id_pedido BIGINT
)
BEGIN
    IF p_id_pedido IS NULL OR p_id_pedido <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_pedido es invalido.';
    END IF;

    SELECT
        pd.id_detalle,
        pd.id_producto,
        pr.sku,
        pr.nombre AS producto,
        pd.cantidad,
        pd.precio_unit,
        pd.subtotal
    FROM pedido_detalle pd
    INNER JOIN productos pr
        ON pr.id_producto = pd.id_producto
    WHERE pd.id_pedido = p_id_pedido
    ORDER BY pd.id_detalle ASC;
END $$

DELIMITER ;