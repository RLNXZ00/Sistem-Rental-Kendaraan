# Sistem Rental Kendaraan (Laravel + Docker Compose)

## Prasyarat
Tidak perlu menginstal PHP, Composer, Node.js, maupun MySQL secara lokal.  
Komputer hanya perlu memiliki:
- **Git**
- **Docker** (Docker Desktop di Windows/macOS, atau Docker Engine + Compose plugin di Linux)

## Cara Menjalankan
1. Clone repository ini lalu masuk ke foldernya:
   ```bash
   git clone <URL_REPO_GITHUB_ANDA>
   cd Sistem-Rental-Kendaraan
   ```
2. Jalankan seluruh layanan dengan satu perintah:
   ```bash
   docker compose up -d --build
   ```
   *(Saat pertama kali dijalankan, proses instalasi dependensi PHP/Vite dan migrasi database berjalan otomatis di background. Tunggu sekitar 1–3 menit sambil memantau log dengan `docker compose logs -f app` sampai muncul log Apache siap).*

3. Akses aplikasi di browser:
   - **Aplikasi Web:** http://127.0.0.1:8000
   - **phpMyAdmin:** http://127.0.0.1:8081 (Server: `db`, Username: `root`, Password: `password_rental2026`)

## Akun Demo (Hasil Seeder Otomatis)
- **Admin:** `admin@autoride.com` / `password`
- **User:** `aditya.pratama@email.com` / `password`

## Menghentikan Kontainer
```bash
docker compose down
```
*(Tambahkan `-v` jika ingin mereset ulang seluruh isi database MySQL).*
