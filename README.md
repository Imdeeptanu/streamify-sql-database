# Streamify — OTT Streaming Platform Database

A relational database for an OTT (Over-The-Top) streaming platform similar to Netflix or Amazon Prime Video, built with **SQLite**. It models users, subscription plans, movies and TV series, episodes, watch history, watchlists and ratings.

This was my final project for **CS50's Introduction to Databases with SQL** (Harvard University).

▶️ **Video walkthrough:** [Watch on YouTube](https://youtu.be/pmiRe5phLAY)

---

## What it does

- Registers users and manages subscription plans (with full subscription history)
- Stores movies and series with genres, and episodes for series
- Tracks watch history with progress percentage (supports "Continue Watching")
- Lets users save content to a watchlist and rate or review it
- Supports reporting on revenue, most-watched content and top-rated titles

---

## Repository contents

| File | Description |
|---|---|
| `schema.sql` | Table definitions, constraints, indexes and views |
| `seed.sql` | Sample data to populate the database |
| `queries.sql` | Representative queries for common platform operations |
| `streamify.db` | The ready-to-use SQLite database |
| `DESIGN.md` | Full design document: scope, ER diagram, entities, optimizations and limitations |

---

## Database design

### Entity relationship diagram

```mermaid
erDiagram
    PLANS ||--o{ SUBSCRIPTIONS : "defines"
    USERS ||--o{ SUBSCRIPTIONS : "has"
    CONTENT ||--o{ CONTENT_GENRES : "tagged with"
    GENRES ||--o{ CONTENT_GENRES : "groups"
    CONTENT ||--o{ EPISODES : "has"
    USERS ||--o{ WATCH_HISTORY : "generates"
    CONTENT ||--o{ WATCH_HISTORY : "tracked in"
    EPISODES |o--o{ WATCH_HISTORY : "tracked in"
    USERS ||--o{ WATCHLIST : "saves to"
    CONTENT ||--o{ WATCHLIST : "saved in"
    USERS ||--o{ RATINGS : "gives"
    CONTENT ||--o{ RATINGS : "receives"
```

### Tables

| Table | Purpose |
|---|---|
| `plans` | Subscription tiers (price, max screens, video quality) |
| `users` | Registered users with hashed passwords |
| `subscriptions` | Which plan a user is on, with start and end dates and active flag |
| `genres` | Genre lookup table |
| `content` | Movies and series in a single table |
| `content_genres` | Junction table for the many-to-many link between content and genres |
| `episodes` | Episodes belonging to series |
| `watch_history` | What each user watched and how far they got |
| `watchlist` | Content saved to watch later |
| `ratings` | User scores (1–5) and optional reviews |

### Key design decisions

- **Data integrity with constraints:** `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `DEFAULT` and `CHECK` constraints (for example valid video quality values, rating scores from 1 to 5, Indian CBFC age ratings, and non-negative prices).
- **Subscription history:** Plans are stored in a separate `subscriptions` table instead of on `users`, so past subscriptions are kept and revenue can be queried over time.
- **One table for movies and series:** `content` avoids duplicating common fields. Episodes live in their own table.
- **Many-to-many relationships:** `content_genres` resolves content and genres with a composite primary key.
- **One rating per user per title:** enforced with a composite primary key on `ratings`.
- **Re-watch tracking:** `watch_history` allows several rows per user and content pair.

### Indexes

| Index | Why |
|---|---|
| `idx_users_email` on `users(email)` | Fast login lookups |
| `idx_content_type` on `content(type)` | Fast browsing of Movies or Series |
| `idx_watch_history_user` on `watch_history(user_id)` | Fast "Continue Watching" row |
| `idx_subscriptions_user_active` on `subscriptions(user_id, is_active)` | Fast active-subscription check |
| `idx_episodes_content` on `episodes(content_id)` | Fast loading of a series' episodes |

### Views

- **`active_subscribers`**: users, subscriptions and plans joined for all currently subscribed users
- **`top_rated_content`**: average rating and rating count per title, ordered by rating

---

## How to use

You need [SQLite](https://www.sqlite.org/download.html) installed.

Open the ready-made database:

```bash
sqlite3 streamify.db
```

Or build it from scratch:

```bash
sqlite3 streamify.db < schema.sql
sqlite3 streamify.db < seed.sql
```

Then run the sample queries:

```bash
sqlite3 streamify.db < queries.sql
```

---

## Scope and limitations

**Out of scope:** payment processing, recommendation algorithms, cast and crew data, multiple audio or subtitle tracks, offline downloads and social features.

**Known limitations:**
- No billing or payment tables
- Latest watch progress needs a query on the most recent `watched_at` (a production system could add a `resume_points` table)
- One language per title
- No cast or crew information

See [`DESIGN.md`](DESIGN.md) for the full design document.

---

## Author

**Deeptanu Sarkar** — [GitHub](https://github.com/Imdeeptanu) · [LinkedIn](https://www.linkedin.com/in/deeptanu-sarkar-5523a01b1/)
