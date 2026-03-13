namespace TiendaApi.Models.Response
{
    public class PedidoResponse
    {
        public long Id_Pedido { get; set; }
        public long Id_Usuario { get; set; }
        public string Email { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public string Estado { get; set; } = string.Empty;
        public decimal Total { get; set; }
        public string? Creado_En { get; set; }
        public string? Actualizado_En { get; set; }
    }
}