-- Analytics Views (Semantic Layer)
-- ================

CREATE SCHEMA IF NOT EXISTS analytics;


-- 1) Totals (headline counts)
CREATE OR REPLACE VIEW analytics.vw_totals AS
SELECT
  (SELECT COUNT(*) FROM users)   AS total_users,
  (SELECT COUNT(*) FROM movies)  AS total_movies,
  (SELECT COUNT(*) FROM views)   AS total_views,
  (SELECT COUNT(*) FROM ratings) AS total_ratings,
  (SELECT COUNT(*) FROM genres)  AS total_genres,
  (SELECT COUNT(*) FROM movie_genres) AS total_movie_genre_links;


-- 2) DAU (Daily Active Users)
CREATE OR REPLACE VIEW analytics.vw_dau AS
SELECT
  DATE(started_at) AS day,
  COUNT(DISTINCT user_id) AS dau
FROM views
GROUP BY DATE(started_at);


-- 3) MAU (Monthly Active Users)
CREATE OR REPLACE VIEW analytics.vw_mau AS
SELECT
  DATE_TRUNC('month', started_at)::date AS month,
  COUNT(DISTINCT user_id) AS mau
FROM views
GROUP BY 1;


-- 4) Session Metrics (overall engagement)
CREATE OR REPLACE VIEW analytics.vw_session_metrics AS
SELECT
  COUNT(*) AS total_sessions,
  ROUND(AVG(minutes_watched)::numeric, 2) AS avg_minutes_watched,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY minutes_watched)::numeric, 2) AS median_minutes_watched,
  COUNT(DISTINCT user_id) AS active_users,
  ROUND((COUNT(*)::numeric / NULLIF(COUNT(DISTINCT user_id), 0)), 2) AS sessions_per_active_user
FROM views;


-- 5) Movie Performance (watch time + sessions)
CREATE OR REPLACE VIEW analytics.vw_movie_watch_time AS
SELECT
  m.movie_id,
  m.title,
  SUM(v.minutes_watched) AS total_minutes,
  COUNT(*) AS sessions
FROM views v
JOIN movies m ON m.movie_id = v.movie_id
GROUP BY m.movie_id, m.title;


-- 6) Genre Performance (watch time + sessions)
CREATE OR REPLACE VIEW analytics.vw_genre_watch_time AS
SELECT
  g.genre_name,
  SUM(v.minutes_watched) AS total_minutes,
  COUNT(*) AS sessions
FROM views v
JOIN movie_genres mg ON mg.movie_id = v.movie_id
JOIN genres g ON g.genre_id = mg.genre_id
GROUP BY g.genre_name;


-- 7) Movie Ratings Summary
CREATE OR REPLACE VIEW analytics.vw_movie_ratings AS
SELECT
  m.movie_id,
  m.title,
  ROUND(AVG(r.rating)::numeric, 2) AS avg_rating,
  COUNT(*) AS rating_count
FROM ratings r
JOIN movies m ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title;


-- 8) Genre Ratings Summary
CREATE OR REPLACE VIEW analytics.vw_genre_ratings AS
SELECT
  g.genre_name,
  ROUND(AVG(r.rating)::numeric, 2) AS avg_rating,
  COUNT(*) AS rating_count
FROM ratings r
JOIN movie_genres mg ON mg.movie_id = r.movie_id
JOIN genres g ON g.genre_id = mg.genre_id
GROUP BY g.genre_name;


-- 9) Movie Completion (average minutes/runtime)
CREATE OR REPLACE VIEW analytics.vw_movie_completion AS
SELECT
  m.movie_id,
  m.title,
  ROUND(AVG(v.minutes_watched::numeric / NULLIF(m.runtime_min, 0))::numeric, 4) AS avg_completion_ratio,
  COUNT(*) AS sessions
FROM views v
JOIN movies m ON m.movie_id = v.movie_id
GROUP BY m.movie_id, m.title;


-- 10) User Watch Time (power users)
CREATE OR REPLACE VIEW analytics.vw_user_watch_time AS
SELECT
  u.user_id,
  u.username,
  SUM(v.minutes_watched) AS total_minutes,
  COUNT(*) AS sessions
FROM views v
JOIN users u ON u.user_id = v.user_id
GROUP BY u.user_id, u.username;


-- 11) WAU (Weekly Active Users)
CREATE OR REPLACE VIEW analytics.vw_wau AS
SELECT
  DATE_TRUNC('week', started_at)::date AS week_start,
  COUNT(DISTINCT user_id) AS wau
FROM views
GROUP BY 1;


-- 12) Returning Users (watched on >= 2 distinct days)
CREATE OR REPLACE VIEW analytics.vw_returning_users AS
SELECT
  COUNT(*) AS returning_users
FROM (
  SELECT user_id
  FROM views
  GROUP BY user_id
  HAVING COUNT(DISTINCT DATE(started_at)) >= 2
) t;


-- 13) Watch time vs rating (movie-level)

CREATE OR REPLACE VIEW analytics.vw_movie_watch_vs_rating AS
SELECT
  mw.movie_id,
  mw.title,
  mw.total_minutes,
  mw.sessions,
  mr.avg_rating,
  mr.rating_count
FROM analytics.vw_movie_watch_time mw
JOIN analytics.vw_movie_ratings mr
  ON mr.movie_id = mw.movie_id;

