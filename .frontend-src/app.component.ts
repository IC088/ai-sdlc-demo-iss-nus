import { Component, signal, computed, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { HttpClientModule } from '@angular/common/http';
import { LinkService, Link } from './link.service';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, FormsModule, HttpClientModule],
  templateUrl: './app.component.html',
  styleUrl: './app.component.css'
})
export class AppComponent implements OnInit {
  private svc = inject(LinkService);

  urlInput = signal('');
  links = signal<Link[]>([]);
  lastShort = signal<string | null>(null);
  error = signal<string | null>(null);
  submitting = signal(false);

  urlValid = computed(() => {
    try {
      const p = new URL(this.urlInput());
      return p.protocol === 'http:' || p.protocol === 'https:';
    } catch { return false; }
  });

  ngOnInit() { this.loadLinks(); }

  loadLinks() {
    this.svc.getLinks().subscribe({
      next: (data) => this.links.set(data),
      error: () => {}
    });
  }

  submit() {
    if (!this.urlValid() || this.submitting()) return;
    this.error.set(null);
    this.lastShort.set(null);
    this.submitting.set(true);
    this.svc.createLink(this.urlInput()).subscribe({
      next: (link) => {
        this.lastShort.set(link.shortUrl);
        this.urlInput.set('');
        this.submitting.set(false);
        this.loadLinks();
      },
      error: (err) => {
        const msg = err?.error?.error ?? err?.message ?? 'Network error';
        this.error.set(msg);
        this.submitting.set(false);
      }
    });
  }
}
