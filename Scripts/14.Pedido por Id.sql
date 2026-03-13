DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Pedidos_ObtenerPorId $$
CREATE PROCEDURE sp_Pedidos_ObtenerPorId(
    IN p_id_pedido BIGINT
)
BEGIN
    IF p_id_pedido IS NULL OR p_id_pedido <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_pedido es invalido.';
    END IF;

    SELECT
        p.id_pedido,
        p.id_usuario,
        u.email,
        u.nombre,
        p.estado,
        p.total,
        DATE_FORMAT(p.creado_en, '%Y-%m-%dT%H:%i:%s') AS creado_en,
        DATE_FORMAT(p.actualizado_en, '%Y-%m-%dT%H:%i:%s') AS actualizado_en
    FROM pedidos p
    INNER JOIN usuarios u
        ON u.id_usuario = p.id_usuario
    WHERE p.id_pedido = p_id_pedido;
END $$

DELIMITER ;