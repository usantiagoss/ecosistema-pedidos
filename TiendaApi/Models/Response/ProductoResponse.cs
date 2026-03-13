namespace TiendaApi.Models.Response
{
    public class ProductoResponse
    {
        public long Id_Producto { get; set; }
        public string Sku { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public string? Descripcion { get; set; }
        public decimal Precio { get; set; }
        public int Stock { get; set; }
        public int Activo { get; set; }
        public string? Creado_En { get; set; }
        public string? Actualizado_En { get; set; }
    }
}