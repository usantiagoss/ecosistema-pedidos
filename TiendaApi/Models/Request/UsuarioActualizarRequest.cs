namespace TiendaApi.Models.Request
{
    public class UsuarioActualizarRequest
    {
        public long IdUsuario { get; set; }
        public string Email { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public int IdRole { get; set; }
        public int Activo { get; set; }
        public string ActorEmail { get; set; } = string.Empty;
    }
}