namespace TiendaApi.Models.Request
{
    public class PedidoActualizarEstadoRequest
    {
        public long IdPedido { get; set; }
        public string NuevoEstado { get; set; } = string.Empty;
        public string ActorEmail { get; set; } = string.Empty;
    }
}