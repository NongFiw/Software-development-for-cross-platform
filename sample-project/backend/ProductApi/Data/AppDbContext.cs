using Microsoft.EntityFrameworkCore;
using ProductApi.Models;
using System.Collections.Generic;
using System.Reflection.Emit;

namespace ProductApi.Data
{
    public class AppDbContext : DbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
        {
        }

        // 1. เพิ่ม DbSet สำหรับ AppUser (ใช้รูปแบบ expression-bodied เหมือนของ Product)
        public DbSet<Product> Products => Set<Product>();
        public DbSet<AppUser> AppUsers => Set<AppUser>();

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // [การตั้งค่าตาราง Products ของเดิม...]
            modelBuilder.Entity<Product>(entity =>
            {
                entity.ToTable("Products");
                entity.HasKey(p => p.Id);
                entity.Property(p => p.Name).IsRequired().HasMaxLength(200);
                entity.Property(p => p.Description).HasMaxLength(1000);
                entity.Property(p => p.Price).HasColumnType("decimal(18,2)");
            });

            // [การตั้งค่าตาราง AppUser ใหม่ให้ตรงกับ Database ในรูป]
            modelBuilder.Entity<AppUser>(entity =>
            {
                // 1. กำหนดชื่อตารางให้ตรงกัน
                entity.ToTable("AppUser");

                // 2. แมปชื่อคอลัมน์ให้เป็นตัวพิมพ์เล็ก และกำหนด Type/ขนาดให้เป๊ะ
                entity.HasKey(u => u.Id);
                entity.Property(u => u.Id)
                      .HasColumnName("id");

                entity.Property(u => u.Username)
                      .HasColumnName("username")
                      .HasColumnType("nvarchar(45)")
                      .HasMaxLength(45);

                entity.Property(u => u.Password)
                      .HasColumnName("password")
                      .HasColumnType("varchar(30)")
                      .HasMaxLength(30);

                entity.Property(u => u.Name)
                      .HasColumnName("name")
                      .HasColumnType("nvarchar(35)")
                      .HasMaxLength(35);

                entity.Property(u => u.Role)
                      .HasColumnName("role")
                      .HasColumnType("varchar(20)")
                      .HasMaxLength(20);
            });
        }
    }
}