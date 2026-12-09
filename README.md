# TekremIDEAs

A Phoenix LiveView application for capturing, organising, and sharing project ideas.

Built with **Elixir · Phoenix LiveView · PostgreSQL · Tailwind CSS · Pbkdf2**

---

## Features

- ✅ User registration & login (Pbkdf2 password hashing)
- ✅ Full CRUD for project ideas (title, description, status, category, tags, priority)
- ✅ Real-time search & filter via LiveView (no page reloads)
- ✅ Public/private idea toggle with shareable slug URLs
- ✅ Upvoting with real-time vote counts via Phoenix PubSub
- ✅ Explore leaderboard — top public ideas by vote count
- ✅ PostgreSQL full-text search with GIN index

---

## Prerequisites

- Elixir 1.14+
- Erlang/OTP 25+
- PostgreSQL 14+
- Node.js 16+ (for asset building)

---

## Setup

```bash
# 1. Clone the repo
git clone <your-repo-url>
cd tekrem_ideas

# 2. Install dependencies, create & migrate DB, build assets
mix setup

# 3. Start the server
mix phx.server
```

Visit [http://localhost:4000](http://localhost:4000)

**Demo credentials** (created by seeds):
- Email: `demo@tekremideas.com`
- Password: `password1234`

---

## Configuration

Copy and update your environment config:

```bash
# For production, set these environment variables:
SECRET_KEY_BASE=<run: mix phx.gen.secret>
DATABASE_URL=postgres://user:pass@host/tekrem_ideas_prod
PHX_HOST=yourdomain.com
```

See `.env.example` for the full list used by Docker / Dokploy.

---

## Deploy on Dokploy

This repo includes a production **Dockerfile** (Mix release) and **docker-compose.yml** (app + Postgres).

### Option A — Docker Compose (recommended)

1. Push this repo to GitHub/GitLab/etc.
2. In Dokploy: **Create Compose** → connect the repo → compose file `docker-compose.yml`.
3. Set environment variables (Dokploy → Environment), e.g.:

```bash
POSTGRES_USER=tekrem
POSTGRES_PASSWORD=<strong-password>
POSTGRES_DB=tekrem_ideas
SECRET_KEY_BASE=<mix phx.gen.secret>
PHX_HOST=ideas.yourdomain.com
PORT=4000
```

4. Attach your domain to the **`app`** service in Dokploy (Traefik handles HTTPS + LiveView WebSockets).
5. Deploy. The container runs migrations on boot via `/app/bin/server`.

### Option B — Application + managed Postgres

1. Create a **PostgreSQL** database in Dokploy and copy its connection URL.
2. Create an **Application** from this repo, build type **Dockerfile**.
3. Set `DATABASE_URL`, `SECRET_KEY_BASE`, `PHX_HOST`, `PORT=4000`.
4. Attach a domain and deploy.

### Local smoke test

```bash
cp .env.example .env
# fill SECRET_KEY_BASE and POSTGRES_PASSWORD
docker compose up --build
# optionally uncomment ports in docker-compose.yml to hit localhost:4000
```

---

## Why Pbkdf2?

This app uses `pbkdf2_elixir` instead of Bcrypt because:

- **Universal** — works on all platforms without native compilation (no NIFs)
- **Configurable** — rounds are tunable via config (160,000 rounds in prod, 1 in test)
- **Standards-based** — PBKDF2 is a NIST-recommended KDF (PKCS#5, RFC 8018)
- **No C deps** — no gcc/make required at build time

---

## Project Structure

```
lib/
├── tekrem_ideas/
│   ├── accounts/       # User auth (User, UserToken)
│   ├── ideas/          # Idea schema + Ideas context
│   └── votes/          # Vote schema + Votes context (PubSub)
└── tekrem_ideas_web/
    ├── live/
    │   ├── idea_live/  # Index, Show, FormComponent, PublicShow
    │   └── explore_live/
    ├── controllers/    # PageController, UserSessionController
    ├── user_auth.ex    # Session plugs + LiveView on_mount hooks
    └── router.ex
priv/repo/migrations/   # 4 migrations (users, tokens, ideas, votes)
```

---

## Running Tests

```bash
mix test
```

---

## Deployment (Fly.io)

```bash
fly launch
fly secrets set SECRET_KEY_BASE=$(mix phx.gen.secret)
fly deploy
```
