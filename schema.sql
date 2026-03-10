-- Movie Database Schema
-- =========================

-- USERS
CREATE TABLE users (
  user_id SERIAL PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  country VARCHAR(80),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- MOVIES
CREATE TABLE movies (
  movie_id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  release_year INT CHECK (release_year BETWEEN 1888 AND 2100),
  runtime_min INT CHECK (runtime_min > 0),
  mpaa_rating VARCHAR(10),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- GENRES
CREATE TABLE genres (
  genre_id SERIAL PRIMARY KEY,
  genre_name VARCHAR(60) UNIQUE NOT NULL
);

-- MOVIE <-> GENRE (many-to-many)
CREATE TABLE movie_genres (
  movie_id INT NOT NULL REFERENCES movies(movie_id) ON DELETE CASCADE,
  genre_id INT NOT NULL REFERENCES genres(genre_id) ON DELETE CASCADE,
  PRIMARY KEY (movie_id, genre_id)
);

-- VIEWING ACTIVITY
CREATE TABLE views (
  view_id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
  movie_id INT NOT NULL REFERENCES movies(movie_id) ON DELETE CASCADE,
  view_type VARCHAR(20) NOT NULL CHECK (view_type IN ('stream','rental')),
  started_at TIMESTAMP NOT NULL,
  minutes_watched INT CHECK (minutes_watched >= 0)
);

-- RATINGS
CREATE TABLE ratings (
  rating_id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
  movie_id INT NOT NULL REFERENCES movies(movie_id) ON DELETE CASCADE,
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  rated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (user_id, movie_id)
);

-- INDEXES (performance)
CREATE INDEX idx_views_user_started ON views(user_id, started_at);
CREATE INDEX idx_views_movie_started ON views(movie_id, started_at);
CREATE INDEX idx_ratings_movie ON ratings(movie_id);
