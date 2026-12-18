# Backend GEMA UNJA (Laravel 13)

REST API untuk aplikasi mobile GEMA UNJA (Gerbang Eksplorasi Mahasiswa UNJA).

## Setup

```bash
composer install
cp .env.example .env
php artisan key:generate
touch database/database.sqlite
php artisan migrate:fresh --seed
php artisan serve --host=127.0.0.1 --port=8080