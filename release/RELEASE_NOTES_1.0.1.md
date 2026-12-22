# Umbrella Dead Chat 1.0.1

## Fixed

- Error "Client X is not connected" when a `say` command arrives from a client that is not in game.
- Chat line that was not relayed when another plugin sent its own chat message with the same author just before it.

## Renamed

The plugin was renamed from Dead Chat to Umbrella Dead Chat. If you have a build with the old name:

- Delete `addons/sourcemod/plugins/deadchat.smx`. With both files loaded, every line is relayed twice.
- The config is now `cfg/sourcemod/umbrella_deadchat.cfg`. Copy your values from `cfg/sourcemod/deadchat.cfg` and delete the old file. The ConVars keep the same names (`sm_deadchat_*`).

## Install

Extract `umbrella-dead-chat-1.0.1.zip` into the `cstrike/` folder, replacing the files, and change the map or run `sm plugins reload umbrella_deadchat`.

## Notes

- Requires SourceMod 1.12 or newer. Counter-Strike: Source only.
- Built against SourceMod 1.12.0-git7265.
