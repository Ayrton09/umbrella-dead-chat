# Umbrella Dead Chat

Lets alive players read the chat of dead players and spectators in Counter-Strike: Source.

Counter-Strike: Source only: it relies on the game's `Cstrike_Chat_*` chat formats. In games with protobuf user messages (CS:GO) it refuses to load.

- All chat of dead players (`*DEAD*`) and spectators (`*SPEC*`) reaches alive players.
- Team chat of dead players reaches their alive teammates only. The other team never sees it, admins included.
- Team chat of spectators stays among spectators.
- Uses the game's own chat message, so the format and language are the same as the normal chat, and nobody sees a line twice.
- Players who have not picked a team yet are not relayed.
- Messages hidden by other plugins (silent commands, `@` admin chat, gags, antiflood) are never relayed. Plugins that filter chat per player (ignore lists) also filter the relayed copy.

## Installation

Download `umbrella-dead-chat-1.0.1.zip` from the latest release, extract it into the `cstrike/` folder and change map or run `sm plugins load umbrella_deadchat`. The config is created at `cfg/sourcemod/umbrella_deadchat.cfg`.

Tested on Counter-Strike: Source (Windows dedicated server, SourceMod 1.12).

## ConVars

| ConVar | Default | Description |
|---|---|---|
| `sm_deadchat_enable` | `1` | Relay dead and spectator chat to alive players. |
| `sm_deadchat_dead` | `1` | Relay the all chat of dead players. |
| `sm_deadchat_dead_team` | `1` | Relay the team chat of dead players to their alive teammates. |
| `sm_deadchat_spec` | `1` | Relay the all chat of spectators. |
| `sm_deadchat_admins_only` | `0` | `1` = only alive admins with access to `sm_deadchat_read` read the relayed chat. |

## Admin overrides

With `sm_deadchat_admins_only 1`, readers need access to the `sm_deadchat_read` override (default flag `j`, chat). Change it in `addons/sourcemod/configs/admin_overrides.cfg`:

```
"sm_deadchat_read"	"b"
```

## License

GPLv3
