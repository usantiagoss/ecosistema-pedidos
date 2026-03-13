namespace TiendaApi.Models.Response
{
    public class UsuarioResponse
    {
        public long Id_Usuario { get; set; }
        public string Email { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public int Id_Role { get; set; }
        public string Rol { get; set; } = string.Empty;
        public int Activo { get; set; }
        public string? Creado_En { get; set; }
        public string? Actualizado_En { get; set; }
    }
}