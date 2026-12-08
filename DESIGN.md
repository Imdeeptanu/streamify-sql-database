# Design Document

## Streamify — An OTT Streaming Platform Database

By Deeptanu

---

## Video Overview

A short walkthrough of the Streamify database — its purpose, schema design, and representative queries.

[Watch on YouTube](https://youtu.be/pmiRe5phLAY)


---

## Entity Relationship Diagram

```mermaid
erDiagram
    PLANS {
        int id PK
        text name
        real price_monthly
        int max_screens
        text video_quality
    }
    USERS {
        int id PK
        text username
        text email
        text password_hash
        text country
    }
    SUBSCRIPTIONS {
        int id PK
        int user_id FK
        int plan_id FK
        numeric start_date
        numeric end_date
        int is_active
    }
    GENRES {
        int id PK
        text name
    }
    CONTENT {
        int id PK
        text title
        text type
        text description
        int release_year
        text age_rating
        text language
        int duration_minutes
    }
    CONTENT_GENRES {
        int content_id FK
        int genre_id FK
    }
    EPISODES {
        int id PK
        int content_id FK
        int season_number
        int episode_number
        text title
        int duration_minutes
    }
    WATCH_HISTORY {
        int id PK
        int user_id FK
        int content_id FK
        int episode_id FK
        numeric watched_at
        int progress_percent
    }
    WATCHLIST {
        int user_id FK
        int content_id FK
        numeric added_at
    }
    RATINGS {
        int user_id FK
        int content_id FK
        int score
        text review
    }
    USERS ||--o{ SUBSCRIPTIONS : "has"
    PLANS ||--o{ SUBSCRIPTIONS : "defines"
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

---

## Scope

The purpose of this database is to model the core backend data layer of an OTT (Over-The-Top) streaming platform similar to Netflix or Amazon Prime Video. It captures the essential entities needed to manage users, content, subscriptions, and viewing activity.

**In scope:**
- User registration and authentication data
- Subscription plans and user subscriptions
- Movies and TV series (content) with genres
- Episodes for TV series
- User watch history and progress tracking
- User watchlists (saved content)
- User ratings and reviews

**Out of scope:**
- Payment processing and billing transactions
- Content recommendation algorithms
- Cast and crew information (actors, directors)
- Multiple audio/subtitle tracks per content
- Download and offline viewing
- Social features (sharing, following other users)

---

## Functional Requirements

This database supports the following operations:

- A user can register, subscribe to a plan, and cancel their subscription
- Users can browse content filtered by type (Movie/Series) or genre
- Users can add/remove content from their watchlist
- Watch history is tracked per user including progress percentage (to support "continue watching")
- Users can rate and review content
- Admins can add new content (movies and series) with associated genres and episodes
- The platform can query revenue metrics, most-watched content, and top-rated titles

---

## Representation

### Entities

#### `plans`
Stores the available subscription tiers on the platform.

- `id`: INTEGER primary key, auto-incremented
- `name`: TEXT — plan name (e.g., "Basic", "Premium"). Marked UNIQUE since no two plans should share a name
- `price_monthly`: REAL — monthly price. A CHECK constraint ensures it cannot be negative (a free tier has price 0)
- `max_screens`: INTEGER — number of simultaneous screens. CHECK ensures it's between 1 and 4, mirroring real-world platform limits
- `video_quality`: TEXT — restricted via CHECK to 'SD', 'HD', 'FHD', or '4K', representing the four real standards

#### `users`
Stores registered users of the platform.

- `id`: INTEGER primary key
- `username`: TEXT, UNIQUE — each user must have a distinct handle
- `email`: TEXT, UNIQUE — used for login; must be unique across the platform
- `password_hash`: TEXT — passwords are never stored in plain text; only hashed values are stored
- `date_of_birth`: NUMERIC — stored as SQLite's NUMERIC type to support date arithmetic (e.g., age-gating content)
- `country`: TEXT with DEFAULT 'India' — useful for content licensing and geo-restriction
- `created_at`: NUMERIC, defaults to CURRENT_TIMESTAMP — audit trail for when a user joined

#### `subscriptions`
Tracks which plan a user is on. Designed to support subscription history (not just the current plan), so a user can have multiple rows over time.

- `user_id` and `plan_id`: Foreign keys referencing `users` and `plans`
- `start_date`, `end_date`: NUMERIC dates defining the active window
- `is_active`: INTEGER acting as a boolean (1 = active, 0 = cancelled). A CHECK constraint restricts it to only 0 or 1

This design was chosen over storing plan info directly on the `users` table because it preserves a full subscription history and makes it easy to query revenue over time.

#### `genres`
A simple lookup table for content genres (Action, Drama, Comedy, etc.).

- `name`: TEXT, UNIQUE — genre names should not repeat

#### `content`
The central table of the platform — stores both movies and series.

- `type`: TEXT restricted via CHECK to 'Movie' or 'Series' — keeping all content in one table avoids duplication of common fields (title, description, language, etc.)
- `age_rating`: TEXT restricted to Indian CBFC ratings: 'U', 'U/A 7+', 'U/A 13+', 'U/A 16+', 'A'
- `duration_minutes`: Applicable to movies only; this is NULL for Series (duration is at the episode level)
- `release_year`: CHECK ensures it is greater than 1880 (the year of the first film ever made)

#### `content_genres`
A junction table that resolves the many-to-many relationship between `content` and `genres` — a movie can belong to multiple genres, and a genre can have many movies.

- Composite PRIMARY KEY on (`content_id`, `genre_id`) ensures no duplicate genre assignments for the same title

#### `episodes`
Stores individual episodes for Series-type content.

- `content_id`: Foreign key to `content`, linking the episode to its parent series
- A UNIQUE constraint on (`content_id`, `season_number`, `episode_number`) prevents duplicate episode entries
- `duration_minutes` is NOT NULL here since every episode has a known runtime

#### `watch_history`
Tracks what a user has watched and how far they got.

- `episode_id` is nullable — it is populated when a user watches a Series episode and NULL when watching a Movie
- `progress_percent`: INTEGER from 0–100, allowing the platform to show a "continue watching" row for content under 100%
- Multiple rows per (user, content) pair are allowed to track re-watches over time

#### `watchlist`
Represents content a user has saved to watch later.

- Composite PRIMARY KEY on (`user_id`, `content_id`) ensures a user cannot add the same title twice

#### `ratings`
Stores user scores (1–5) and optional written reviews for content.

- Composite PRIMARY KEY on (`user_id`, `content_id`) ensures one rating per user per title (a user can update but not add a second rating for the same content)
- `score` is constrained to integers between 1 and 5

---

## Relationships

The diagram below describes the relationships between entities:

- A **user** has zero or one active **subscription** (and may have historical ones)
- A **subscription** belongs to exactly one **plan**
- **Content** can belong to many **genres** (via `content_genres`), and a genre can cover many content items
- A **series** (content where `type = 'Series'`) has many **episodes**; a movie has none
- A **user** can have many entries in **watch_history**; each entry links to one piece of content and optionally one episode
- A **user** can add many items to their **watchlist**
- A **user** can rate many pieces of **content**; each piece of content can be rated by many users

---

## Optimizations

### Indexes

- **`idx_users_email`** on `users(email)`: The most frequent lookup in any auth system is by email. This index ensures login checks run in O(log n) time instead of a full table scan.

- **`idx_content_type`** on `content(type)`: Users frequently browse "All Movies" or "All Series" separately. This index speeds up those filtered queries significantly.

- **`idx_watch_history_user`** on `watch_history(user_id)`: Every homepage load requires fetching a user's watch history for the "Continue Watching" row. Without this index, this would scan the entire history table.

- **`idx_subscriptions_user_active`** on `subscriptions(user_id, is_active)`: Every API request needs to verify if the user has an active subscription. This composite index serves that check efficiently.

- **`idx_episodes_content`** on `episodes(content_id)`: Fetching all episodes of a series by its `content_id` is a very common operation, especially when a user opens a series page.

### Views

- **`active_subscribers`**: Pre-joins `users`, `subscriptions`, and `plans` to provide a ready-to-query view of all currently subscribed users with their plan details. Avoids repeating this join logic across multiple queries.

- **`top_rated_content`**: Pre-aggregates average ratings and rating counts per title, ordered by rating. Powers "Top Picks" or "Highly Rated" sections on the homepage without running GROUP BY aggregations each time.

---

## Limitations

- **No payment/billing tables**: The database tracks subscription plans but does not record actual payment transactions, invoices, or failed payment attempts. A production system would need a separate billing service.

- **Single current watch progress**: `watch_history` stores multiple rows per user per content, which is good for history, but tracking the *latest* progress requires querying the most recent `watched_at`. A production system might maintain a separate `resume_points` table for O(1) resume lookups.

- **No multi-language support per content**: A title has one `language` field. Real platforms serve content with multiple audio tracks and subtitles. This would require a separate `content_languages` junction table.

- **No cast/crew data**: There are no tables for directors, actors, or production studios. Adding these would significantly enrich search and discovery features.
