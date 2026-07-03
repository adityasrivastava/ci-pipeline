import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { HttpClient } from '@angular/common/http';

interface User { id: number; name: string; email: string; }
interface Product { id: number; name: string; price: number; }

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule],
  template: `
    <h1 data-testid="page-title">Hello World - Enterprise Pipeline Sample</h1>
    <p>Angular UI connected to Python FastAPI microservices</p>

    <div class="card">
      <h2>Users API</h2>
      <p data-testid="users-status" [class]="usersOk ? 'status-ok' : 'status-error'">
        {{ usersOk ? 'Connected' : 'Disconnected' }}
      </p>
      <ul data-testid="users-list">
        @for (user of users; track user.id) {
          <li>{{ user.name }} ({{ user.email }})</li>
        }
      </ul>
    </div>

    <div class="card">
      <h2>Products API</h2>
      <p data-testid="products-status" [class]="productsOk ? 'status-ok' : 'status-error'">
        {{ productsOk ? 'Connected' : 'Disconnected' }}
      </p>
      <ul data-testid="products-list">
        @for (product of products; track product.id) {
          <li>{{ product.name }} - $\{{ product.price }}</li>
        }
      </ul>
    </div>
  `,
})
export class AppComponent implements OnInit {
  private http = inject(HttpClient);

  users: User[] = [];
  products: Product[] = [];
  usersOk = false;
  productsOk = false;

  private usersUrl = (window as any).__USERS_API__ || 'http://localhost:8001';
  private productsUrl = (window as any).__PRODUCTS_API__ || 'http://localhost:8002';

  ngOnInit() {
    this.http.get<{ users: User[] }>(`${this.usersUrl}/api/users`).subscribe({
      next: (data) => { this.users = data.users; this.usersOk = true; },
      error: () => { this.usersOk = false; },
    });
    this.http.get<{ products: Product[] }>(`${this.productsUrl}/api/products`).subscribe({
      next: (data) => { this.products = data.products; this.productsOk = true; },
      error: () => { this.productsOk = false; },
    });
  }
}
