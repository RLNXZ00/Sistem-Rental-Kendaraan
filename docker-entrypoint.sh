#!/bin/bash
set -e

cd /var/www/html
git config --global --add safe.directory /var/www/html || true

# 1. Buat .env dari .env.example jika belum ada
if [ ! -f .env ] && [ -f .env.example ]; then
    cp .env.example .env
fi

# 2. Install dependensi PHP jika vendor/ belum ada
if [ ! -d vendor ]; then
    composer install --no-interaction --prefer-dist
fi

# 3. Generate APP_KEY jika masih kosong
if grep -q "^APP_KEY=$" .env; then
    php artisan key:generate --force
fi

# 4. Build aset Vite jika belum ada
if [ ! -f public/build/manifest.json ]; then
    npm install
    npm run build
fi

# 5. Storage link & permission folder Laravel
if [ ! -L public/storage ]; then
    php artisan storage:link || true
fi
chown -R www-data:www-data storage bootstrap/cache
chmod -R 775 storage bootstrap/cache

# 6. Migrasi tabel & seeding awal (hanya seed jika tabel users masih kosong)
php artisan migrate --force
USER_COUNT=$(php -r 'require "vendor/autoload.php"; $app = require "bootstrap/app.php"; $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap(); echo \App\Models\User::count();')
if [ "$USER_COUNT" = "0" ]; then
    php artisan db:seed --force
fi

exec docker-php-entrypoint "$@"
