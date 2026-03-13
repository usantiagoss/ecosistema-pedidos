DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Productos_Listar $$
CREATE PROCEDURE sp_Productos_Listar(
    IN p_busqueda VARCHAR(150),
    IN p_activo TINYINT,
    IN p_stock_min INT,
    IN p_stock_max INT
)
BEGIN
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
    WHERE
        (
            p_busqueda IS NULL OR TRIM(p_busqueda) = ''
            OR sku LIKE CONCAT('%', TRIM(p_busqueda), '%')
            OR nombre LIKE CONCAT('%', TRIM(p_busqueda), '%')
            OR descripcion LIKE CONCAT('%', TRIM(p_busqueda), '%')
        )
        AND (p_activo IS NULL OR activo = p_activo)
        AND (p_stock_min IS NULL OR stock >= p_stock_min)
        AND (p_stock_max IS NULL OR stock <= p_stock_max)
    ORDER BY id_producto DESC;
END $$

DELIMITER ;