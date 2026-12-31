# Tappeh-Navard (hill_drive)
A 2D hill-driving game built with Flutter. The game interface is Persian and right-to-left.

## Author
**Alireza Eftekhar Jahan Abad**: design, implementation, tests and documentation (solo project).
AI assistance (Claude) was used for code, artwork scripts and documentation.

## Features
Three cars, three terrains, race and endless modes, coins and fuel cans, upgrades, nitro, paint colors, sound settings, result sharing, saved progress, a ghost car of your best run, Persian/English, and online races for 2 to 4 players ([setup](docs/modules/online.md)).

## Requirements
Flutter 3.38.1 (stable), Android SDK and JDK 17.

## Run, test and build
    flutter create --platforms=android --org ir.mugiwaras --project-name hill_drive .
    flutter pub get
    flutter test
    flutter run
    flutter build apk --release

## CI/CD and download
GitHub Actions runs the tests on every push to `main` and builds the APK only if they pass. See the **Actions** tab for status. Pushing a `v*` tag publishes the APK under **Releases**.

## Documentation
[docs/README.md](docs/README.md), [CHANGELOG.md](CHANGELOG.md), [agent.md](agent.md)
