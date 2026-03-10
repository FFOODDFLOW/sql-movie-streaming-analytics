-- Seed Data: Movie Database
-- =========================

-- GENRES (static reference)

INSERT INTO genres (genre_name) VALUES
  ('Action'),
  ('Comedy'),
  ('Drama'),
  ('Horror'),
  ('Sci-Fi'),
  ('Romance'),
  ('Thriller'),
  ('Animation'),
  ('Documentary'),
  ('Fantasy'),
  ('Crime'),
  ('Mystery'),
  ('Adventure'),
  ('Family'),
  ('War');

-- USERS (1,000)

INSERT INTO users (username, email, country, created_at)
SELECT
  'user_' || gs AS username,
  'user_' || gs || '@example.com' AS email,
  (ARRAY['USA','Canada','UK','Australia','Philippines','Germany','Japan'])
    [1 + floor(random() * 7)] AS country,
  NOW() - (random() * INTERVAL '730 days') AS created_at
FROM generate_series(1,1000) AS gs;


-- MOVIES (2,000)

INSERT INTO movies (title, release_year, runtime_min, mpaa_rating, created_at)
SELECT
  'Movie ' || gs AS title,
  (ARRAY[1970,1980,1990,2000,2010,2020])
    [1 + floor(random() * 6)] + floor(random() * 10) AS release_year,
  80 + floor(random() * 60) AS runtime_min,
  (ARRAY['G','PG','PG-13','R','NC-17'])
    [1 + floor(random() * 5)] AS mpaa_rating,
  NOW() - (random() * INTERVAL '3650 days') AS created_at
FROM generate_series(1,2000) AS gs;


-- MOVIE <-> GENRE LINKS (random 1–3 genres/movie)
INSERT INTO movie_genres (movie_id, genre_id)
SELECT DISTINCT
  m.movie_id,
  g.genre_id
FROM movies m
JOIN genres g
  ON random() < 0.20;

-- Ensure every movie has ≥ 1 genre
INSERT INTO movie_genres (movie_id, genre_id)
SELECT
  m.movie_id,
  (SELECT genre_id FROM genres ORDER BY random() LIMIT 1)
FROM movies m
LEFT JOIN movie_genres mg
  ON m.movie_id = mg.movie_id
WHERE mg.movie_id IS NULL;

-- VIEWING ACTIVITY (50,000)
INSERT INTO views (user_id, movie_id, view_type, started_at, minutes_watched)
SELECT
  (1 + floor(random() * 1000))::int AS user_id,
  (1 + floor(random() * 2000))::int AS movie_id,
  (ARRAY['stream','rental'])[1 + floor(random() * 2)] AS view_type,
  NOW() - (random() * INTERVAL '180 days') AS started_at,
  NULL::int AS minutes_watched
FROM generate_series(1,50000);

-- Populate minutes_watched (bounded by runtime)
UPDATE views v
SET minutes_watched =
  LEAST(
    m.runtime_min,
    GREATEST(0, floor(random() * (m.runtime_min + 20))::int)
  )
FROM movies m
WHERE v.movie_id = m.movie_id
  AND v.minutes_watched IS NULL;


-- RATINGS (~30% of views)
INSERT INTO ratings (user_id, movie_id, rating, rated_at)
SELECT DISTINCT
  v.user_id,
  v.movie_id,
  (1 + floor(random() * 5))::int AS rating,
  v.started_at + (random() * INTERVAL '2 days') AS rated_at
FROM views v
WHERE random() < 0.30
ON CONFLICT (user_id, movie_id) DO NOTHING;
