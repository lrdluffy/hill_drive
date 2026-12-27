# Setup
Install Flutter 3.38.1, the Android SDK and JDK 17, then follow the commands in the [README](../README.md).

## Pipeline
`.github/workflows/ci.yml` has two jobs. `test` runs `flutter test`. `build` depends on it, builds the release APK and uploads it as an artifact. For a `v*` tag it also creates a GitHub Release using `docs/release-notes/<tag>.md`, so add that file before tagging.

## Common problem
A Gradle version error means the Flutter version differs from the one above.
