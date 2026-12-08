-- ============================================================
-- CS50 SQL Final Project: Streamify
-- Representative queries for the streaming platform database
-- ============================================================


-- ----------------------------------------------------------------
-- 1. INSERT: Add a new user to the platform
-- ----------------------------------------------------------------
INSERT INTO "users" ("username", "email", "password_hash", "date_of_birth", "country")
VALUES ('deeptanu', 'deeptanu@email.com', 'hashed_password_here', '2000-01-15', 'India');


-- ----------------------------------------------------------------
-- 2. INSERT: Subscribe a user to the Premium plan (plan_id = 4)
--    with a 30-day subscription starting today
-- ----------------------------------------------------------------
INSERT INTO "subscriptions" ("user_id", "plan_id", "start_date", "end_date", "is_active")
VALUES (1, 4, CURRENT_DATE, DATE(CURRENT_DATE, '+30 days'), 1);


-- ----------------------------------------------------------------
-- 3. INSERT: Add a movie to the platform
-- ----------------------------------------------------------------
INSERT INTO "content" ("title", "type", "description", "release_year", "age_rating", "language", "duration_minutes")
VALUES (
    '12th Fail',
    'Movie',
    'The true story of IPS Officer Manoj Kumar Sharma, who rose from poverty to crack the UPSC exam against all odds.',
    2023,
    'U/A 13+',
    'Hindi',
    147
);


-- ----------------------------------------------------------------
-- 4. INSERT: Log a user watching a movie (100% progress = watched)
-- ----------------------------------------------------------------
INSERT INTO "watch_history" ("user_id", "content_id", "episode_id", "progress_percent")
VALUES (1, 1, NULL, 100);


-- ----------------------------------------------------------------
-- 5. INSERT: User rates and reviews a movie
-- ----------------------------------------------------------------
INSERT INTO "ratings" ("user_id", "content_id", "score", "review")
VALUES (1, 1, 5, 'One of the most inspiring films ever made. A must watch!');


-- ----------------------------------------------------------------
-- 6. SELECT: Get a user's full watchlist with content details
-- ----------------------------------------------------------------
SELECT
    "content"."title",
    "content"."type",
    "content"."language",
    "content"."release_year",
    "watchlist"."added_at"
FROM "watchlist"
JOIN "content" ON "content"."id" = "watchlist"."content_id"
WHERE "watchlist"."user_id" = 1
ORDER BY "watchlist"."added_at" DESC;


-- ----------------------------------------------------------------
-- 7. SELECT: Find all Movies in a specific genre (e.g., Drama)
-- ----------------------------------------------------------------
SELECT
    "content"."title",
    "content"."release_year",
    "content"."language",
    "content"."duration_minutes"
FROM "content"
JOIN "content_genres" ON "content"."id" = "content_genres"."content_id"
JOIN "genres"         ON "genres"."id"  = "content_genres"."genre_id"
WHERE "genres"."name" = 'Drama'
  AND "content"."type" = 'Movie'
ORDER BY "content"."release_year" DESC;


-- ----------------------------------------------------------------
-- 8. SELECT: Get all episodes of a series, ordered by season/episode
-- ----------------------------------------------------------------
SELECT
    "content"."title"         AS "series_title",
    "episodes"."season_number",
    "episodes"."episode_number",
    "episodes"."title"        AS "episode_title",
    "episodes"."duration_minutes"
FROM "episodes"
JOIN "content" ON "content"."id" = "episodes"."content_id"
WHERE "content"."title" = 'Mirzapur'
ORDER BY "episodes"."season_number", "episodes"."episode_number";


-- ----------------------------------------------------------------
-- 9. SELECT: Get a user's continue-watching list
--    (content watched but not yet at 100%)
-- ----------------------------------------------------------------
SELECT
    "content"."title",
    "content"."type",
    "watch_history"."progress_percent",
    "watch_history"."watched_at"
FROM "watch_history"
JOIN "content" ON "content"."id" = "watch_history"."content_id"
WHERE "watch_history"."user_id"          = 1
  AND "watch_history"."progress_percent" < 100
ORDER BY "watch_history"."watched_at" DESC;


-- ----------------------------------------------------------------
-- 10. SELECT: Top 10 highest-rated content on the platform
--     (using the view defined in schema.sql)
-- ----------------------------------------------------------------
SELECT "title", "type", "avg_rating", "total_ratings"
FROM "top_rated_content"
LIMIT 10;


-- ----------------------------------------------------------------
-- 11. SELECT: Monthly revenue from active subscriptions
-- ----------------------------------------------------------------
SELECT
    "plans"."name"                     AS "plan",
    COUNT("subscriptions"."id")        AS "active_users",
    "plans"."price_monthly",
    COUNT("subscriptions"."id") * "plans"."price_monthly" AS "monthly_revenue"
FROM "subscriptions"
JOIN "plans" ON "plans"."id" = "subscriptions"."plan_id"
WHERE "subscriptions"."is_active" = 1
GROUP BY "plans"."id"
ORDER BY "monthly_revenue" DESC;


-- ----------------------------------------------------------------
-- 12. SELECT: Most-watched content (by number of unique viewers)
-- ----------------------------------------------------------------
SELECT
    "content"."title",
    "content"."type",
    COUNT(DISTINCT "watch_history"."user_id") AS "unique_viewers"
FROM "watch_history"
JOIN "content" ON "content"."id" = "watch_history"."content_id"
GROUP BY "content"."id"
ORDER BY "unique_viewers" DESC
LIMIT 10;


-- ----------------------------------------------------------------
-- 13. UPDATE: Mark a user's subscription as inactive (cancelled)
-- ----------------------------------------------------------------
UPDATE "subscriptions"
SET "is_active" = 0
WHERE "user_id" = 1
  AND "is_active" = 1;


-- ----------------------------------------------------------------
-- 14. UPDATE: Update watch progress for a piece of content
-- ----------------------------------------------------------------
UPDATE "watch_history"
SET "progress_percent" = 65,
    "watched_at"       = CURRENT_TIMESTAMP
WHERE "user_id"    = 1
  AND "content_id" = 1;


-- ----------------------------------------------------------------
-- 15. DELETE: Remove a title from a user's watchlist
-- ----------------------------------------------------------------
DELETE FROM "watchlist"
WHERE "user_id"    = 1
  AND "content_id" = 1;
