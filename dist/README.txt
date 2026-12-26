DDDA Coop 0.11.5 (alpha) - online co-op for Dragon's Dogma: Dark Arisen (Steam or GOG, 2 to 4 players)
=======================================================================================================

Each player needs the game (Steam or GOG, current version) on their own PC, and this same mod
version (0.11.5).
- Steam: guests must be Steam friends with the host. No IP address or port to set.
- GOG: players join by IP address (direct IP, UDP port 27101). See "GOG and direct IP" below.

Files: DDDA-Coop.exe (the launcher), dinput8.dll (the mod), coop.ini (settings). Keep them together,
in a folder of their own, not the game folder (the launcher copies what the game needs). The launcher
is in English, French, Italian, German and Spanish (globe button, bottom left).

Play
----
1. Open DDDA-Coop.exe. It finds the game (Steam or GOG). Both installed? "Settings" > "Game version":
   Steam or GOG. Not found: "Settings" > "Change…", pick the folder with DDDA.exe.
2. In "Play", pick a role:
   - "Host": loads their game; friends join them.
   - "Guest": joins the host with their own character, which takes a pawn's place.
   - "Solo": your normal game; what you earned in co-op is added to it.
3. Click "Launch the game". Your saves are first copied to Documents\DDDA Coop\Sauvegardes.
4. Guest: stay on the title screen until the launcher says "Connected!".
   Then press Start and load a game: you arrive in the host's world.
Several hosts at once on Steam? The host copies the code ("Lobby" > "Copy the code"); the guest pastes
it in their "Lobby" before launching. Without a code, a guest joins the first friend who hosts.

GOG and direct IP
-----------------
The GOG version has no Steam, so players join by address. "Play without Steam" (Settings) is always
on for GOG. Steam players can turn it on too, to play with a GOG friend or on a local network.
1. Host: launch the game. "Lobby" shows your addresses: "Copy the address" and send it to your friends.
2. Guest: "Guest", paste that address in "Lobby" (for example 192.168.1.20), then launch the game.
3. Same network (same router): nothing else to do.
   Over the internet: the host forwards UDP port 27101 on their router to their PC, or you all use a
   VPN that makes a local network, and the address it gives.
