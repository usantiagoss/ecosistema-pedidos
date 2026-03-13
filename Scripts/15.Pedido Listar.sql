DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Pedidos_Listar $$
CREATE PROCEDURE sp_Pedidos_Listar(
    IN p_id_usuario BIGINT,
    IN p_estado VARCHAR(20),
    IN p_fecha_inicio DATETIME,
    IN p_fecha_fin DATETIME
)
BEGIN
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
    WHERE
        (p_id_usuario IS NULL OR p_id_usuario <= 0 OR p.id_usuario = p_id_usuario)
        AND (p_estado IS NULL OR p_estado = '' OR p.estado = p_estado)
        AND (p_fecha_inicio IS NULL OR p.creado_en >= p_fecha_inicio)
        AND (p_fecha_fin IS NULL OR p.creado_en <= p_fecha_fin)
    ORDER BY p.id_pedido DESC;
END $$

DELIMITER ;