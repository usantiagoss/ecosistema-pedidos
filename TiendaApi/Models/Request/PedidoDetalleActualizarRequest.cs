namespace TiendaApi.Models.Request
{
    public class PedidoDetalleActualizarRequest
    {
        public long IdDetalle { get; set; }
        public int Cantidad { get; set; }
        public string ActorEmail { get; set; } = string.Empty;
    }
}