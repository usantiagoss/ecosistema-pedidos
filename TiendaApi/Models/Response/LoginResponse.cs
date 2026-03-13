namespace TiendaApi.Models.Response
{
    public class LoginResponse
    {
        public int Resultado { get; set; }
        public string Mensaje { get; set; } = string.Empty;
        public long Id_Usuario { get; set; }
        public string Email { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public int Id_Role { get; set; }
        public string Rol { get; set; } = string.Empty;
    }
}