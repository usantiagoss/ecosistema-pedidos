namespace TiendaApi.Models.Request
{
    public class PedidoCrearRequest
    {
        public long IdUsuario { get; set; }
        public string ActorEmail { get; set; } = string.Empty;
    }
}