import { Component } from '@angular/core';
import { ProductListComponent } from './product-list/product-list.component';
import { AppUserListComponent } from './product-list/app-user-list.component'; // อิมพอร์ตตัวใหม่

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [ProductListComponent, AppUserListComponent], // เพิ่มลงใน imports
  template: `
    <app-product-list></app-product-list>
    <hr style="margin: 2rem 0; border: 1px solid #ccc;">
    <app-app-user-list></app-app-user-list> `
})
export class AppComponent {
  title = 'product-frontend';
}