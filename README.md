<div align="center">

<img src="docs/banner.png" alt="YUSAGYM banner" width="100%">

# YUSAGYM

**A full-stack gym app: train, track and manage your gym in one place.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-339933?logo=nodedotjs&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?logo=typescript&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Prisma](https://img.shields.io/badge/Prisma-2D3748?logo=prisma&logoColor=white)
![Tests](https://img.shields.io/badge/tests-30%20passing-brightgreen)

</div>

---

## Table of Contents

- [Overview](#overview)
- [Highlights](#-highlights)
- [Feature Gallery](#feature-gallery)
- [Features](#features)
- [Screenshots](#screenshots)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [API Overview](#api-overview)
- [Security](#security)
- [Testing](#testing)
- [Roadmap](#roadmap)
- [Author](#author)

## Overview

YUSAGYM gives members one app for their whole gym life: pick a training program, log every set, watch progress charts, book trainers and classes, track nutrition and show a QR card at the door. Staff get an admin panel to manage users, memberships and check-ins.

The app is built with **Flutter** (clean architecture, Riverpod) and talks to its own **Node.js + Express + TypeScript** backend with a **PostgreSQL** database. Data is saved on the phone first and synced to the server, so it follows you to a new device.

## ✨ Highlights

- 📱 Mobile app built with Flutter, Riverpod and go_router (clean architecture)
- 🛠️ Own backend built with Node.js, Express and TypeScript (REST API, JWT)
- 🗄️ PostgreSQL database with Prisma 6
- 🔐 Sign up and login with hashed passwords, short-lived access tokens and rotating refresh tokens
- 🚀 Onboarding and a 3-step setup flow that recommends a training program
- 📅 Training programs with a weekly schedule: Strength foundations, Hypertrophy split, Fat loss plan
- 🏋️ Exercise library with search and muscle filters, plus a custom workout builder
- ⏱️ Active workout screen: log kg and reps per set, 90 second rest timer, finish summary
- 📈 Progress tab: stats, streak, 7-day volume chart, personal records and a chart per exercise
- ⚖️ Units: switch between kg and lb everywhere, data is always stored in kg
- 🔔 Local notifications: daily workout reminder, streak alert, weekly summary
- 💳 Membership plans with a QR member card (demo payment with Telebirr, Chapa or card)
- 📷 Staff check-in scanner: scan a member QR or type the member ID, saved on the server
- 🧑‍🏫 Personal trainers with profiles and session booking
- 🧘 Group classes with a weekly schedule and booking
- 🍽️ Nutrition log with macros and Ethiopian foods (Kitfo, Injera, Firfir)
- 💬 Community feed: post and like
- 🛡️ Admin panel: dashboard stats, users and role change, check-ins, memberships, post moderation
- 🔄 Data sync to the server, so your data follows you to a new phone
- 🧱 Backend hardening: rate limiting, strict CORS, request validation, production secret checks
- ✅ Automated tests with Vitest (30 passing)

## Feature Gallery

<p align="center">
  <img src="docs/panels/start.png" width="48%"> <img src="docs/panels/train.png" width="48%">
  <img src="docs/panels/progress.png" width="48%"> <img src="docs/panels/gym.png" width="48%">
  <img src="docs/panels/admin.png" width="48%">
</p>

## Features

| Area | What you get |
| --- | --- |
| **Account** | Sign up and log in, 15-minute access tokens, rotating 30-day refresh tokens |
| **Onboarding** | 3 welcome slides and a setup flow (goal, level, days per week) that picks and starts a program |
| **Programs** | Strength foundations, Hypertrophy split and Fat loss plan, each with a weekly schedule |
| **Workouts** | Exercise library with search and muscle filters, custom workout builder, quick Push / Pull / Legs |
| **Active workout** | Log kg and reps per set, check off sets, 90 second rest timer, finish summary |
| **History and progress** | Workout history, streak, 7-day volume chart, personal records, chart per exercise |
| **Units** | kg or lb everywhere; data is always stored in kg |
| **Notifications** | Local reminders: daily workout, streak alert, weekly summary |
| **Membership** | Monthly, 3 months and Yearly plans, demo payment (Telebirr, Chapa, Card), QR member card |
| **Check-in** | Staff scanner: scan a member QR or type the member ID, saved on the server |
| **Trainers and classes** | Trainer profiles with session booking, weekly class schedule with booking |
| **Nutrition** | Daily calorie goal, macros and a food log with Ethiopian dishes |
| **Community** | Feed with posts and likes |
| **Admin** | Dashboard stats, users and role change, check-ins, membership management, post moderation |
| **Sync** | Workouts, bookings, nutrition and membership sync to the server |

## Screenshots

### Start and account

| Onboarding 1 | Onboarding 2 | Onboarding 3 | Log in |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/onboarding1.png" width="200"> | <img src="docs/screenshots/onboarding2.png" width="200"> | <img src="docs/screenshots/onboarding3.png" width="200"> | <img src="docs/screenshots/login.png" width="200"> |

| Sign up | Setup: goal | Setup: level | Setup: days |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/signup.png" width="200"> | <img src="docs/screenshots/setup-goal.png" width="200"> | <img src="docs/screenshots/setup-level.png" width="200"> | <img src="docs/screenshots/setup-days.png" width="200"> |

### Workouts

| Programs | Exercises | Build workout | Build workout (filled) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/programs.png" width="200"> | <img src="docs/screenshots/exercises.png" width="200"> | <img src="docs/screenshots/builder-empty.png" width="200"> | <img src="docs/screenshots/builder.png" width="200"> |

| Active workout | Summary | History | Exercise progress |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/active-workout.png" width="200"> | <img src="docs/screenshots/summary.png" width="200"> | <img src="docs/screenshots/history.png" width="200"> | <img src="docs/screenshots/exercise-progress.png" width="200"> |

### Home, progress and profile

| Home | Progress | Profile | Profile menu |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/home.png" width="200"> | <img src="docs/screenshots/progress.png" width="200"> | <img src="docs/screenshots/profile.png" width="200"> | <img src="docs/screenshots/profile-menu.png" width="200"> |

| Edit profile | Units | Notifications |
| :---: | :---: | :---: |
| <img src="docs/screenshots/edit-profile.png" width="200"> | <img src="docs/screenshots/units.png" width="200"> | <img src="docs/screenshots/notifications.png" width="200"> |

### Gym and admin

| Membership | Payment | Member QR card | Trainers |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/membership.png" width="200"> | <img src="docs/screenshots/payment.png" width="200"> | <img src="docs/screenshots/member-card.png" width="200"> | <img src="docs/screenshots/trainers.png" width="200"> |

| Classes | Nutrition | Community | Admin: users |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/classes.png" width="200"> | <img src="docs/screenshots/nutrition.png" width="200"> | <img src="docs/screenshots/community.png" width="200"> | <img src="docs/screenshots/admin-users.png" width="200"> |

## Tech Stack

| Layer | Technology |
| --- | --- |
| Mobile | Flutter, Dart, Riverpod, go_router, Dio |
| Local features | flutter_local_notifications, qr_flutter, mobile_scanner, shared_preferences |
| Backend | Node.js, Express 5, TypeScript |
| Database | PostgreSQL, Prisma 6 |
| Auth | JWT access tokens, hashed refresh tokens with rotation |
| Testing | Vitest |

## Project Structure

```
yusagym/
├── mobile/                  # Flutter app
│   └── lib/
│       ├── core/            # config, router, network, theme, services
│       ├── shared/          # shared models, providers, widgets
│       └── features/<name>/ # data, domain, presentation
├── backend/                 # Express API
│   ├── prisma/              # schema and migrations
│   ├── src/modules/<name>/  # routes, controller, service, schema
│   └── tests/
└── docs/                    # banner, panels and screenshots
```

Mobile features: auth, onboarding, setup, home, workouts, programs, progress, membership, trainers, classes, nutrition, community, settings, profile, admin.

## Getting Started

### Prerequisites

- Node.js 20 or newer
- PostgreSQL
- Flutter SDK and an Android emulator or a device

### 1. Backend

```bash
cd backend
npm install
cp .env.example .env      # then fill in the values below
npx prisma migrate dev
npm run dev               # http://localhost:8080
```

Environment variables (`backend/.env`):

| Variable | Description |
| --- | --- |
| `NODE_ENV` | `development`, `production` or `test` |
| `PORT` | API port (default `8080`) |
| `DATABASE_URL` | PostgreSQL connection string |
| `JWT_ACCESS_SECRET` | Random secret, 32 characters or more in production |
| `JWT_REFRESH_SECRET` | A different random secret, 32 characters or more in production |
| `CLIENT_URL` | Allowed client origin (must not be `*` in production) |

Generate each secret separately:

```bash
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
```

Never commit your real `.env` file.

### 2. Mobile app

```bash
cd mobile
flutter pub get
flutter emulators --launch Pixel_7_Pro
flutter run -d emulator-5554
```

On the Android emulator your computer is reachable at `10.0.2.2`, not `localhost`. Set the API base URL in the app config to match.

## API Overview

| Area | Endpoints |
| --- | --- |
| Auth | `POST /api/auth/register`, `/login`, `/refresh`, `/logout`, `GET /api/auth/me` |
| Workouts | `GET/POST /api/workouts/records`, `POST /api/workouts/records/bulk` |
| Sync | `GET /api/sync`, `PUT /api/sync/:key`, `DELETE /api/sync/:key` |
| Community | `GET/POST /api/community/posts`, `POST /api/community/posts/:id/like`, `DELETE /api/community/posts/:id` |
| Check-ins | `POST /api/checkins` (admin only) |
| Admin | `GET /api/admin/stats`, `/users`, `/checkins`, `/memberships`, role change, cancel membership |
| Health | `GET /health` |

## Security

- Passwords are hashed; login takes the same time whether or not the email exists
- Access tokens last 15 minutes; refresh tokens last 30 days, are stored hashed and rotate on every use, so a reused token is rejected
- Roles are re-read from the database on every token refresh, and admin routes check the role on the server
- Rate limiting, strict CORS, request body size limit and trust-proxy settings
- Production start-up checks reject short or placeholder secrets, identical access and refresh secrets, and `CLIENT_URL=*`
- Git history checked for leaked secrets (only placeholders in `.env.example`)

## Testing

```bash
cd backend
npx vitest run      # 30 tests
```

```bash
cd mobile
flutter analyze
```

## Roadmap

- [x] Auth, workouts, programs and progress
- [x] Membership, trainers, classes, nutrition and community
- [x] Admin panel and server-side check-ins
- [x] Unit tests and security hardening
- [ ] Deploy the backend (Neon PostgreSQL and Render)
- [ ] Release an Android APK
- [ ] Real payments with Chapa (payments are a demo for now)
- [ ] Test real camera QR scanning on a physical device

## Author

**Yusuf Umer**, full-stack developer in Addis Ababa, Ethiopia

[GitHub: @codewithyusa](https://github.com/codewithyusa) · [Portfolio](https://yusufumer-portfolio.vercel.app/)