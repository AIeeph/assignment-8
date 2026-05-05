# Streamy Functions, Widgets, Models, and Services Diagram

```mermaid
flowchart TB
  main_fn["main()"]
  app["StreamyApp"]
  router["GoRouter routes"]
  app_state["AppState"]
  repo["MovieRepository"]
  local_store["StreamyLocalStore<br/>Chapter 15 local persistence"]
  cloud_sync["StreamyCloudSyncService<br/>Chapter 16 reactive cloud boundary"]
  live_api["LiveCatalogService<br/>TVMaze HTTP API"]

  login["LoginScreen"]
  home["HomeScreen"]
  detail["MovieDetailScreen"]
  genre["GenreScreen"]
  watchlist["WatchlistScreen"]
  profile["ProfileScreen"]
  planner["WatchPlannerScreen"]

  bottom_nav["MainBottomNav"]
  movie_card["MovieCard"]
  genre_card["GenreCard"]
  quick_sheet["MovieQuickSheet"]
  watch_control["WatchlistControl"]
  mood_wheel["MoodWheelPicker"]
  relation_panel["RelationshipSummaryPanel"]
  poster_dialog["PosterViewerDialog"]

  user_model["StreamyUser"]
  movie_model["Movie"]
  review_model["Review"]
  search_model["SearchHistoryEntry"]
  saved_model["SavedMovie"]
  watch_model["WatchEvent"]
  plan_model["WatchPlan"]
  snapshot_model["StreamyRelationshipSnapshot"]

  main_fn --> app
  app --> router
  app --> app_state
  app --> repo
  router --> login
  router --> home
  router --> detail
  router --> genre
  router --> watchlist
  router --> profile

  app_state --> local_store
  app_state --> cloud_sync
  app_state --> user_model
  app_state --> saved_model
  app_state --> watch_model
  app_state --> search_model
  app_state --> review_model
  app_state --> plan_model
  cloud_sync --> snapshot_model

  repo --> movie_model
  repo --> live_api
  live_api --> movie_model

  login --> app_state
  home --> repo
  home --> app_state
  home --> bottom_nav
  home --> movie_card
  home --> genre_card
  home --> quick_sheet
  home --> mood_wheel
  home --> planner

  quick_sheet --> watch_control
  quick_sheet --> app_state
  quick_sheet --> movie_model

  detail --> repo
  detail --> app_state
  detail --> poster_dialog
  detail --> movie_card
  detail --> review_model

  genre --> repo
  genre --> movie_card
  watchlist --> app_state
  watchlist --> movie_card
  profile --> app_state
  profile --> bottom_nav
  profile --> relation_panel
  relation_panel --> app_state
  planner --> app_state
  planner --> plan_model

  saved_model -. "SAVES relationship" .-> user_model
  saved_model -. "SAVES relationship" .-> movie_model
  watch_model -. "WATCHES relationship" .-> user_model
  watch_model -. "WATCHES relationship" .-> movie_model
  search_model -. "TYPES relationship" .-> user_model
  review_model -. "WRITES / HAS relationship" .-> user_model
  review_model -. "WRITES / HAS relationship" .-> movie_model
```

## Reading the Diagram

- `main()` creates `StreamyApp`, which owns the router, app state, and repository.
- Screens use `AppState` for user actions and `MovieRepository` for movie data.
- `StreamyLocalStore` represents Chapter 15 local persistence concepts.
- `StreamyCloudSyncService` represents Chapter 16 cloud/reactive data concepts.
- The model layer follows the Chen ER diagram: users save movies, watch movies, type searches, and write reviews.
