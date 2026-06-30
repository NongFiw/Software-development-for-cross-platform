using ProductApi.Models;

namespace ProductApi.Services
{
    public interface IAppUserService
    {
        IEnumerable<AppUser> GetAll();
        AppUser? GetById(int id);
        AppUser Create(AppUser user);
        bool Update(int id, AppUser user);
        bool Delete(int id);
    }

    public class AppUserService : IAppUserService
    {
        // 1. เพิ่มฟิลด์ใหม่ลงในข้อมูลจำลอง
        private readonly List<AppUser> _users = new()
        {
            new AppUser { Id = 1, Username = "admin", Password = "password123", Name = "Admin System", Role = "Admin" },
            new AppUser { Id = 2, Username = "testuser", Password = "password123", Name = "Test User", Role = "User" }
        };

        private int _nextId = 3;

        public IEnumerable<AppUser> GetAll() => _users;

        public AppUser? GetById(int id) => _users.FirstOrDefault(u => u.Id == id);

        public AppUser Create(AppUser user)
        {
            user.Id = _nextId++;
            _users.Add(user);
            return user;
        }

        public bool Update(int id, AppUser user)
        {
            var existing = GetById(id);
            if (existing is null) return false;

            // 2. อัปเดตฟิลด์ใหม่ทั้งหมด
            existing.Username = user.Username;
            existing.Password = user.Password;
            existing.Name = user.Name;
            existing.Role = user.Role;

            return true;
        }

        public bool Delete(int id)
        {
            var existing = GetById(id);
            if (existing is null) return false;

            _users.Remove(existing);
            return true;
        }
    }
}