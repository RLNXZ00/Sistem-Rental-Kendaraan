#!/bin/bash
set -e

cd /var/www/html

# Hindari error Git dubious ownership di dalam container
git config --global --add safe.directory /var/www/html || true

# 1. Buat .env dari .env.example jika belum ada
if [ ! -f .env ] && [ -f .env.example ]; then
    cp .env.example .env
fi

# 2. Install dependensi PHP jika folder vendor/ belum ada
if [ ! -d vendor ]; then
    composer install --no-interaction --prefer-dist
fi

# 3. Generate APP_KEY jika masih kosong di .env
if [ -f .env ] && grep -qE "^APP_KEY=[[:space:]]*$" .env; then
    php artisan key:generate --force
fi

# 4. Build aset Vite (CSS/JS) jika belum ada
if [ ! -f public/build/manifest.json ]; then
    npm install
    npm run build
fi

# 5. Storage symlink & permission folder Laravel
if [ ! -L public/storage ]; then
    php artisan storage:link || true
fi
mkdir -p storage/framework/sessions storage/framework/views storage/framework/cache bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache
chmod -R 775 storage bootstrap/cache

# 6. Pastikan config membaca .env terbaru, lalu migrate & seed (hanya jika users kosong)
php artisan config:clear || true
php artisan migrate --force
USER_COUNT=$(php -r 'require "vendor/autoload.php"; $app = require "bootstrap/app.php"; $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap(); echo \App\Models\User::count();')
if [ "$USER_COUNT" = "0" ]; then
    php artisan db:seed --force
fi

# 7. Jalankan Apache
exec docker-php-entrypoint "$@"
