namespace TiendaApi.Models.Request
{
    public class PedidoDetalleCrearRequest
    {
        public long IdPedido { get; set; }
        public long IdProducto { get; set; }
        public int Cantidad { get; set; }
        public string ActorEmail { get; set; } = string.Empty;
    }
}