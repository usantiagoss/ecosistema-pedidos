namespace TiendaApi.Models.Request
{
    public class ProductoCrearRequest
    {
        public string Sku { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public string? Descripcion { get; set; }
        public decimal Precio { get; set; }
        public int Stock { get; set; }
        public string ActorEmail { get; set; } = string.Empty;
    }
}