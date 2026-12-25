# Flutter REST API Practice

A Dart/Flutter learning project that practises sending HTTP requests to the JSONPlaceholder demo REST API and converting JSON responses into Dart objects.

## API operations demonstrated

- **GET** — fetch one todo by ID and retrieve the todo collection.
- **POST** — submit a new todo.
- **PUT** — submit an updated todo.
- **DELETE** — send a delete request for a todo.
- Filter the fetched in-memory list to identify completed todos.

The API calls are currently demonstrated from `main()` and their results are printed to the console. The Flutter screen is a minimal placeholder labelled “REST API Practice”; this repository is currently an API-learning exercise rather than a complete interactive todo UI.

## Tech stack

- Flutter and Dart
- `http` package for HTTP requests
- `dart:convert` for JSON decoding and encoding
- [JSONPlaceholder](https://jsonplaceholder.typicode.com/) demo API

## Run locally

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install).
2. Clone the repository and open its root directory.
3. Fetch dependencies and run:

   ```bash
   flutter pub get
   flutter run
   ```

Watch the run/debug console for the request results.

## Project structure

- `lib/main.dart` — example sequence of API operations and minimal Flutter entry screen.
- `lib/api_service.dart` — URL construction, GET/POST/PUT/DELETE requests, status checks, and JSON conversion.
- `lib/todo.dart` — typed `Todo` model and `fromJson` factory.

## Important note about the demo API

JSONPlaceholder is a fake REST API intended for testing and learning. It simulates write operations; POST, PUT, and DELETE requests do not provide a persistent production database. No real user data is stored by this project.

## Project status

A focused learning project for HTTP methods, JSON serialization, asynchronous Dart, and REST API response handling.
