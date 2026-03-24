# Movie Streaming Analytics (PostgreSQL)

This project demonstrates end-to-end database design, synthetic data generation, and analytics using PostgreSQL.  
It simulates a movie streaming platform and derives key engagement and content performance metrics using SQL views.

---

## Dataset Overview

The database contains synthetic but realistic data generated entirely in SQL:

- **1,000 users**
- **2,000 movies**
- **15 genres**
- **50,000 viewing sessions**
- **15,112 ratings**
- **6,086 movie–genre relationships**

Data integrity is enforced with primary keys, foreign keys, CHECK constraints, and UNIQUE constraints.

---

## Schema Design

The schema is normalized and includes:

- `users`
- `movies`
- `genres`
- `movie_genres` (many-to-many)
- `views` (streaming/rental sessions)
- `ratings`

Indexes were added on frequently queried fields to support analytics performance.

---


## Project Structure

```text
schema.sql              -- Table definitions and constraints
seed.sql                -- Synthetic data generation
analytics_views.sql     -- Reusable analytics views (semantic layer)
kpi_dashboard.sql       -- SELECT-only dashboard queries
screenshots/            -- KPI outputs for documentation
```
---

## Analytics & KPIs

Analytics logic is encapsulated in SQL views under an `analytics` schema, allowing reusable, Access-style saved queries.

---

### Headline Metrics
![Totals](Screenshots/01_kpi_totals.png)

---

### Engagement Metrics

#### Daily Active Users (DAU)
![DAU](Screenshots/03_dau_trend.png)

#### Weekly Active Users (WAU)
![WAU](Screenshots/05_wau_trend.png)

#### Monthly Active Users (MAU)
![MAU](Screenshots/04_mau_trend.png)

---

### Content Performance

#### Top Movies by Watch Time
![Top Movies](Screenshots/06_top_movies_watch_time.png)

#### Top Genres by Watch Time
![Top Genres](Screenshots/07_top_genres_watch_time.png)

#### Top Users by Watch Time
![Top Users](Screenshots/08_top_users_watch_time.png)

---

### Ratings & Quality

#### Top Movies by Average Rating
*(minimum 5 ratings to reduce noise)*  
![Movie Ratings](Screenshots/09_movie_ratings.png)

#### Average Rating by Genre
![Genre Ratings](Screenshots/10_genre_ratings.png)

---

### Completion Behavior

Average completion is calculated as: minutes_watched/runtime_min

![Completion](Screenshots/11_movie_completion.png)

---

### Watch Time vs Ratings

High engagement does not always correlate with higher ratings, showing that watch time alone is not a sufficient proxy for user satisfaction.

![Watch vs Rating](Screenshots/12_watch_vs_rating.png)

---

## Key Insights

- User engagement remains stable across days and weeks in the dataset.
- A small number of power users contribute disproportionately to total watch time.
- Movies with high completion rates are not always the highest rated.
- Genre-level ratings are tightly clustered, suggesting relatively uniform satisfaction across content types.
- Separating analytics into reusable SQL views enables clean, maintainable reporting.

---

## How to Reproduce

1. Run `schema.sql`
2. Run `seed.sql`
3. Run `analytics_views.sql`
4. Use `kpi_dashboard.sql` to explore KPIs

---

## Tools Used

- PostgreSQL  
- pgAdmin  
- SQL (DDL, DML, aggregations, views)