GOG only:
- Keep GOG Galaxy open and signed in: without it the game may stay on "Accessing server...".
- When you load a game, the GOG game may show "Connection failed" (GOG's pawn server): press A or
  Enter, the game loads.
- Your GOG Galaxy saves are copied at each launch to Documents\DDDA Coop\Sauvegardes\<date>\GOG.

In game
-------
- Help a downed player up: hold B next to them.
- Explore alone, or come back to the host: hold LB + RB + Y for 1.5 s (or F7).
- Grab a player or a small monster: RT.
- The Rift is closed during co-op. Avoid the game's online features.

After playing
-------------
- Guest: your own save is not loaded or saved. Experience, discipline and items your character
  earned wait in the game folder (coop_progress). To add them: "Solo", launch, load your game, save.
- "Remove the mod" restores the original game.
- A problem? "Log" > "Export the log", then send the file (Documents\DDDA Coop\Journaux).

Good to know
------------
- Alpha: keep copies of your saves.
- Steam: everyone's Steam status must be "Online", not "Invisible" or "Offline": friends do not see
  an Invisible player in the game. The launcher warns when it is.
- If the game folder already has another dinput8.dll (another mod), it is not replaced. If that mod
  loads other DLLs (a DLL loader such as "dinput8.dll hooks"), DDDA Coop copies itself as
  coop_dinput8.dll: add that name to the loader's list in its .ini, then launch again. Otherwise
  move that dinput8.dll elsewhere first.

What's new in 0.11.5
--------------------
- Fixed (issue #14): a guest whose Steam status was "Invisible" never got in ("Host found", then
  nothing). The host now accepts its friends even when they are Invisible. The launcher also warns
  when your own status is Invisible or Offline, and when the host does not answer.
- Fixed: after a death and "Retry", monsters could stay unmatched between the host and a guest for
  a few minutes (mostly on GOG). The mod now reads the part of the world you are in from the
  minimap, which is right at once after a reload.
- Players with 0.11.4 and 0.11.5 can still play together; the Invisible fix needs 0.11.5 for the
  host, the retry fix for every player.

What's new in 0.11.4
--------------------
- Fixed (issue #11): at the encampment, the training stuck: each player's lesson undid the other's.
  A game flag that one game undoes right after the other changed it is now kept to each game, and
  the training dummies are no longer shared.
- Fixed (issue #11): after a death and "Retry", a guest that was down (or in the host's area) stayed
  in its old world for a minute, with enemies only one player saw. The guest now reloads with the
  host, the same way the game's own retry does, and comes back at the checkpoint next to the host.
- Fixed: enemies spawned while a reload was going on could be matched with enemies far away on the
  other screens.
- With another mod's DLL loader in the game folder (such as "dinput8.dll hooks"), DDDA Coop can be
  loaded by it as coop_dinput8.dll (see "Good to know"). Fixed: loaded that way, after other mods,
  the guests' pad could stop driving their own character.
- Known issue (fixed in 0.11.5): after a "Retry", a guest's monsters could stay unmatched with the
  host's for a few minutes.
- Players with 0.11.3 and 0.11.4 can still play together; the retry fix needs 0.11.4 for the guest.

What's new in 0.11.3
--------------------
- Fixed (issue #10): small monsters could be killed by the host's copy of a guest. When a guest sends
  their own hits, the hits of that copy are now dropped on the host's side.
- Fixed (issue #10): two players entering the same area more than about five minutes apart could get
  different monsters. The host now keeps, for each area, the draw of the first entry, as long as
  someone enters it at least every 30 minutes.
- Fixed: on a guest's screen, a bandit hanging from a ledge or climbing, or held by a pawn, could be
  sent far away. The guest's game now handles these moves itself.
- Fixed: monsters could freeze for about 1.5 s on a guest's screen when the guest crossed from one
  part of the open world to the next.
- Checked with real bandits: a bandit lifted and thrown by the host stays in the host's hands on the
  guests' screens.
- Players with 0.11.2 and 0.11.3 can still play together; the same monsters for late arrivals need
  0.11.3 for the host and that guest.

What's new in 0.11.2
--------------------
- A guest's hits now count on the host's side (issue #10): until now only the host's copy of the guest
  could hurt the host's monsters, and it often missed, so monsters took several more seconds to die
  for the guest. A guest's own hits are now sent to the host and applied there.
- Fixed: a monster lifted or held by the host was seen by the guests at a far-away place (issue #10),
  and could die there on their screen. It is now seen in the hands of the player holding it.
- Small monsters can still be killed by the host's copy of a guest; no double damage was seen.
- Players with 0.11.1 and 0.11.2 can still play together, but a guest's hits only count when both
  the host and that guest have 0.11.2.

What's new in 0.11.1
--------------------
- Random spawns are the same for every player: the monsters and enemy groups the game draws when an
  area loads (Bitterblack Isle's random monsters included) now come from the same draw in every
  player's game, instead of each game drawing its own. Players entering the same area within about
  five minutes get the same monsters.
- Carried objects: a jar, a barrel or a crate another player carries is now seen in their hands on
  your screen, and is gone for everyone once it breaks.
- Fixed: a player let go by another one could, rarely, be kept in the air for a moment and then fall
  through the floor.
- Fixed: this README quoted the Discord switch with the wrong words.
- Everyone should update: random spawns only match when every player has 0.11.1.

What's new in 0.11.0
--------------------
- Discord Rich Presence: your Discord profile shows "Playing DDDA Coop" with what you are doing:
  your vocation and level ("Strider, level 200"), whether you host or joined and where you are
  ("Hosting in Pawn Guild, Gran Soren", "Guest in Verda Woodlands"), the number of players
  ("2 of 4") and the time played. Your vocation's icon shows in the corner of the logo.
- Place names come from your own game files, read when the game runs: the mod carries no game data.
- Nothing is sent anywhere but the Discord app on your own PC (its local connection). Your
  character's name is never shown.
- To turn it off: untick "Show what I am playing on my Discord profile (Rich Presence)" in the launcher,
  or put discord=0 in coop.ini. Without Discord open, nothing changes.
- Fixed: in a fight between players, a player held by another one could, rarely, be thrown about a
  thousand units away and fall. It is now put back where it stood.
- 0.11.0 plays with 0.10.2 (the message format did not change), but updating is recommended.

What's new in 0.10.2
--------------------
- Enemies are matched by the game's own spawn entries (the same on every PC), not by kind and place:
  no more enemies swapping or jumping when groups come and go as players split up (issue #4; the idea
  came from a fork shared in issue #6).
- The fights are the host's: each enemy plays the host's actions (attacks, turns, waits) instead of
  its own AI on each PC (issue #4: "the combat itself is still not synced").
- Bows and staves: the other players aim where their player aims, mouse aim included (issue #4: the
  arrows hit the ceiling).
- Objects a player moves (crates, barrels, thrown or pushed things) move in the other players' games too:
  each game sends the objects it moves, the others put theirs at the same place (issue #4).
- A player caught by a monster (an ogre's carry...) is no longer thrown thousands of units away on the
  other screens; a catch seen on one PC only is ended there.
- Fixed (issue #8): with the mod unzipped into the game folder itself, the launcher said "Could not copy
  dinput8.dll to the game folder" and did not start the game.
- Every player needs 0.10.2 (the message format changed).

What's new in 0.10.1
--------------------
- Fixed (issue #4): in the open world, enemies, townsfolk and the other players were seen far from where
  they are, or jumping, once the players stood in different parts of the map. The game counts places
  from the part of the map its own player is in (10000 units wide); the mod now sends places that
  every game reads the same way.
- Fixed: an enemy could be matched with another one of its kind up to 1500 units away, and jumped there.
- Fixed: an enemy the game made again at the same place in memory kept the old one's match.
- Every player needs 0.10.1 (the message format changed).

What's new in 0.10.0
--------------------
- The GOG version of the game is supported (the mod, the launcher and the backup of GOG Galaxy saves).
- "Play without Steam": local network or direct IP (UDP port 27101), for GOG, and for Steam players
  who want it. The host's addresses are in "Lobby", the guest pastes one there.
- "Settings" > "Game version": Steam or GOG, and "How the GOG version works".
- The launcher tells each step over direct IP: host ready, guest looking for the host, host found,
  no answer (with what to check), port already in use.
- An unsupported DDDA.exe: the launcher says which versions the mod needs, with the exe's fingerprint.
- The previous game's log is kept (coop.prev.log) and exported with the log: a crash is no longer
  lost when the game is started again.
- The Lobby no longer lists virtual machine network cards (VirtualBox, VMware, Hyper-V).

Licence: MIT for the mod's own code; MinHook and Roboto: see LICENCES.txt.
Unofficial mod, not affiliated with Capcom. Dragon's Dogma: Dark Arisen (c) Capcom.
