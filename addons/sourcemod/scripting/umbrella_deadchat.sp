/*
 * Umbrella Dead Chat
 *
 * Lets alive players read the chat of dead players and spectators.
 *
 * Instead of building its own chat lines, the plugin copies the SayText2
 * message the game already sent to dead players and spectators and sends it
 * to the alive players who did not get it. The game picks the format
 * (*DEAD*, *SPEC*), each client translates it, and messages blocked by other
 * plugins (silent commands, admin chat, gags, antiflood) never get here.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

#include <sourcemod>

#pragma semicolon 1
#pragma newdecls required

#define PLUGIN_VERSION "1.0.1"

#define TEAM_T  2
#define TEAM_CT 3

public Plugin myinfo =
{
	name        = "Umbrella Dead Chat",
	author      = "Ayrton09",
	description = "Lets alive players read the chat of dead players and spectators",
	version     = PLUGIN_VERSION,
	url         = "https://github.com/Ayrton09/umbrella-dead-chat"
};

/* The chat line the game is sending right now (one Host_Say). */
enum struct ChatLine
{
	int  author;    /* client who typed it, 0 = nothing to relay */
	bool captured;  /* first SayText2 already read */
	int  team;      /* 0 = relay to all readers, TEAM_T/TEAM_CT = only that team */
	int  chat;
	char format[64];
	char name[MAX_NAME_LENGTH];
	char text[256];
	char param3[64];
	char param4[64];

	void Reset()
	{
		this.author   = 0;
		this.captured = false;
	}
}

ChatLine g_Line;
bool     g_bReceived[MAXPLAYERS + 1];

ConVar g_cvEnable;
ConVar g_cvDead;
ConVar g_cvDeadTeam;
ConVar g_cvSpec;
ConVar g_cvAdminsOnly;

public void OnPluginStart()
{
	if (GetUserMessageType() != UM_BitBuf)
	{
		SetFailState("Only games with bitbuf user messages (like CS:S) are supported.");
	}

	CreateConVar("sm_deadchat_version", PLUGIN_VERSION, "Umbrella Dead Chat version", FCVAR_NOTIFY | FCVAR_DONTRECORD);
	g_cvEnable     = CreateConVar("sm_deadchat_enable",      "1", "Relay dead and spectator chat to alive players. 0 = off, 1 = on", _, true, 0.0, true, 1.0);
	g_cvDead       = CreateConVar("sm_deadchat_dead",        "1", "Relay the all chat of dead players. 0 = off, 1 = on", _, true, 0.0, true, 1.0);
	g_cvDeadTeam   = CreateConVar("sm_deadchat_dead_team",   "1", "Relay the team chat of dead players to their alive teammates. 0 = off, 1 = on", _, true, 0.0, true, 1.0);
	g_cvSpec       = CreateConVar("sm_deadchat_spec",        "1", "Relay the all chat of spectators. 0 = off, 1 = on", _, true, 0.0, true, 1.0);
	g_cvAdminsOnly = CreateConVar("sm_deadchat_admins_only", "0", "0 = all alive players read it, 1 = only alive admins with the sm_deadchat_read override (default flag: j)", _, true, 0.0, true, 1.0);
	AutoExecConfig(true, "umbrella_deadchat");

	HookUserMessage(GetUserMessageId("SayText2"), OnSayText2);
	HookEvent("player_say", OnPlayerSay, EventHookMode_Pre);
	AddCommandListener(OnSay, "say");
	AddCommandListener(OnSay, "say_team");
}

public void OnMapStart()
{
	g_Line.Reset();
}

public void OnClientDisconnect(int client)
{
	if (client == g_Line.author)
	{
		g_Line.Reset();
	}
}

/* Before the game handles say/say_team: start tracking this line. */
Action OnSay(int client, const char[] command, int argc)
{
	g_Line.Reset();

	/* say can arrive from a client that is not connected or not in game yet. */
	if (client > 0 && g_cvEnable.BoolValue && IsClientInGame(client) && !IsFakeClient(client))
	{
		g_Line.author = client;
		for (int i = 1; i <= MaxClients; i++)
		{
			g_bReceived[i] = false;
		}
	}

	return Plugin_Continue;
}

/* The game sends one SayText2 per recipient. The first one with a relayed
 * format is stored; the rest mark who already got the line, as long as they
 * carry the same format and text (other plugins may send chat with the same
 * author in between). */
