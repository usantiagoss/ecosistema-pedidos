namespace TiendaApi.Models.Request
{
    public class RolActualizarRequest
    {
        public int IdRole { get; set; }
        public string Nombre { get; set; } = string.Empty;
        public string ActorEmail { get; set; } = string.Empty;
    }
}