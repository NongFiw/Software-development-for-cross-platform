import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { AppUser } from '../models/app-user.model';
import { AppUserService } from '../services/app-user.service';

@Component({
  selector: 'app-app-user-list',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './app-user-list.component.html',
  styleUrls: ['./app-user-list.component.css']
})
export class AppUserListComponent implements OnInit {
  users: AppUser[] = [];
  errorMessage = '';

  // สำหรับฟอร์มเพิ่มผู้ใช้
  newUser: Partial<AppUser> = { username: '', password: '', name: '', role: '' };

  constructor(private appUserService: AppUserService) {}

  ngOnInit(): void {
    this.loadUsers();
  }

  loadUsers(): void {
    this.appUserService.getAll().subscribe({
      next: (data) => (this.users = data),
      error: (err) => (this.errorMessage = 'ไม่สามารถโหลดข้อมูลผู้ใช้ได้: ' + err.message)
    });
  }

  addUser(): void {
    if (!this.newUser.username) return;

    this.appUserService.create(this.newUser).subscribe({
      next: () => {
        // เคลียร์ค่าในฟอร์มเมื่อเพิ่มสำเร็จ
        this.newUser = { username: '', password: '', name: '', role: '' };
        this.loadUsers();
      },
      error: (err) => (this.errorMessage = 'เพิ่มผู้ใช้ไม่สำเร็จ: ' + err.message)
    });
  }

  deleteUser(id: number): void {
    this.appUserService.delete(id).subscribe({
      next: () => this.loadUsers(),
      error: (err) => (this.errorMessage = 'ลบผู้ใช้ไม่สำเร็จ: ' + err.message)
    });
  }
}