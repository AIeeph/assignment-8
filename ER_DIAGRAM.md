# Streamy ER Diagram - Chen Notation

```mermaid
flowchart LR
  %% Chen entities are rectangles
  USER[USER]
  MOVIE[MOVIE]
  REVIEW[REVIEW]
  SEARCH_HISTORY[SEARCH_HISTORY]

  %% Chen relationships are diamonds
  SAVES{SAVES}
  WATCHES{WATCHES}
  TYPES{TYPES}
  HAS_REVIEW{HAS}
  WRITES{WRITES}

  %% USER attributes are ovals
  user_id((id))
  username((username))
  theme_mode((theme_mode))
  is_logged_in((is_logged_in))

  user_id --- USER
  username --- USER
  theme_mode --- USER
  is_logged_in --- USER

  %% MOVIE attributes
  movie_id((id))
  title((title))
  image_url((image_url))
  genre((genre))
  rating((rating))
  duration((duration))
  description((description))
  platform((platform))
  is_series((is_series))
  is_trending((is_trending))

  movie_id --- MOVIE
  title --- MOVIE
  image_url --- MOVIE
  genre --- MOVIE
  rating --- MOVIE
  duration --- MOVIE
  description --- MOVIE
  platform --- MOVIE
  is_series --- MOVIE
  is_trending --- MOVIE

  %% REVIEW attributes
  review_author((author))
  review_comment((comment))
  review_rating((rating))
  review_created_at((created_at))

  review_author --- REVIEW
  review_comment --- REVIEW
  review_rating --- REVIEW
  review_created_at --- REVIEW

  %% SEARCH_HISTORY attributes
  search_query((query))
  search_created_at((created_at))

  search_query --- SEARCH_HISTORY
  search_created_at --- SEARCH_HISTORY

  %% Relationship attributes are also ovals
  saved_added_at((added_at))
  party_size((party_size))
  watched_at((watched_at))

  saved_added_at --- SAVES
  party_size --- SAVES
  watched_at --- WATCHES

  %% Chen cardinalities
  USER ---|"1"| SAVES
  SAVES ---|"N"| MOVIE

  USER ---|"1"| WATCHES
  WATCHES ---|"N"| MOVIE

  USER ---|"1"| TYPES
  TYPES ---|"N"| SEARCH_HISTORY

  MOVIE ---|"1"| HAS_REVIEW
  HAS_REVIEW ---|"N"| REVIEW

  USER ---|"1"| WRITES
  WRITES ---|"N"| REVIEW
```

Notation:

- rectangles are entities;
- diamonds are relationships;
- ovals are attributes;
- `1` and `N` show cardinality.
