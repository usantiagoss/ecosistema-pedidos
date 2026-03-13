namespace TiendaApi.Models.Request
{
    public class ProductoActualizarRequest
    {
        public long IdProducto { get; set; }
        public string Sku { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public string? Descripcion { get; set; }
        public decimal Precio { get; set; }
        public int Stock { get; set; }
        public int Activo { get; set; }
        public string ActorEmail { get; set; } = string.Empty;
    }
}