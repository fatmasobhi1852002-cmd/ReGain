# ReGain

ReGain is a Flutter app for identifying recyclable items and tracking their
environmental impact.

## Project structure

- `lib/main.dart` initializes the app-wide providers.
- `lib/app.dart` configures the app theme and initial route.
- `lib/core/` contains shared data, models, navigation, routes, theme, and widgets.
- `lib/features/` contains feature-specific screens and providers.

Authentication and scanning screens are connected to the app routes. Scanning
currently uses sample data; features without an implementation yet show a
placeholder screen.

## Run locally

```sh
flutter pub get
flutter run
```
