# Changelog

## 1.0.1

- Fixed the error "Client X is not connected" when a `say` command arrives from a client that is not in game.
- Fixed a chat line that was not relayed when another plugin sent its own chat message with the same author just before it.

## 1.0.0

- First version: alive players read the all chat of dead players (`*DEAD*`) and spectators (`*SPEC*`), and the team chat of their dead teammates. Team chat never reaches the other team. Optional admin-only mode and a switch for each kind of chat.