Action OnSayText2(UserMsg msg_id, BfRead msg, const int[] players, int playersNum, bool reliable, bool init)
{
	if (g_Line.author == 0 || msg.ReadByte() != g_Line.author)
	{
		return Plugin_Continue;
	}

	int chat = msg.ReadByte();
	char format[sizeof(ChatLine::format)];
	msg.ReadString(format, sizeof(format));

	if (!g_Line.captured)
	{
		if (!ClassifyFormat(g_Line.author, format, g_Line.team))
		{
			/* Alive chat, spectator team chat, no team yet, switched off, or a
			 * line another plugin sent with this author before the game's. */
			return Plugin_Continue;
		}

		g_Line.chat = chat;
		strcopy(g_Line.format, sizeof(ChatLine::format), format);
		msg.ReadString(g_Line.name, sizeof(ChatLine::name));
		msg.ReadString(g_Line.text, sizeof(ChatLine::text));
		msg.ReadString(g_Line.param3, sizeof(ChatLine::param3));
		msg.ReadString(g_Line.param4, sizeof(ChatLine::param4));
		g_Line.captured = true;
	}
	else
	{
		char name[sizeof(ChatLine::name)], text[sizeof(ChatLine::text)];
		msg.ReadString(name, sizeof(name));
		msg.ReadString(text, sizeof(text));
		if (!StrEqual(format, g_Line.format) || !StrEqual(text, g_Line.text))
		{
			return Plugin_Continue;
		}
	}

	for (int i = 0; i < playersNum; i++)
	{
		g_bReceived[players[i]] = true;
	}

	return Plugin_Continue;
}

/* Fired by the game right after the SayText2 messages of this line. */
Action OnPlayerSay(Event event, const char[] name, bool dontBroadcast)
{
	if (g_Line.captured && GetClientOfUserId(event.GetInt("userid")) == g_Line.author)
	{
		Relay();
	}

	g_Line.Reset();
	return Plugin_Continue;
}

void Relay()
{
	char text[sizeof(ChatLine::text)];
	strcopy(text, sizeof(text), g_Line.text);
	if (TrimString(text) == 0)
	{
		return;
	}

	bool adminsOnly = g_cvAdminsOnly.BoolValue;
	int clients[MAXPLAYERS];
	int count;

	for (int i = 1; i <= MaxClients; i++)
	{
		if (g_bReceived[i] || !IsClientInGame(i) || IsFakeClient(i) || !IsPlayerAlive(i))
		{
			continue;
		}

		int team = GetClientTeam(i);
		if ((team != TEAM_T && team != TEAM_CT) || (g_Line.team != 0 && team != g_Line.team))
		{
			continue;
		}

		if (adminsOnly && !CheckCommandAccess(i, "sm_deadchat_read", ADMFLAG_CHAT, true))
		{
			continue;
		}

		clients[count++] = i;
	}

	if (count == 0)
	{
		return;
	}

	/* No USERMSG_BLOCKHOOKS: plugins that filter chat per recipient (ignore
	 * lists) also filter the copy. Our own hook only re-marks the readers. */
	BfWrite msg = UserMessageToBfWrite(StartMessage("SayText2", clients, count, USERMSG_RELIABLE));
	msg.WriteByte(g_Line.author);
	msg.WriteByte(g_Line.chat);
	msg.WriteString(g_Line.format);
	msg.WriteString(g_Line.name);
	msg.WriteString(g_Line.text);
	msg.WriteString(g_Line.param3);
	msg.WriteString(g_Line.param4);
	EndMessage();
}

/* True if this chat format is relayed and its switch is on. Sets team to the
 * only team that may read it, or 0 for everyone. Spectator team chat
 * (Cstrike_Chat_Spec) and chat of alive players are never relayed. The game
 * also uses Cstrike_Chat_AllDead for players who have not picked a team yet;
 * those are not dead players and are not relayed either. */
bool ClassifyFormat(int author, const char[] format, int &team)
{
	int start = (format[0] == '#') ? 1 : 0;
	team = 0;

	if (StrEqual(format[start], "Cstrike_Chat_AllDead"))
	{
		int authorTeam = GetClientTeam(author);
		return g_cvDead.BoolValue && (authorTeam == TEAM_T || authorTeam == TEAM_CT);
	}
	if (StrEqual(format[start], "Cstrike_Chat_AllSpec"))
	{
		return g_cvSpec.BoolValue;
	}
	if (StrEqual(format[start], "Cstrike_Chat_CT_Dead"))
	{
		team = TEAM_CT;
		return g_cvDeadTeam.BoolValue;
	}
	if (StrEqual(format[start], "Cstrike_Chat_T_Dead"))
	{
		team = TEAM_T;
		return g_cvDeadTeam.BoolValue;
	}
	return false;
}
