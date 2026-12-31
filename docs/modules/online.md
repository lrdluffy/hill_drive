# Online race
## Server
`dart server/relay.dart` listens on port 8080 (or `PORT`). The file has no package dependencies, so it can be copied to any machine with Dart. Players enter `ws://<server-address>:8080`.
The server runs as the hill-relay systemd service on port 8080.

## Flow
One player creates a room with a code, others join with it. The host's selected terrain is used and the host starts the race. Each phone runs its own physics after a 3 second countdown and reports its distance every 0.2 s. Finishers rank by time, others by distance.

## Errors
Unknown, full, duplicate or already started rooms are reported. A player who disconnects during a race is marked as left so the others still get results.

## Limitations
The server trusts clients, keeps rooms in memory and has no TLS, authentication or reconnect.

## Code
`server/relay.dart`, `lib/race.dart` (connection), `lib/lobby_page.dart` (rooms), `lib/game_page.dart` (countdown, rivals, results).
