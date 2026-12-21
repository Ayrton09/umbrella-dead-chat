# Umbrella Dead Chat 1.0.0

Lets alive players read the chat of dead players and spectators on Counter-Strike: Source.

## Install

Extract `umbrella-dead-chat-1.0.0.zip` into the `cstrike/` folder and change the map or run `sm plugins load umbrella_deadchat`. The config is created at `cfg/sourcemod/umbrella_deadchat.cfg`.

## Included Files

```text
addons/sourcemod/plugins/umbrella_deadchat.smx
addons/sourcemod/scripting/umbrella_deadchat.sp
```

## Features

- All chat of dead players (`*DEAD*`) and spectators (`*SPEC*`) reaches alive players.
- Team chat of dead players reaches their alive teammates only. The other team never sees it, admins included.
- Team chat of spectators stays among spectators.
- Uses the game's own chat message: same format and language as the normal chat, and nobody sees a line twice.
- Messages hidden by other plugins (silent commands, `@` admin chat, gags, antiflood) are never relayed.
- A switch for each kind of chat and an optional admin-only mode (`sm_deadchat_admins_only`, override `sm_deadchat_read`, flag `j` by default).

## Notes

- Requires SourceMod 1.12 or newer. Counter-Strike: Source only.
- Built against SourceMod 1.12.0-git7265.
- Chat plugins that replace the game's chat line with their own (colored tags and similar) decide themselves who sees those lines.
