namespace TiendaApi.Models.Request
{
    public class UsuarioCrearRequest
    {
        public string Email { get; set; } = string.Empty;
        public string PassHash { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public int IdRole { get; set; }
        public string ActorEmail { get; set; } = string.Empty;
    }
}