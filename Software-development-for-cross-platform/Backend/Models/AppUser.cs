namespace ProductApi.Models
{
    public class AppUser
    {
        public int Id { get; set; }
        public string Username { get; set; }
        public string Password { get; set; }
        public string Name { get; set; }
        public string Role{ get; set; }
        // เพิ่ม Property อื่นๆ ตามต้องการ
    }
}