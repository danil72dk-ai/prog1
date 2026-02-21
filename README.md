# ClassifyHub — сайт объявлений (аналог Avito)

Полнофункциональный fullstack-проект: **React + Node.js + Express + PostgreSQL + Sequelize + Socket.io**.

## Возможности

- Регистрация/авторизация (JWT access/refresh, bcrypt)
- Роли: гость / пользователь / админ
- Личный кабинет: мои объявления, обновление профиля, смена пароля
- Создание объявления (до 5 фото)
- Обработка изображений через sharp (оригинал + превью)
- Главная страница с поиском, фильтрами и пагинацией
- Детальная страница объявления + похожие объявления
- Избранное
- Чат продавец-покупатель в реальном времени (Socket.io)
- Жалобы на объявления
- Админ-панель: блокировка пользователей, модерация, просмотр жалоб
- Базовая безопасность API: helmet, CORS, rate limit

---

## Структура

- `backend` — API, WebSocket, БД, загрузка файлов
- `frontend` — интерфейс приложения на React + Redux Toolkit

---

## Быстрый старт

### 1) Требования

- Node.js 18+
- PostgreSQL 14+

### 2) Настройка backend

```bash
cd backend
cp .env.example .env
```

Отредактируйте `.env`:

- `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`
- `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`
- `ADMIN_EMAIL`, `ADMIN_PASSWORD`

Установите зависимости и инициализируйте БД:

```bash
npm install
npm run db:init
npm run dev
```

Backend поднимется на `http://localhost:5000`.

### 3) Настройка frontend

```bash
cd ../frontend
cp .env.example .env
npm install
npm run dev
```

Frontend поднимется на `http://localhost:5173`.

---

## Продакшн запуск

### Backend

```bash
cd backend
npm install --production
npm run db:init
npm start
```

### Frontend

```bash
cd frontend
npm install
npm run build
npm run preview
```

> Для реального продакшна отдавайте `frontend/dist` через Nginx, а backend — через PM2/systemd.

---

## API (основное)

- `POST /api/auth/register`
- `POST /api/auth/login`
- `POST /api/auth/refresh`
- `GET /api/auth/me`
- `PUT /api/users/profile`
- `PUT /api/users/password`
- `GET /api/users/my-ads`
- `GET /api/ads` (поиск/фильтры/пагинация)
- `POST /api/ads` (создать объявление)
- `GET /api/ads/:id`
- `POST /api/ads/:adId/favorite`
- `POST /api/ads/:adId/report`
- `POST /api/chat/conversation`
- `GET /api/chat/conversation`
- `GET /api/chat/conversation/:id/messages`
- `POST /api/chat/conversation/:id/messages`
- `GET /api/admin/users`
- `PATCH /api/admin/users/:userId/block`
- `GET /api/admin/ads/pending`
- `PATCH /api/admin/ads/:adId/moderate`
- `GET /api/admin/complaints`

---

## SQL и миграции

- Простой SQL-файл: `backend/init.sql`
- Основная инициализация схемы делается Sequelize через `sequelize.sync()` в `server.js` и `npm run db:init`.

---

## Примечания

- Новые объявления создаются со статусом `pending` и должны быть одобрены админом.
- Изображения хранятся в `backend/uploads`.
- Email-подтверждение не реализовано (допускается как заглушка по ТЗ).
