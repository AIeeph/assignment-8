# Streamy ER Diagram - Crow's Foot Notation

```mermaid
erDiagram
  USER {
    string id PK
    string username
    string theme_mode
    bool is_logged_in
  }

  MOVIE {
    string id PK
    string title
    string image_url
    string genre
    double rating
    string duration
    string description
    string platform
    bool is_series
    bool is_trending
  }

  REVIEW {
    string author
    string comment
    int rating
    datetime created_at
    string user_id FK
    string movie_id FK
  }

  SEARCH_HISTORY {
    string user_id FK
    string query
    datetime created_at
  }

  SAVED_MOVIE {
    string user_id FK
    string movie_id FK
    datetime added_at
    int party_size
  }

  WATCH_EVENT {
    string user_id FK
    string movie_id FK
    datetime watched_at
  }

  USER ||--o{ SAVED_MOVIE : saves
  MOVIE ||--o{ SAVED_MOVIE : is_saved_in

  USER ||--o{ WATCH_EVENT : watches
  MOVIE ||--o{ WATCH_EVENT : is_watched_in

  USER ||--o{ SEARCH_HISTORY : types

  USER ||--o{ REVIEW : writes
  MOVIE ||--o{ REVIEW : has
```

Crow's Foot notation shows table-like entities with attributes and relationship cardinalities. `||--o{` means one record on the left can connect to zero or many records on the right.
