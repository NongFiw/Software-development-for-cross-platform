using ProductApi.Data;
using ProductApi.Models;

namespace ProductApi.Services
{
    public class AppUserDbService : IAppUserService
    {
        private readonly AppDbContext _context;

        public AppUserDbService(AppDbContext context)
        {
            _context = context;
        }

        public IEnumerable<AppUser> GetAll()
        {
            return _context.AppUsers.ToList();
        }

        public AppUser? GetById(int id)
        {
            return _context.AppUsers.FirstOrDefault(u => u.Id == id);
        }

        public AppUser Create(AppUser user)
        {
            _context.AppUsers.Add(user);
            _context.SaveChanges();
            return user;
        }

        public bool Update(int id, AppUser user)
        {
            var existing = _context.AppUsers.FirstOrDefault(u => u.Id == id);
            if (existing is null) return false;

            // อัปเดตฟิลด์ทั้งหมดตาม Model ใหม่
            existing.Username = user.Username;
            existing.Password = user.Password;
            existing.Name = user.Name;
            existing.Role = user.Role;

            _context.SaveChanges();
            return true;
        }

        public bool Delete(int id)
        {
            var existing = _context.AppUsers.FirstOrDefault(u => u.Id == id);
            if (existing is null) return false;

            _context.AppUsers.Remove(existing);
            _context.SaveChanges();
            return true;
        }
    }
}