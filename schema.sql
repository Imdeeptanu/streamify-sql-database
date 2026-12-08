-- ============================================================
-- CS50 SQL Final Project: Streamify
-- A relational database for an OTT streaming platform
-- ============================================================


-- Subscription plans available on the platform
CREATE TABLE "plans" (
    "id"            INTEGER,
    "name"          TEXT    NOT NULL UNIQUE,
    "price_monthly" REAL    NOT NULL CHECK("price_monthly" >= 0),
    "max_screens"   INTEGER NOT NULL CHECK("max_screens" BETWEEN 1 AND 4),
    "video_quality" TEXT    NOT NULL CHECK("video_quality" IN ('SD', 'HD', 'FHD', '4K')),
    PRIMARY KEY("id")
);


-- Platform users
CREATE TABLE "users" (
    "id"            INTEGER,
    "username"      TEXT    NOT NULL UNIQUE,
    "email"         TEXT    NOT NULL UNIQUE,
    "password_hash" TEXT    NOT NULL,
    "date_of_birth" NUMERIC,
    "country"       TEXT    NOT NULL DEFAULT 'India',
    "created_at"    NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY("id")
);


-- User subscriptions (tracks history — a user can have multiple over time)
CREATE TABLE "subscriptions" (
    "id"         INTEGER,
    "user_id"    INTEGER NOT NULL,
    "plan_id"    INTEGER NOT NULL,
    "start_date" NUMERIC NOT NULL DEFAULT CURRENT_DATE,
    "end_date"   NUMERIC NOT NULL,
    "is_active"  INTEGER NOT NULL DEFAULT 1 CHECK("is_active" IN (0, 1)),
    PRIMARY KEY("id"),
    FOREIGN KEY("user_id") REFERENCES "users"("id"),
    FOREIGN KEY("plan_id") REFERENCES "plans"("id")
);


-- Content genres (Action, Drama, Comedy, etc.)
CREATE TABLE "genres" (
    "id"   INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    PRIMARY KEY("id")
);


-- Core content table (both Movies and Series)
CREATE TABLE "content" (
    "id"               INTEGER,
    "title"            TEXT    NOT NULL,
    "type"             TEXT    NOT NULL CHECK("type" IN ('Movie', 'Series')),
    "description"      TEXT,
    "release_year"     INTEGER CHECK("release_year" > 1880),
    "age_rating"       TEXT    NOT NULL DEFAULT 'PG' CHECK("age_rating" IN ('U', 'U/A 7+', 'U/A 13+', 'U/A 16+', 'A')),
    "language"         TEXT    NOT NULL DEFAULT 'English',
    "duration_minutes" INTEGER CHECK("duration_minutes" > 0),  -- NULL for Series
    "added_at"         NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY("id")
);


-- Junction table: many-to-many between content and genres
CREATE TABLE "content_genres" (
    "content_id" INTEGER NOT NULL,
    "genre_id"   INTEGER NOT NULL,
    PRIMARY KEY("content_id", "genre_id"),
    FOREIGN KEY("content_id") REFERENCES "content"("id"),
    FOREIGN KEY("genre_id")   REFERENCES "genres"("id")
);


-- Episodes for Series content
CREATE TABLE "episodes" (
    "id"               INTEGER,
    "content_id"       INTEGER NOT NULL,
    "season_number"    INTEGER NOT NULL CHECK("season_number" > 0),
    "episode_number"   INTEGER NOT NULL CHECK("episode_number" > 0),
    "title"            TEXT    NOT NULL,
    "duration_minutes" INTEGER NOT NULL CHECK("duration_minutes" > 0),
    PRIMARY KEY("id"),
    FOREIGN KEY("content_id") REFERENCES "content"("id"),
    UNIQUE("content_id", "season_number", "episode_number")
);


-- User watch history (tracks progress per movie or episode)
CREATE TABLE "watch_history" (
    "id"               INTEGER,
    "user_id"          INTEGER NOT NULL,
    "content_id"       INTEGER NOT NULL,
    "episode_id"       INTEGER,    -- NULL if the content is a Movie
    "watched_at"       NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "progress_percent" INTEGER NOT NULL DEFAULT 0 CHECK("progress_percent" BETWEEN 0 AND 100),
    PRIMARY KEY("id"),
    FOREIGN KEY("user_id")    REFERENCES "users"("id"),
    FOREIGN KEY("content_id") REFERENCES "content"("id"),
    FOREIGN KEY("episode_id") REFERENCES "episodes"("id")
);


-- User watchlist (saved content)
CREATE TABLE "watchlist" (
    "user_id"    INTEGER NOT NULL,
    "content_id" INTEGER NOT NULL,
    "added_at"   NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY("user_id", "content_id"),
    FOREIGN KEY("user_id")    REFERENCES "users"("id"),
    FOREIGN KEY("content_id") REFERENCES "content"("id")
);


-- User ratings and reviews for content
CREATE TABLE "ratings" (
    "user_id"    INTEGER NOT NULL,
    "content_id" INTEGER NOT NULL,
    "score"      INTEGER NOT NULL CHECK("score" BETWEEN 1 AND 5),
    "review"     TEXT,
    "rated_at"   NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY("user_id", "content_id"),
    FOREIGN KEY("user_id")    REFERENCES "users"("id"),
    FOREIGN KEY("content_id") REFERENCES "content"("id")
);


-- ============================================================
-- INDEXES
-- ============================================================

-- Speed up login/auth lookups by email
CREATE INDEX "idx_users_email" ON "users"("email");

-- Speed up filtering content by type (Movie vs Series)
CREATE INDEX "idx_content_type" ON "content"("type");

-- Speed up fetching a user's watch history
CREATE INDEX "idx_watch_history_user" ON "watch_history"("user_id");

-- Speed up checking active subscriptions for a user
CREATE INDEX "idx_subscriptions_user_active" ON "subscriptions"("user_id", "is_active");

-- Speed up fetching all episodes of a series
CREATE INDEX "idx_episodes_content" ON "episodes"("content_id");


-- ============================================================
-- VIEWS
-- ============================================================

-- All currently active subscribers with their plan info
CREATE VIEW "active_subscribers" AS
    SELECT
        "users"."id"       AS "user_id",
        "users"."username",
        "users"."email",
        "plans"."name"     AS "plan",
        "plans"."video_quality",
        "subscriptions"."end_date"
    FROM "users"
    JOIN "subscriptions" ON "users"."id" = "subscriptions"."user_id"
    JOIN "plans"         ON "plans"."id" = "subscriptions"."plan_id"
    WHERE "subscriptions"."is_active" = 1;


-- Top-rated content with average score and total number of ratings
CREATE VIEW "top_rated_content" AS
    SELECT
        "content"."id",
        "content"."title",
        "content"."type",
        ROUND(AVG("ratings"."score"), 2) AS "avg_rating",
        COUNT("ratings"."user_id")       AS "total_ratings"
    FROM "content"
    JOIN "ratings" ON "content"."id" = "ratings"."content_id"
    GROUP BY "content"."id"
    ORDER BY "avg_rating" DESC, "total_ratings" DESC;
