-- KPI DASHBOARD (SELECT-only)
-- =========================


-- 1) Headline totals
SELECT * FROM analytics.vw_totals;


-- 2) Overall session metrics
SELECT * FROM analytics.vw_session_metrics;


-- 3) Activity trends
-- Daily Active Users (DAU)
SELECT *
FROM analytics.vw_dau
ORDER BY day DESC;

-- Monthly Active Users (MAU)
SELECT *
FROM analytics.vw_mau
ORDER BY month;

-- Weekly Active Users (WAU)
SELECT *
FROM analytics.vw_wau
ORDER BY week_start;


-- 4) Leaderboards
-- Top 10 movies by total minutes watched
SELECT *
FROM analytics.vw_movie_watch_time
ORDER BY total_minutes DESC
LIMIT 10;

-- Top 10 genres by total minutes watched
SELECT *
FROM analytics.vw_genre_watch_time
ORDER BY total_minutes DESC
LIMIT 10;

-- Top 10 users by total minutes watched
SELECT *
FROM analytics.vw_user_watch_time
ORDER BY total_minutes DESC
LIMIT 10;



-- 5) Ratings quality & popularity
-- Top 15 movies by average rating (min 5 ratings)
SELECT *
FROM analytics.vw_movie_ratings
WHERE rating_count >= 5
ORDER BY avg_rating DESC, rating_count DESC
LIMIT 15;

-- Genre ratings (min 200 ratings)
SELECT *
FROM analytics.vw_genre_ratings
WHERE rating_count >= 200
ORDER BY avg_rating DESC, rating_count DESC;


-- 6) Completion behavior
-- Top 20 movies by average completion (min 20 sessions)
SELECT *
FROM analytics.vw_movie_completion
WHERE sessions >= 20
ORDER BY avg_completion_ratio DESC, sessions DESC
LIMIT 20;


-- 7) Cross-metric insight (watch vs rating)
-- Movies with strong watch time and stable ratings (min 5 ratings)
SELECT *
FROM analytics.vw_movie_watch_vs_rating
WHERE rating_count >= 5
ORDER BY total_minutes DESC
LIMIT 20;


-- 8) Returning users
SELECT * FROM analytics.vw_returning_users;
