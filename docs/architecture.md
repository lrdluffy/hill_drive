# Architecture
- `lib/physics.dart` and `lib/profile.dart`: game logic, independent of widgets.
- `lib/main.dart`, `game_page.dart`, `shop_page.dart`: screens.
- `lib/painter.dart`, `style.dart`: drawing and shared styles.
- `lib/audio.dart`: sound and its settings widget.

State is managed with `setState`. The home screen loads one `Profile` and passes it, with a `save` function, to the game and shop. Progress is stored as one JSON string in `shared_preferences`. There is no server.
