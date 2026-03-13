DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Productos_ObtenerPorId $$
CREATE PROCEDURE sp_Productos_ObtenerPorId(
    IN p_id_producto BIGINT
)
BEGIN
    IF p_id_producto IS NULL OR p_id_producto <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_producto es invalido.';
    END IF;

    SELECT
        id_producto,
        sku,
        nombre,
        descripcion,
        precio,
        stock,
        activo,
        DATE_FORMAT(creado_en, '%Y-%m-%dT%H:%i:%s') AS creado_en,
        DATE_FORMAT(actualizado_en, '%Y-%m-%dT%H:%i:%s') AS actualizado_en
    FROM productos
    WHERE id_producto = p_id_producto;
END $$

DELIMITER ;