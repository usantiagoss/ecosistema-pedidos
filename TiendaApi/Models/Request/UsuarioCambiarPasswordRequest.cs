namespace TiendaApi.Models.Request
{
    public class UsuarioCambiarPasswordRequest
    {
        public long IdUsuario { get; set; }
        public string PassHash { get; set; } = string.Empty;
        public string ActorEmail { get; set; } = string.Empty;
    }
}