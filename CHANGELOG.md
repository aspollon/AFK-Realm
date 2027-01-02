# Changelog

## 1.3.133

- Play in AFK Realm empties the game's Cache first; until now only AFK Client did.
- AFK Client deletes the Cache file by file: one write-protected or locked file stopped the whole deletion without a word. The line under Play says whether it worked.

## 1.3.132

- CoA Custom > Install / update: if it stops while the race settings are made anew, the settings from before come back. The template stayed until now, and the next install took its values ("bots use custom races" off) for the user's own.
- "Bots use custom races" is on for new servers (with mod-custom-races of 1 January 2027).

## 1.3.131

- Server build: when Visual C++ itself crashes (C1001, D8040), AFK Realm builds once more, one project at a time, instead of giving up.

## 1.3.130

- Modules: new description of mod-hearthcraft (0.2: no mini-game, qualities from common to legendary, opens in place of the cooking window).
- German: the 39 texts that were still English (Freeborn, Seamless Sea).
- Needs mod-subclass and mod-custom-races of 1 January 2027 for CoA core 89aecd3; the older core patches no longer apply there.

## 1.3.129

- Modules: mod-hearthcraft in the list (cooking by hand as a small game over the fire, a cookbook, invented dishes; works without a language model, too).

## 1.3.128

- Add-ons by AFK Realm: Addon Satchel, one bag on the minimap for the buttons of all add-ons. Built into AFK Realm, offered to the players and used in the owner's own game by choice.

## 1.3.127

- Modules: mod-everember in the list (veiled relics and the Everember Reliquary: items invented by the language model, a recipe tree; requires mod-ollama-chat-coa).

## 1.3.126

- Hearthbound UI brings the Living Inn (1.1.0, needs the new AFK64.exe): `InnCast.cfg` and `InnWalk.cfg` go into the game folder with it, are optional in the player pack and come and go with the Hearthbound switch in the AFK Client.

## 1.3.125

- Voices in the client pack: when AFK Realm renews AFK64.exe in the owner's game folder (client pack, ZIP for the other players, CoA setup, the "new game client program" banner), it now renews the voice plugin and the Companion Voice add-on of the same release too, when they are installed. Only the exe was renewed before, so the pack carried the add-on of the day the voices were installed and AFK Client put it over newer files: every NPC spoke with a male voice and the Spoken Players voices were not used. The Voices page's settings stay.

## 1.3.124

- Client ZIP for other computers: it carries `Data/Retail/RetailRaces.csv` and `RetailPrefetch.txt` of AFK64.exe. The CoA Custom package's copies were left out because the exe brings its own, but the exe's own files did not go in either. In a game folder filled from that ZIP, Worgen and Dracthyr were their old models: no second form at the character creation, and Two Forms and Visage changed nothing in game.

## 1.3.123

- Custom races: the racial files carry every script binding of mod-custom-races' racials.sql. A binding written on the INSERT's own line was not read (Quillboar: Bristling Retaliation), of two scripts for one spell only the last was kept (Savage Bite did not bleed), and the Dreamtalon's had none, so Call of the Pack summoned nothing and Dream Chase ran on in a fight. The files are written again once at the next server start.

## 1.3.122

- Custom races: the racial files are written again at the server start after a race got a section of its own (1.3.121's Murloc Alliance), and once after this update. Murloc Alliance had its section back but still no racials.

## 1.3.121

- Custom races: Murloc Alliance (30) is no longer taken over by the client's NPC row Troglodyte (46). The package writes the Murlocs under the file name Troglodyte, the races page then took row 46 for that section: Murloc Alliance became a male-only "Troglodyte" without racials. Its section is now Troglodyte30, a client copy sitting on a package race's number is taken out at the next start, and the races page only describes a section that belongs to its own row.

## 1.3.120

- Custom races: the racial rows (CustomRaces.RacialsFolder and its race files) are written again at every server start when they were never written. A failure of the races page after the CoA Custom install was swallowed before, and every custom race then played with its base race's racials only (Dreamtalon with the Night Elf's, Dracthyr with the Human's, no Visage). The failure now goes to the log and to logs/races-refresh.txt (part of the help zip).

## 1.3.119

- Modules: mod-parked-mounts in the list (mounts called to your side, left standing where you get off, a click to ride, names).

## 1.3.118

- AFK Client: Settings › Spoken Players voices installs the voicepack on the player's own PC (Spoken.cs); the Voices page offers its button only where AFK Realm runs on the playing Windows PC and otherwise points players to the AFK Client.

## 1.3.117

- Voices page: Companion Voice can speak with sahnetee's Spoken Players voicepack (SAPI voices, one per people and sex, installed by its own setup). New switch "Speak with the Spoken Players voices" (spoken in AFKDefaults.lua) and the button "Install Spoken Players voicepack", which downloads the setup from spokenplayers.sahnet.ee and starts it; the page shows how many of its voices Windows has (ClientVoices.SpokenVoices). Needs the voices release 0.7.28.

## 1.3.116

- Seamless Sea: its ship archive carried whole client tables (CreatureDisplayInfo, Spell, Item and more) from the CoA client it was built from, read after everything else; they hid what CoA Custom 2.0.8 added (the Dreamtalon had no display and the character creation crashed) and AFK Realm's own patch. Those tables are now hidden in the ship archive and rebuilt as the client's current table plus the ship rows in patch-ZZZZZZZY-SeamlessTables.MPQ, again whenever the client's archives change.

## 1.3.115

- AFK Client: the game's Cache folder is cleared on every start, not only after an update, so changed items, creatures and quests always show their current values.
- Russian and Simplified Chinese: thirteen texts (the Immersion Life module card and the loot filter on the Auctions page) had been saved as question marks; translated again.

## 1.3.114

- Fixes for other authors' modules that broke on the CoA core (engine/patches-modules/<module>--<what>.patch): reset before each module update and build, applied after AFK's core patches, left out once upstream fits again. First one: mod-aoe-loot after its 23 December update for stock AzerothCore (Group::GetRolls returns std::vector<Roll*> in the CoA core).

## 1.3.113

- New module in Modules by AFK Realm: mod-seamless-sea (Kalibros' Seamless Sea from Esteria: own ships, open sea between the continents without loading screens). Its client archives (Patch-ZZZ…Seamless*.MPQ, about 850 MB) are files of the module's newest release; AFK Realm puts them into the owner's game when the module's add-ons are installed and removes them with the module, and the player ZIP / AFK Client carry them (SeamlessClient.cs).

## 1.3.112

- Freeborn gets its own setup page (Manage › Modules › Set up Freeborn): the ways, starting standing, the choice window and bots of any people.

## 1.3.111

- New module in Modules by AFK Realm: mod-freeborn (a way of one's own: Alliance, Horde or Freeborn for every people, any starting area, bots of any people on either side; new character creation, needs AFK64).
- The newest AFK64 client (Living Voices 0.7.25): ship previews, Zandalari destroyers, coasts across the Great Sea on the horizon, CDN misses after a dropped connection no longer block a model for a day.

## 1.3.110

- CoA Custom install: the package folder is also found one or two folders down (a ZIP extracted into a folder of its own name), and choosing the player ZIP AFK Realm makes instead of the package now says so.
- The CoA Custom install log no longer writes each line once per earlier install.
- Ollama chat: mod-playerbots' own language-model chat (CoA Mind) is switched off with it, so bots do not answer twice.

## 1.3.109

- **CoA Custom 2.0.8.** Its new race, the Dreamtalon (64, Alliance, male only), starts like the Night Elf. `69_fixes_2026_12.sql` (the Forgotten and the Twins can chat again, the Beginner's Book of Ascension in Deathknell, Resilient Constitution for the vanilla classes) and `70_dreamtalon.sql` (its racials, hatchlings and start) run with the other world content. Call of the Pack and Pack Frenzy come with mod-custom-races.

## 1.3.108

- The racial patch follows CoA core 5e85c0f: its script list moved, so the build no longer stops at it.

## 1.3.107

- Ollama chat: a new tab, **Memory & townsfolk**: the world's memory of real players (how much goes into a prompt, how fast word travels, bots passing on rumours, conversations remembered) and townsfolk who answer when spoken to, speak first and may ask for help.
- Personal Journey: tasks raise reputation with the quest giver's faction (can be turned off on its setup page).
- Personal Journey: settings for the saga - acts per saga, tasks per act, a choice after every act and the standing it wins.
- Personal Journey: a World events tab - how often the world stirs around a hero, how long an event lasts, how big a raid gets, foes striking back after a choice, world bosses.

## 1.3.106

- **New module: Personal Journey** (mod-personal-journey) in Manage › Modules: quests written for each character by the language model, one long story with reasons, journeys across the world, rewards for the hero's class, heirlooms and the Adventurer's Journal. It brings mod-ollama-chat-coa along; its own setup page sits with the other module cards. A server that already has it from GitHub keeps it, now listed as AFK Realm's own and updated with the server.
- Every language complete again: German (257 missing texts), French, Spanish, Brazilian Portuguese, Russian and Simplified Chinese (962 each: the CoA Custom setup, Hearth & Home, the Ollama chat page, the bots dashboard, presets, the update schedule and the setup wizard).

## 1.3.105

- **Ollama chat setup: free Google AI Studio in two clicks.** *Get a free Google key ...* opens the key page; *Use Google AI Studio* fills in the service, address, Gemma 4 26B as the model and a chain of fallbacks (Gemma 4 31B, Gemini 3.5 Flash-Lite, Gemini 3.1 Flash-Lite). Paste the key and save.
- Ollama chat setup: *Fallback model* takes several models, separated by commas, asked in turn when the one before does not answer (needs mod-ollama-chat-coa from 2026-12-20).
- Ollama chat setup: *Local fallback address* and *Local fallback model*, your own Ollama as the last link when every hosted model fails.
- Module client patches may bring map layouts (`World\Maps\...`): Hearth & Home's empty house interior map.

## 1.3.104

- Hearthbound UI also brings its loading screens: 60 hand-painted camp scenes, picked at random per continent. They come and go with the Hearthbound switch like the rest of it.
- Ollama chat setup: *Check the connection* also works for online services in the OpenAI or Anthropic format (Google AI Studio, OpenRouter, ...). It used to ask every address for Ollama's model list and reported 404.

## 1.3.103

- **Fix: CoA Custom setup failed with "The CoA package file is incomplete after the copy: …/Data/Retail/RetailRaces.csv"** when AFK64.exe is installed. AFK64.exe brings its own retail race map and housing prefetch list and puts them in place after the package copy; the check after the copy now leaves those two files to the exe, as it already did for its shaders and tables.

## 1.3.102

- **Hearth & Home has its own setup page** (Manage › Modules, once the module is installed): camp kit and gear prices, where camps may stand, resting and travel times; plot, expansion, house and decor prices in gold, plot sizes and distances, pieces per plot and co-builders; the retail house interior (rooms, room price, free decor, repair discount, house hearthstone). Phase bits, room templates and the editor's rate limit stay in the .conf.
- **New: Add-ons by AFK Realm.** Client-only extras, no server module and no rebuild. For each the owner chooses "Offer it to my players" and "Use it in my own game". Offered add-ons go into the player pack as optional files; the AFK Client shows a switch for each (off by default), downloads the files only when switched on, parks them as `.off` when switched off and clears the game's Cache either way. An add-on appears here once its repository has a version tag. First entry: Hearthbound UI (aspollon/hearthbound-ui), never handed out through "Add-ons for your players".

## 1.3.101

- **The race choice of CoA Custom stays intact.** When `CustomRaces.UseCoAUI` was missing or reset on a server, the client patch (`patch-ZZZZZZZZ.MPQ`) carried mod-custom-races' old `CustomRaces.lua` selector again. It laid the race buttons out a second time over CoA Custom's own choice: bigger icons that moved when switching, Hide Races without effect and the Subclass Races group (The Twins, Two-Headed Ogre) gone. The client patch now leaves `CustomRaces.lua` and its GlueXML.toc line out whenever the client has CoA Custom's race choice, whatever the setting says.

## 1.3.100

- **AFK Client clears the game's `Cache` after a server update.** It did so only when it downloaded game files; a core or module update changes items, creatures and quests on the server without changing any file in the game folder, so players kept the old values. The public manifest now carries `serverRevision` (a hash of `Dependencies\revisions.txt`); the AFK Client clears the Cache when it changes and also when the client package was built again. A Cache that cannot be deleted (a locked file) is tried again on the next start. (Reported on Discord.)

## 1.3.99

- **Housing and other retail assets:** the CoA64 release now carries `RetailPrefetch.txt`; AFK Realm installs it and the client's `RetailRaces.csv` into the game folder even when `AFK64.exe` is already current. The exe caches the listed housing models, textures and WMO groups in the background on first start (`Logs\RetailPrefetch.log`). The same CoA64 build accepts models with a missing lower-detail skin instead of replacing them with an error cube, retries CDN misses after ten minutes instead of twelve hours, and keeps a downloaded file usable when the cache write fails.

## 1.3.98

- **Map data on Windows: the CoA DBC step no longer fails with "[WinError 6] The handle is invalid".** The tools AFK runs for map data now get a standard input too; without one, Python's own subprocess calls in the core's client_dbc.py failed, the run stopped and the server had no map data ("Failed to find map files for starting areas").

## 1.3.97

- **Repair graphics leaves the HD pack's own shaders out too** (unless "Keep the pack's own shaders" is on), so a pack installed before 1.3.96 stops flickering with one click; the confirmation says so.

## 1.3.96

- **HD pack: its own shaders are left out by default.** Feles Noctis confirmed that the red, green and blue flicker on Lumenveil and LuxVelum goes away without the pack's `.bls` shaders, which sit in `patch-ZXA.MPQ` and, in the newer pack, `patch-ZXE-HD.MPQ`; they flicker even with every version translated (1.3.95 found nothing missing). "Install / apply" now marks them deleted in both archives' hash tables, in place (`MpqArchive.Hide`): the game uses its stock shaders, fonts, textures and models stay. A new switch "Keep the pack's own shaders" (off) brings them back by copying the two archives from the pack again. Why the pack's shaders draw wrongly through AFK64.exe's Vulkan device is not found yet.

## 1.3.95

- **HD pack flicker on Lumenveil and LuxVelum (red, green, blue, magenta when the camera turns).** The newer Ultra-HD pack keeps `.bls` shaders in both `patch-ZXA.MPQ` and `patch-ZXE-HD.MPQ`. The shader translator gave each shader a Vulkan module only for the copy it took to be the load order's winner (alphabetical); when AFK64.exe loaded the other copy, its md5 had no module and the geometry flickered. The translator (`coa64-2026-12-09`) now also translates every other copy any archive holds, so the load order no longer matters; it translates again once on the next start. Shaders it refuses are now named in the log and reported like failures. `docs/2026-11-21-vulkan-shaders.md`. Reported by CRASH and Feles Noctis.

## 1.3.94

- **Database → Quick tweaks:** a new tab with small, vetted changes to the server's data, each with a short description. Before a tweak changes a row, AFK Realm keeps the statement that puts it back (`afk_modules.tweak_undo`), so **Reset** restores the original exactly; active tweaks are applied again before every worldserver start, so updates do not undo them. The first three: one [SERVER] in announcements instead of two, the greeting after login (message of the day, or none), and bigger stacks for consumables, reagents and trade goods (20 to 1000). More can be added on request. (Idea: Feles Noctis.)
- The CoA Custom update hint of 1.3.92 is translated.

## 1.3.93

- **Authserver starts again after the latest CoA update.** CoA added hardware-ID bans that are switched on by default but need a secret key (`HWID.Secret`); without it the authserver stops right after "Added realm". AFK Realm now switches `HWID.Enabled` to 0 in authserver.conf and worldserver.conf when no secret of at least 32 characters is set, at the update and before every start. An admin who sets a secret keeps HWID on. (Reported by Matias1020.)

## 1.3.92

- **CoA Custom: parts added later are noticed.** il added Client 23 to 2.0.7 after its release (it carries RetailMountIcons.csv, without which every retail model such as the Ethereal stays white). AFK Realm only compared version numbers, so a 2.0.7 downloaded before that never got it. It now remembers the release's ZIPs at each download and shows "CoA Custom 2.0.7 got new or fixed files" when one is added or replaced; the update fetches only what changed.

## 1.3.91

- **AFK Client clears the game's Cache after an update.** When an update downloaded or removed files, the launcher deletes the game's Cache folder before the start, so the game forgets old item, creature and quest values; the status line says so. (Suggested by CRASH.)

## 1.3.90

- **Game client > Repair graphics.** One button for flickering, black or red textures after an update: on a CoA server it fetches the newest AFK64.exe, then translates the Vulkan shaders again from the game folder's own archives (also when nothing looks out of date) and clears the game's cache. Meant for players who play on the server PC itself and never install the client pack.

## 1.3.89

- **Add-ons for your players: module add-ons can be held back.** They were always handed out; now they can be unticked like those of the CoA Custom package, with a confirmation, so GM and developer tools (AzerCoreOps, the Dev Menu) or a library a module brings (Ace3) stay in the owner's game only. Unticked add-ons are left out of the registration page's client pack, the AFK Client and the complete CoA player ZIP, which until now also ignored the unticked CoA Custom add-ons.

## 1.3.88

- **New module: Hearth & Home (mod-hearth-and-home).** Modules by AFK Realm list it. Players pitch a camp anywhere in the open world with its add-on HearthAndHome (`/camp` or the minimap button), furnish it from about 40 pieces of camp gear, arrange them, rest by the fire like at an inn and travel home every 30 minutes. Camps are phased, so only players nearby see them; they live in the characters database. AFK Realm hands the add-on out like those of the other modules. First of six steps towards player housing.

## 1.3.87

- **CoA Custom 2.0.7's new races and racials.** The Quillboar (108) starts like the Tauren, the Satyr (117) like the Blood Elf and the Tortollan (126) like the Dwarf. The Harpy's new Take Wing uses the Kyrian hover script (the server patch afk-1.9.8-racials knows the Harpy by name and learns, cools down and binds her own copy, 15000565). Before each start, after `race_looks.sql`, `67_murloc_player_display.sql` runs too, so the Murloc keeps its player model that wears armor; `68_starter_kit.sql` (Travel Permit and Vanity Collection Sync for the vanilla classes) runs once like the other world content. The racial rows and the Quillboar/Tortollan scripts come with mod-custom-races.

## 1.3.86

- **CoA Custom downloads no longer fail with "(429) Too Many Requests".** An update of CoA Custom fetches only the files that changed, each by a range request to the GitHub release, and a large release could make GitHub refuse further requests. Each changed file now takes one request instead of two, a ZIP with more than 100 changed files is downloaded whole, and when GitHub answers 429 or 503 AFK Realm waits as long as GitHub asks (or 15, 30, 60, 120 seconds) and goes on, saying so in the progress line, instead of giving up after three quick tries.

## 1.3.85

- **"Only check for updates".** Maintenance > Updates has a new button that looks for every kind of update at once (AFK Realm, server code, module patches that would not fit, the game client program, the game client, CoA Custom, missing modules and races) without installing anything, and lists what it found, or says that everything is up to date. The bar at the top shows the same news afterwards, to install when you are ready.
## 1.3.84

- **CoA updates no longer stop on a taken spawn guid.** A CoA core update that inserts creatures or gameobjects under fixed guids failed with `Duplicate entry '12101022' for key 'creature.PRIMARY'` when added content (CoA Custom's and others) already had a spawn there, and the worldserver or dbimport stopped. Before the updates run, AFK now moves such a spawn to a free guid together with its addon, event, pool, formation and script rows; the update then inserts its own. Updates that delete those guids themselves are left alone. Nothing to restore: "Try again" finishes the update.
- **Links to the new CoA community site.** coa-development.org moved to https://conquestofazerothcore.to/ : the client links in the setup, the default "Game client / launcher" link of the public account page (a saved old link is replaced as well), the AFK Client's "Full game client" button and the download error message point there. The public page and the button note that the site needs a free account, which also keeps the client up to date (#36).
## 1.3.83

- **No "hand changes" that only take the module patches out.** When an update had reset the source of mod-playerbots or the core to the downloaded version without recording it, the next build saved the difference as `Patches\<target>\...-hand-changes.patch`: every module patch reversed, which then went into every build and built the server without them. A source back at the downloaded version is no longer saved as a change, and a saved patch that does nothing but take the module patches out is set aside (`.not-a-change`) with a note.

## 1.3.82

- **Glowing eyes and other textured effects no longer show as bright squares.** 1.3.81's translator set the CoA HD model shaders' rows c224 to c246 to fixed values; c224 to c235 are the shadow matrices the client writes every frame, and texture coordinates came out constant. Only the four extra lamps (c236 to c246) stay neutral. The new translator version translates once more on every PC.

## 1.3.81

- **Azeroth Remastered on Mado's engine.** The CoA64 exe of Living Voices 0.6.7 runs on Mado's Azeroth Remastered engine (FSR 3.1 with frame generation, DLSS), with Living Azeroth, LuxVelum, Lumenveil and the CoA features ported onto it. When Visuals is 3, AFK and AFK Client download Mado's package (`ClientAzerothRemastered`, Shotboom v1.0.4: his shaders, light tables, `FSR/` and `DLSS/`; not his exe, launcher or XvidDecoder.dll) and apply its HD settings once on the first install.
- **The CoA shaders Mado's set lacks are translated into it.** `ClientShaders` now also writes `Vulkan\shaders\translated\manifest-coa.txt` beside Mado's manifest (his records win; his FSR overlays pin his own manifest), so fonts, CoA's M2 shaders and the exe's dumped HD shaders have modules. CoA's HD model shaders read four extra lamps that only LuxVelum's DirectX 9 proxy fills; under Vulkan they now read as off, which fixes models and trees turning one colour (red, blue, magenta, green, black) depending on the camera angle at night. The new translator version translates once more on every PC.

## 1.3.80

- **AFK Client translates the Vulkan shaders on the player's PC.** Up to now only AFK did that, for the owner's game folder, and the launcher shipped that folder's `VulkanShaders` as it was. A player whose archives differ (the HD pack switched on, another CoA Custom part, a newer patch) had no module for those shaders, and Azeroth Remastered tore or stretched models; copying the files by hand from Living Voices fixed it, the launcher did not. After every update check the launcher now runs the same `ClientShaders` as AFK (`src/ClientShaders.cs`, linked into the client project with the translator as resource): once, and again when the archives change. The server's `VulkanShaders/manifest.txt` is no longer compared with the local one, which grows with the translations; the launcher remembers the server's hash (`LocalState.ShaderManifest`) and translates again when a new one arrives. The owner's `.afk-translated` stamp no longer goes into the player pack. Reported on Discord.
- **Fix: a foreign shader set in the owner's game folder went unnoticed.** AFK decided whether `VulkanShaders` was still the voices release's by comparing only its own copy, `release-manifest.txt`. Whatever replaced the live set afterwards (the CoA Custom package's set copied in by an older AFK or by hand) stayed, and every player pack and launcher update shipped it: torn models on Azeroth Remastered, while the Living Voices files copied by hand worked. `SameShaders` now also checks that the live `manifest.txt` starts with the release's (the translations are appended after it) and that every module file of the release is there with its size; otherwise the release's set is installed again and the game's own shaders are translated anew. Building the player pack runs that check first, so the next pack is right.

## 1.3.79

- **AFK Client keeps a player's own files.** A settings file or DLL in the game folder itself (`dxvk.conf`, `d3d9.dll`/`dxgi.dll` of another DXVK build such as DXVK-SS, a Lumenveil ini) that differs from the server's version is no longer overwritten without asking: the launcher asks once whether to keep it. A kept file is remembered with the server's hash at that time (`LocalState.Kept`) and the question only comes back when the server ships a new version of it. Repair still puts every file back to the server's version. The game's exe and everything under Data and Interface are always the server's. Suggested on Discord.

## 1.3.78

- **CoA Custom 2.0.3.** Its new race, the Snagtooth (94, Alliance, male only), starts in Dun Morogh like the Gnome; the Sureki (86) start at the Night Elf start point instead of Northshire (`CoaBaseByRace`; a base race chosen before stays). Client-18 is installed last like every higher part, the new server DBCs (CreatureSoundData, VocalUISounds for its voice) are copied as before. Its racials come with mod-custom-races.

## 1.3.77

- **Fix: 1.3.76 did not build.** The web project lists its source files one by one, and `src/ClientShaders.cs` was missing from that list. 1.3.77 is 1.3.76 with the file in it; everything described under 1.3.76 arrives with this version.

## 1.3.76

- **Vulkan shaders are translated on the player's machine.** AFK64.exe draws on Vulkan only with a module for every shader the game loads; the voices release brings modules for a CoA Custom client, so a shader from the player's own archives had none. fueryin's Ultra-HD pack replaces 1,459 shaders, and 166 of them (all terrain permutations, the M2 and WMO vertex shaders) made the ground and buildings flicker red, green and blue or turn black. After every AFK64.exe check and HD install, `ClientShaders` translates exactly the missing ones with CoA64's translator (Python and glslang are downloaded once into LocalAppData) and adds them to `VulkanShaders`; the release's manifest is kept as `release-manifest.txt`. If that fails, the HD install leaves the pack's shaders out of `patch-ZXA.MPQ` and keeps its fonts. `docs/2026-11-21-vulkan-shaders.md`. Reported on Discord.

## 1.3.75

- **New for module client patches: `setRows` can add bits** (`"or": {field: bits}`) next to setting values. mod-classic-classes uses it for the Death Knight test: runes may be forged on low-level weapons (`SPELL_ATTR2_ALLOW_LOW_LEVEL_BUFF` on the runeforge spells) without overwriting their other attributes.

## 1.3.74

- **New: the SquidBots Manager add-on comes with every CoA server.** Zyth45's add-on for his CoA Playerbots (bot bar, alts, group quests, guild orders, artisans and the World panel with invasions, gold rushes and server firsts) belongs to `mod-playerbots`, so it shows up under Modules › Game client like DungeonClear, goes into the player ZIP / launcher pack, and is installed with the other add-ons. AFK takes the newest commit of `Zyth45/squidbots-addon` (asks GitHub at most every 3 hours, `ClientAddons.EnsureSquidBots`); a new commit makes the add-on show as changed, so the game client notice offers it. Without an answer from GitHub the copy already fetched stays. Features a realm has off show "Not on this realm" in the add-on itself.
- **Fix: mod-nemesis-system failed on CoA servers (ERROR 1146 `character_nemesis`).** Module SQL is applied by file name, and the module's base file `nemesis_system.sql` sorts after its own dated updates, which change the table it creates. AFK renamed it for EsteriaWoW servers only; the rename now runs on every server kind before the database update (`Repair-ModuleSqlOrder`). Reported on Discord.

## 1.3.73

- **Fix: Azeroth Remastered tore skinned models apart on players' clients after a new player ZIP / launcher pack.** The pack took the CoA Custom package's client part first and AFK64.exe's files after it, first entry winning, so the package's `VulkanShaders` (translated from another client) went to the players instead of AFK64's. With AFK64.exe in the owner's game folder, the package's `VulkanShaders`, `forever_data` and `*.cdbc` now stay out of the pack, and the CoA Custom setup no longer copies them over the ones AFK64.exe brought (`CoaSetup.ExeOwnedFile`).

## 1.3.72

- **Fix: after installing CoA Custom 2.0.2 the notice still said "2.0.1 installed".** 2.0.2 ships 2.0.1's Server ZIP unchanged, so the package's `manifest.json` still says 2.0.1, and that was the version AFK recorded. The setup and the update check now also read the release AFK downloaded the package from (`.afk-coa-custom-version` in the package folder or up to three folders above it, `CoaCustom.DownloadedNear`) and take the newer one.

## 1.3.71

- **Fix (Linux): CoA Custom's own copy step still stopped with "The CoA file could not be copied to …/forever_data/hd_forever_ambient.txt (Access … denied)".** 1.3.70 made read-only files writable only where AFK places module files; the CoA Custom copy (`CoaSetup.CopyFile`) now does it too, and `Os.Writable` also gives the owner write access to the file's folder, which replacing and moving a file need. A file or folder of another user (root) still cannot be changed by AFK; the message names the `sudo chown` command for it.

## 1.3.70

- **Fix (Linux): "CoA Custom setup failed: A file next to the game could not be changed (Access to the path '…/forever_data/hd_forever_ambient.txt' is denied.)".** A file in the client that came read-only could not be overwritten, moved aside or removed when AFK placed a module's or the newest exe's files next to the game. AFK now gives the owner write access to such a file first (`Os.Writable`: the read-only attribute on Windows, the owner's write bit elsewhere). When it is still refused, the file belongs to another user (often root after a `sudo`), and the message now says how to give the game folder back.

## 1.3.69

- **Fix: the database stopped while the worldserver started (Linux), "Binary logging not possible ... 'binlog_error_action' is set to 'ABORT_SERVER'".** MySQL 8 keeps a binary log by default. World Journey's item UPDATE on start is one large transaction; its binlog cache spilled into `/tmp` (`Error writing file '/tmp/MLfd=…' (errno: 122)`), which on a system with a small tmpfs `/tmp` ran full, and mysqld stopped itself, taking the worldserver with it. Nothing replicates from AFK's database, so `my.ini` now has `skip-log-bin`: written by the engine for new and rebuilt servers, and added by AFK before it starts an older server's database, which also removes the old `binlog.*` files from `DB/data`.

## 1.3.68

- **Fix (Windows): the server build stopped with `LNK1181: modules-playerbots.lib kann nicht geöffnet werden / cannot open file`.** Since 14 November the CoA Playerbots fork brings `mod-playerbots.cmake`, which moves its sources out of `modules` into a library of its own against the 4 GB librarian limit. AFK's `core-modules-split.patch` had already spread the module sources over `modules` and `modules_part1-3`, so the fork found only the few playerbots files left in `modules`, made a library that came out empty, and worldserver and dbimport could not link. The split patch now defines an empty `modules-playerbots` interface target when it splits; the fork leaves the layout alone when that target exists (as its file says). Found in a Get Help ZIP.

## 1.3.67

- **Fix: CoA Custom 2.0.2 installed older files.** The release's ZIPs override each other in order (2.0.2: Client-10 and Client-11 carry the newer `patch-ZZZZZA.MPQ` and `CoACustomRace.exe` than Client-6, Client-17 the newer `Ascension_Subclass` addon than the Server ZIP), but GitHub lists them by name, "Client-10" before "Client-2". AFK took them in that order, so the older Client-6 and Server files won. The parts are now taken Server first, then Client 1, 2, 3 ... by number (`CoaCustom.PartOrder`); the next download fetches only the files that come out different.

## 1.3.66

- **Immersion page and the CoA Playerbots fork:** saving the page now keeps one of each running: City Life on switches the fork's city stations (`AiPlayerbot.CoaLive.City.Enable`) off, Fishing Life on its idle fishing (`AiPlayerbot.CoaLive.Immersion.Enable`), PvP Life on its world PvP skirmishes and the duels in front of Orgrimmar and Stormwind (`AiPlayerbot.CoaWorld.WorldPvp.Enable`, `AiPlayerbot.CityDuels.Enable`); switched off, the fork's come back. Its invasions, gold rushes and capital raids ("[Living World]") are left alone.
- **Modules: "Reset to the GitHub version"** in an installed module's details. A module folder with local edits never takes updates (the update skips it, "contains local changes"). The button fetches, keeps the edits and added files in a git stash, and resets the folder to its tracking branch; the next build uses it. Asked for on Discord.
- **Game client download refused:** since mid-November the CoA team's launcher signs in, and its download server (`launcher-api.coa-development.org`) seems to turn other managers away. When it answers 401/403/404/410 for the client list or a file, AFK now says so and points to the official launcher (https://coa-development.org/download) instead of an unclear error; the downloaded game folder is then chosen in AFK as usual.
- **Fix: CoA Custom setup failed with "The CoA package file is incomplete after the copy: ...\\forever_data\\hd_forever_ambient.txt".** The CoA Custom package brings its own `forever_data`; right after the copy, AFK64.exe from the voices release puts its newer one in place, and the copy check then found other sizes. Like the exe's VulkanShaders, `forever_data` and `*.cdbc` belong to AFK64.exe and are no longer compared with the package (when AFK64.exe is there).

## 1.3.65

- **Notice for a new game client program:** AFK64.exe only arrived with a voices install, CoA Custom, the HD pack or the player pack, so nobody heard of a new one. The server page now asks GitHub (with the other update checks) for the newest coa-living-voices release and shows "New game client program (AFK64.exe, vX) ... click to install" when the game folder's exe comes from an older one. The click installs only the exe with its VulkanShaders, forever_data and tables (`/api/client/exe`, `ClientVoices.EnsureNewestExe`). Every install records the release in `.afk-exe-version` in the game folder; an exe without that record counts as older, so everyone gets the notice once.

## 1.3.64

- **Installation wizard: game client and modules first.** Two new pages before the summary:
  - *Your game client*: "Yes, I have it" (folder checked against the server kind right away), "No, I still need it" (CoA: AFK Realm downloads the client into a chosen folder before the build; every kind: link to the official source - CoA launcher, ChromieCraft, the EsteriaWoW project) or "Later".
  - *Modules* (CoA): CoA Custom, the modules by AFK Realm and the built-in AFK Realm preset, built in with the first compile (`-AddModules` in Install mode; `Complete-ModuleChange` after the world import). Modules they need come along; CoA Custom brings mod-custom-races and mod-subclass, and its package is downloaded before the build.
  - After the build, opening the server applies the preset's settings, installs CoA Custom into the server and the game client, and creates the map data from the chosen client (`Dependencies\afk-first-steps.txt`, used once).
- **Voices and HD pack in the wizard** (CoA): two more ticks on the Modules page, *For your game client*. After CoA Custom and the map data, the voices are installed (`/api/voices/install`) and the HD pack is unpacked and installed when its ZIP is in Downloads (`/api/hd/install`); otherwise a note says where to do it later. The HD pack's page link is shown in the wizard, so the Google Drive download can run while the server builds. Saved as `voices=`/`hd=` in `afk-first-steps.txt`, kept by "Try again".
- **A CoA server refuses a non-CoA client** for its map data (`ClientAddons.ClientMismatch`); before, only EsteriaWoW and AzerothCore servers checked the client.
- **Failed install:** "Try again" goes through the wizard once more (game client, modules, summary) for the same folder, keeps the database password the first attempt set, and continues where it stopped. A large "Get help" box explains what to send.
- **CoA Custom 2.0.1's map 907 server data.** 2.0.1 ships `files/server_data` (maps, vmaps, mmaps of Fading Island) so NPCs and players stand on the ground there; the CoA Custom install copied only DBCs and SQL. It now copies that folder into the server's data and keeps a copy in `CoA-Custom\server_data`, which *Create map data* lays over the extractor's files again (`CoaSetup.RestoreServerData`). The Hardluck NPCs (`45_fading_islands_npcs.sql`) were already applied by `CoaSql` once a 2.0.1 package is installed.
- **Graphics choice 3 is called Azeroth Remastered** (its project's own name) instead of Forever, in AFK, the AFK client and the game's dropdown (with the new AFK64.exe); `Visuals.txt` keeps the value 3.
- **AFK64.exe from coa-living-voices v0.6.1:** Azeroth Remastered's water works (every HD depth read used the engine's -1..1 projection and came out about twice too far: bottomless water, wrong fog/AO/contact shadow depth), Living Azeroth from Esteria (tree and bush wind, world wind, denser kept grass, snow cover; pages *Living Azeroth: Trees / Wind & Grass / Snow* in the video options), Lumenveil's fog and sky inputs fixed, Config.wtf no longer loses settings after a long status line. The release's `CoA64/forever_data` and `CoA64/DBFilesClient/*.cdbc` (Esteria's tables, used with Zach's permission) go into the game folder with the exe (`ClientVoices.InstallGraphicsData`; missing or different files count as an outdated exe); the player pack carries them too.
- **HD pack: AFK Realm unpacks the download itself.** The HD pack page only found an already unpacked folder, so a ZIP left in Downloads ended in "... is not in the HD pack folder". `ClientHd.FindPackZips` now finds the ZIP in Downloads (newest first, by `Data/patch-ZZD.mpq` inside; Google Drive's split `name-001.zip`, `-002.zip` ... together), and *Install / apply* unpacks it next to the ZIP first (free space checked, a second run skips finished files). 7z/RAR get a clear note to unpack them with 7-Zip.
- **Get help with a form:** three short questions (what did you do, what went wrong, anything else) go into the ZIP as `WHAT-HAPPENED.txt` and at the top of the summary, together with an automatic check (server kind, built, map data, client tables, game client fits). Every failed task offers it prominently, with the error filled in; after a failed first install the ZIP takes that server's logs.

## 1.3.63

- **CoA Custom install failed with "incomplete after the copy: ...VulkanShaders\manifest.txt":** 1.3.62 puts AFK64.exe's own VulkanShaders in place after copying the package, and the copy check afterwards compared them with the package's. The check now leaves VulkanShaders out when AFK64.exe is in the game folder, as it already did for XvidDecoder.dll.

## 1.3.62

- **AFK64.exe with Forever:** the voices release (coa-living-voices v0.6.0) ships CoA64 f8f4c77: the in-game Graphics dropdown (Video > Graphics: Standard, Lumenveil, LuxVelum, Forever) and the Vulkan fixes for the custom races (skin profile chosen for D3D9's 256 vertex constants). Forever (Azeroth Remastered) runs on Vulkan; the exe picks the device from `Visuals.txt` itself.
- **VulkanShaders:** the release carries `CoA64/VulkanShaders`, translated from a CoA Custom 2.0 client. `ClientVoices.EnsureNewestExe` installs it (manifest last) and treats a different `VulkanShaders/manifest.txt` as an outdated exe, so the CoA Custom package's own copy (from another client, models break with it) is replaced after every CoA Custom install too. The player pack and the launcher carry the owner's VulkanShaders before the package's.
- **Visuals.txt value 3:** AFK Realm (HD pack page) and AFK Client read, write and offer Forever; before, a 3 written by the game read as Lumenveil.

## 1.3.61

- **Client pack, add-on names with `!`:** the add-on regexes in `ClientAddons` only took `[\w.\-]`, so `!BugGrabber` (needed by BugSack) was neither listed under "Add-ons for your players" nor packed. `!` is allowed now.
- **Client pack, CoA Custom add-ons:** `CoaSetup.AddPackageClientToZip` packed every add-on of the package's `files/addons`, so an add-on the owner had unticked (CoA_Teleports, CoA_DevMenu ...) still reached the manifest. The dialog now marks them "CoA Custom brings it", ticked by default; unticked ones are kept in `Dependencies/withheld-addons.txt` and left out of the players' pack.
- **CoA Custom SQL:** `45_` and `46_` are content files too, kept free for the Fading Island spawns. The island's NPCs are not in the package or the CoA world data: they come from the repack's world database.

## 1.3.60

- **Ollama "Answers at once":** the slider edited `OllamaChat.MaxConcurrentQueries`, but the dispatcher's concurrency is `OllamaChat.WorkerThreads` (MaxConcurrentQueries only supplies a default when WorkerThreads is absent). The page now edits WorkerThreads, 1 to 8, so the number on the page is the number of requests that can run.

## 1.3.59

- **Module settings after a recreated config:** `Set-ModuleSettings` only wrote a module's recommendation when the module was new or the recommendation changed. A config file that `Update-ConfigFiles` had just recreated from the template kept its defaults: `MaxConcurrentQueries = 0`, `WorkerThreads = 4`, `HttpTimeoutSeconds = 120` instead of the module's 1/1/300, so several 2B requests ran at once and questions could be dropped. A fresh config now always gets the module's values, and an option that still has the template default is treated as untouched rather than as a user choice.
- **mod-ollama-chat-coa:** the reply parser now takes any action outside the quotes, including the 2B model's second-person narration (`"Hallo." You stand there...`), turns it into a third-person emote, drops speech tags such as `you say`, and turns a comma between two quoted sentences into a full stop. A direct question also displaces the oldest ambient chatter when the queue is full.

## 1.3.58

- **Ollama chat settings follow the module:** long-term memory, relationships, bonds and sentiment are no longer part of mod-ollama-chat-coa, so their switches and the whole "Thinking and remembering" card are gone. Recent conversation and the Auctions/Immersion voice sit together in a "Conversation" card. The module also sends everything a bot does as a text emote and keeps only its spoken words in the say line (update the modules).

## 1.3.57

- **Forgotten (race 32)**: CoA Custom 2.0 turned the old ThinHuman NPC row into the playable Forgotten (flags 0xC, its own model 977461), but 32 was on the hidden list. It counts as a package race when the row has exactly those flags and a 2.0 model; older packages keep it off. Bots still leave it out (`AiPlayerbot.CrashingBotRaces`).
- **Murloc Alliance (30) and an old copy section**: mod-custom-races gave race numbers in key order, so a leftover `CustomRaces.Troglodyte` (a copy from an older client, not in the list) took number 30 and the Murloc Alliance stayed off. The module now numbers the races of `CustomRaces.Races` first (needs the module update).

## 1.3.56

- **Horde Goblin (race 9)**: the CoA client offers it, but `CoaSetup` counted only races 12 to 127 as the package's, so `CustomRaces.Races` never had the Goblin and the core refused it ("invalid race/class pair (9/..)"). `IsPackageRace` now takes race 9 too; the race list is written again at the next server start, so the Goblin starts from the Orc's data.

## 1.3.55

- **CoA Custom 2.0 setup and XvidDecoder.dll**: `ClientVoices.InstallExe` overwrote the package's 11,776-byte `XvidDecoder.dll` with the 456,192-byte copy from the voices release, and `CoaSetup.VerifyTree` then failed with "The CoA package file is incomplete after the copy". An existing `XvidDecoder.dll` is kept now, and `VerifyTree` skips it when `AFK64.exe` is present. No package download is needed; update AFK Realm and run the setup again.

## 1.3.54

- **Lumenveil's keys stay on**: CoA Custom 2.0's `client_root` carries a `CoAVolFog.ini` with `Overlay=0`; `CoaSetup` copied it over the player's settings, so the settings window (Ctrl+F7) and the other Lumenveil shortcuts did nothing. The setup keeps an existing `CoAVolFog.ini`, gives a fresh folder the package file with `Overlay=1`, and repairs an older install that still has the package's own file. The AFK Client does the same after an update and when Lumenveil is chosen; player packs carry the owner's `CoAVolFog.ini` (the launcher treats it as the player's own).

## 1.3.53

- **Graphics effect choice**: AFK64.exe loads only what `Visuals.txt` names (0 none, 1 Lumenveil, 2 LuxVelum), but the LuxVelum switches on the HD page and in the AFK Client only set `LuxVelum.ini` and parked its files, so LuxVelum never loaded. Both now offer Off / Lumenveil / LuxVelum and write `Visuals.txt` (`src/ClientVisuals.cs`, `client/Visuals.cs`); the AFK Client fetches LuxVelum's files only while it is chosen. An HD install with LuxVelum switched off moves a choice of 2 back to Lumenveil.
- **Gilgoblin racials**: the client-number rule now also takes rank "Racial Passive", so race 105 gets 15001051-15001054 besides Brineborn Cascade. mod-custom-races brings `spell_gilgoblin_current_rider`, `spell_gilgoblin_brine_mending` and `spell_gilgoblin_brineborn_cascade`, and race 105 in its table.
- **Fading Island graveyard**: map 907 has no AreaTable rows, so the core skipped its graveyard and used the default one. mod-custom-races picks the nearest graveyard on the same map where zone and area are 0.
- **Content SQL journal**: `CoaSql` keeps each file's SHA-256 in `acore_world.afk_content_sql` and skips unchanged files; `24_manastorm_cache_brackets_fix.sql` is left out (a copy of the core's `zzzz_rev_20261025_100` update).
- **Racial row files in number order** (7_ before 40_), the same order as the content SQL.
- `dist/win-x64` build files are no longer tracked.

## 1.3.52

- **AFK64.exe first everywhere**: `CoaClientExe` names AFK64.exe, CoACustomRace.exe and CoA64.exe; the launcher, the game start and the client builder prefer AFK64.exe. Every install path (CoA Custom setup, HD page, Voices, client builder) calls `EnsureNewestExe` for AFK64.exe. The AFK Client and `ClientPatch` never overwrite an existing Visuals.txt or AFK64.exe.

## 1.3.51

- **Lumenveil standard**: the voices release carries AFK64.exe, Lumenveil64.dll and Visuals.txt; `ClientVoices.InstallExe` writes all three and keeps an existing Visuals.txt.
- **Linux without precompiled headers** (`-DCMAKE_DISABLE_PRECOMPILE_HEADERS=ON`), and the stale-PCH retry also updates the existing cache.

## 1.3.50

- **Windows: many modules no longer stop the build with LNK1248** ("modules.lib: image size exceeds maximum allowable size"): Visual Studio's librarian writes 4 GB at most, and the modules of a CoA server with many extra modules came past it. `engine/patches/core-modules-split.patch` spreads the module sources over `modules` and `modules_part1-3` with MSVC, as `esteria-modules-split.patch` has done for EsteriaWoW since 1.3.9. Other compilers keep one library. The next build compiles the modules once more.
- **CoA Custom downloads without a key**: ilusixn/CustomRacesCoa is public now. AFK Realm no longer asks for the CoA GitHub key and sends none (a revoked one would be refused); the parts are fetched from the release's download links, which have no API rate limit.

## 1.3.49

- **Racials of CoA Custom's newest races**: a race the racial table of mod-custom-races does not know yet gets the spells CoA Custom numbers after it (since 1.9.9: 15000000 + race * 10 + 1..9 with the rank "Racial" in the client's Spell.dbc), so a newer CoA Custom brings the racials of its new races by itself. The Fungarian Sporebloom brings its pulse row and script binding. (The table for the fourteen 1.9.9 races, their rows and the two scripts come with mod-custom-races.)

## 1.3.48

- **Voices, HD pack and CoA64.exe fetch again with an outdated GitHub token**: the release downloads sent the token of the modules page and gave up on GitHub's 401 ("The newest CoA64.exe could not be fetched (401) Unauthorized; LuxVelum waits for it"). They now ask once more without it, as the update check and the module catalog already did, and leave the token out for the rest of the session.

## 1.3.47

- **`AFK-Realm --no-window cli start` runs the command**: the command line was only recognised when `cli` came first, so window switches before it started the web server alone and ignored the command. `cli` now also follows `--no-window`/`--headless`.
- **`--start`**: AFK Realm with its web page (e.g. `--no-window --listen 0.0.0.0 --password <pw> --start`) also starts the game server, as the page's "Start server" does; the page shows the start and the loading. Missing map data or DBC tables are printed instead of asked. A server already running is left alone; a self-update restart does not start it again.

## 1.3.46

- **clang works again on Ubuntu 26.04**: Ubuntu brings a newer GCC folder without its C++ library, which clang picks, so it could not link ("-lstdc++ not found") and every build fell back to the slower g++. AFK now points clang at the newest GCC folder that has the library (`--gcc-install-dir`), so clang builds again without installing anything.

## 1.3.45

- **Linux build fast again**: 1.3.35 made the build prefer g++ over clang, which builds the core much slower; servers that built with clang were also rebuilt from scratch with g++. clang is preferred again when it can link a program; where it cannot (fresh Ubuntu without its libstdc++), g++ is used as before. A server switching back to clang builds once from scratch.

## 1.3.44

- **HD pack for the players' launcher**: the player client pack (and so the AFK Client manifest) now carries the owner's HD pack and LuxVelum. They are listed apart (`optional` in the manifest): AFK Client 1.3.44 shows two switches in its settings, "HD pack" and "LuxVelum", both off until a player turns them on, and downloads those files only then. Switching off parks the files as `.off` (no new download when switched on again). Older launchers do not know the list and never fetch the gigabytes.
- **AFK Client**: files already checked are not hashed again on every start (size and write time remembered), so the 8.8 GB of the HD pack do not slow down "Play".

## 1.3.43

- **HD pack page** (Game client > HD pack …): installs fueryin's Ultra-HD pack into a CoA Custom game under archive names that do not clash with CoA Custom (its `patch-ZZU` would replace CoA Custom's race tables), without the pack's own CoA64.exe, d3d9.dll and Config.wtf. Every part (HD world, upright orcs, shaders, effects, sounds, blood, cursor, LuxVelum, add-ons) can be switched off again. The pack's dance music add-on gets a fixed Lua: the song is chosen when dancing, CoA Custom races get their donor race's song. See docs/2026-11-12-hd-pack.md.
- **One CoA64.exe everywhere**: the Voices page, the HD pack page (with LuxVelum on) and the CoA Custom setup put the newest CoA64.exe of the voices release in place whenever the game runs another one (yours stays as `.afk-backup`). That exe carries the CoA Custom races, the plugin loader, HD on any renderer and the LuxVelum host; whatever a player does not use stays idle. Offline, the setup keeps the package's exe.

## 1.3.42

- **Voices: the CoA64.exe of voices 0.2.0 is replaced.** Built from the public 1.9.9 source, it did not know the twelve AllRaces v12 races (Sureki, Dreadlord, Titan, Wretched, Fungarian, Sporeling, Stormforged, Mo'arg, Nerubian, Lich, Mogu, Lost One), so their bodies had no textures. Voices 0.3.0 carries an exe with them; "Install" puts it in place when the game's exe cannot load plugins or lacks these races.

## 1.3.41

- **Ollama chat page**: `OllamaChat.OnlyPartyBots`, `OllamaChat.NumThreads`, `OllamaChat.RP.*` (Enable, UseSheetsInChat, Pregenerate, Language) and `OllamaChat.VoiceLabels` and `OllamaChat.MaxQueueDepth` have switches now.

## 1.3.40

- **The Voices page installs the CoA64.exe that loads plugins** when the game folder's exe cannot: the voices release (aspollon/coa-living-voices 0.2.0 and later) carries it in `CoA64\`, built for the CoA Custom version named in `COA-CUSTOM-VERSION.txt`. The old exe stays as `CoA64.exe.afk-backup`, and a note says when the build is for another CoA Custom version than the chosen package.

## 1.3.39

- **The client pack and the AFK Client manifest left out CoA Custom.** They carried the module add-ons, the AFK client patch and the realm list, but none of the CoA Custom package's client files, so a player updated by the AFK Client had the plain CoA glue: no custom races, and a Lua error in character creation ("CharCreateRaceButton12" nil). On a CoA server the pack now adds the package chosen on the CoA Custom page: its client MPQs, dinput8.dll, client_root (CoA64.exe by the install's rules), the x64 DXVK files and its add-ons. The player ZIP uses the same code.

## 1.3.38

- **Voices page** (Game client > Voices …) for a CoA64 client that loads `Plugins\*.dll`: installs `Plugins\LivingVoices64.dll` (aspollon/coa-living-voices), Crono141's Companion Voice engine and voices, and optionally the Living Voices quest voice-over (about 3.6 GB), and writes the page's settings (party, whisper, say, yell, NPC say and yell, only the bots' language-model lines, quiet in combat, volume, speed) into the add-on as `AFKDefaults.lua`.
- **The player ZIP, the client pack and the AFK Client manifest** carry the owner's CoA64.exe that loads plugins, the voice plugin and both voice add-ons. A CoA Custom install keeps that exe.
- On the server, mod-ollama-chat-coa labels the bots' language-model lines (`OllamaChat.VoiceLabels`), so only those are spoken and their status text stays quiet.

## 1.3.37

- **Linux: AFK Realm vanished into the background** when its window was closed while the registration page or remote access was on, with no tray icon to show it or end it (GNOME has none). A desktop notification now says it keeps running; the application menu entry has a "Quit" action (right-click), which runs `AFK-Realm --quit`; and a power button at the bottom left of the window ends AFK Realm on every system. The game server keeps running either way.

## 1.3.36

- **A running AFK Realm on Linux could break when a newer one replaced its copy** in the server folder ("Could not load file or assembly ..."): the copy was overwritten in place, and Linux reads a program's parts from its file while it runs. The new version is now written to a new file that is then moved over the old one.

## 1.3.35

- **Linux: g++ before clang.** On a fresh Ubuntu 26.04 clang still reached the build and stopped at "-lstdc++ not found" (it takes the newest GCC folder, which can lack its C++ library). g++ always brings the library of its own version, so it is tried first now; clang is the fallback.
- **The menu entry started an old AFK Realm** (Linux; the desktop shortcut on Windows the same way): it starts the copy in the server folder (Builder), which a newer download did not replace, so a fix in the new version never reached the server. A newer AFK Realm now puts itself there when it opens the server.

## 1.3.34

- **Linux: build stopped at "-lstdc++ not found"** (fresh Ubuntu 26.04): clang takes the newest GCC folder on the system, and there that folder can lack its C++ standard library. AFK Realm now builds a small test program with each compiler and uses the first that links (clang, else g++); when none does, it names the one `apt` command that installs the library. A build folder made with the other compiler starts afresh.
- **Racial patch fits the current CoA core again** (a new script line in CoAScriptLoader.cpp moved its context, so a fresh build could stop at the racial patch). It also brings the CoA Custom 1.9.9 Titan's Aegis of the Keepers (a shield of the caster's maximum health) and lets the 1.9.9 Qiraji use the Kyrian hover for Swarm Flight.

## 1.3.33

- **Server settings easier to read:** the dialog takes the whole window (up to 1800 px), the bar between the list and the description can be dragged (its place is kept), long values wrap inside their column (three lines at most in the list) instead of running off to the right, and long texts such as the Ollama prompts are edited in a box that wraps instead of a one-line field (Enter does not break the value into lines).

## 1.3.32

- **New files of your own in the source are kept:** saving hand changes only looked at files the repository already knew (`git add -u`), so a file the user had added to the core or to Playerbots was not saved into the hand-changes patch and was then deleted by the clean-up before the build. New files go into the patch now (`git add -A`, the core's `modules` folder left out). A state recorded by an older version is still compared the old way, so files added by patches are not mistaken for changes of the user's.
- **Update stopped at Dungeon Clear** ("... mod-dungeon-clear is at 913cf20 instead of ."): a part found up to date kept no revision, and a server whose Dungeon Clear revision had never been recorded checked it out at nothing. An up-to-date part keeps its revision now, and a missing one falls back to the folder's own.

## 1.3.31

- **Ollama chat page:** card *Thinking and remembering* (after the paper "Generative Agents"): embedding model for recalling memories by meaning (`OllamaChat.Recall.EmbedModel`), reflection, goals, thoughts per hour, rumours between bots and their chance.

## 1.3.30

- **Ollama chat page:** *Bots stay while you talk* (`OllamaChat.Conversation.HoldSeconds`): a bot in a conversation stops its errands and stays with the person until the conversation goes quiet or ends with a goodbye.

## 1.3.29

- **A module's new recommendations reach existing servers:** `Set-ModuleSettings` used to set a module's `afk-realm.json` setting once and then never look at it again, so a newer value in a module update reached only new installs. When the recommended value changes and the option still holds the value the module set before, the new one is written (a value the user chose stays). Logged and reported as a note.
- **Ollama chat page:** *Bots speak to you first* (`OllamaChat.Approach.Chance`), General and Trade channel for chatter, *Exchanges remembered* (`MaxConversationHistory`), *Bots know the world* and *Things recalled at once* (`Lore.Enable`, `Lore.MaxTopics`), *Prompt length* (`NumCtx`), *Bonds*, *Romance* and *Auctions and Immersion speak through the model* (`Bond.Enable`, `Bond.Romance`, `Voice.Enable`); *Bots that answer* is gone (a line to nobody in particular now gets one answer).

## 1.3.28

- **Setup page for Ollama chat** (mod-ollama-chat-coa, `ollamaSetup` in setups.js): connection (service, address, model, API key, thinking, answers at once) with *Check the connection* (`/api/setups/ollama/check` asks the address's host for `/api/tags` and says whether the model entered is there), talking (on their own, time between, answers among bots, conversation length, events, guild, hearing distance, bots that answer, whispers, combat, typing) and roleplay (voices, strictness, temperaments, cross-faction, emotes, memory, relationships, mood). Card under *Modules & races* when the module is installed.

## 1.3.27

- **Immersion's tables are put in by themselves:** they live in `data/sql/manual`, which the server's updater never reads, and only the button on the setup page installed them. A server where nobody pressed it had the module but no city, fishing, legendary or PvP bots (`Missing WORLD table city_life_hub`, `enable=0 database=0`). `Api.EnsureImmersionTables` runs the same SQL before the worldserver starts when `acore_world.city_life_hub` is missing.

## 1.3.26

- **mod-ollama-chat-coa** among the modules by AFK Realm (CoA servers): mod-ollama-chat by Dustin Hendrickson made to build on the CoA core with Zyth45's Playerbots; its `afk-realm.json` switches off mod-playerbots' prewritten chatter. Experimental, needs a running Ollama (or an OpenAI/Anthropic-compatible service).

## 1.3.25

- **Dubious ownership, second line of defence:** the portable MinGit AFK Realm sets up (in the server's `Dependencies\Git`) also gets `safe.directory = *` in its own system settings (`git config --system`), in case a Git does not take it from the environment (1.3.23). A Git the user installed is not changed.

## 1.3.24

- **Update texts name the server's own core:** the Updates card, its three questions, the update dialog for core and modules, the bleeding-edge warning and the update plan's checkbox said "CoA core and Playerbots" on every kind. They now say *CoA core and Playerbots*, *AzerothCore and Playerbots* or *EsteriaWoW and its game client* (`coreParts()` in manager.js). The backups list's column is "Core" outside CoA.

## 1.3.23

- **Servers on drives without owners build again:** Git (2.35.2 and newer) refuses a repository whose folder belongs to someone else - and on exFAT/FAT32 and many USB or network drives every folder looks like that ("detected dubious ownership in repository", git.exe exit code 128, right at "Downloading the server source code"). `Use-Git` trusts every folder for the engine's own git calls through `GIT_CONFIG_COUNT`/`GIT_CONFIG_KEY_n`/`GIT_CONFIG_VALUE_n` (`safe.directory=*`, command scope: neither the user's nor the repository's settings are touched; CMake inherits it); the update check of the app passes `-c safe.directory=*`.

## 1.3.22

- **EsteriaWoW from its AFKRealm branch:** `$Project.Core.Branch = 'AFKRealm'` (the state the EsteriaWoW author keeps for AFK Realm). A server built from `main` has no matching line in `revisions.txt`, so its next update moves it; the update banner asks the AFKRealm branch for EsteriaWoW lines and names the core "EsteriaWoW". A rebuild takes the revision a part's folder has when none is recorded, and the newest only for a part never downloaded.
- **EsteriaWoW game client built with the server:** wowdecomp (`AFKRealm` branch) is a part of its own (`Get-ExtraParts`, key `client`, moves with the core; Windows only) in `Dependencies\ClientSource`, cloned with `core.autocrlf=false`. `Invoke-ClientBuild` runs after a successful server build when `client-build.txt` (revision + the patch sums of `patches-wowdecomp\`) is not current: resets the tree (keeping `bin\`), applies `engine\patches-wowdecomp\*.patch` (`client-crash-fixes.patch`: the bounded M2 alias walks, the key clamp and the binary search in `CM2Model::FindKey`, the checked .anim relocation, the aura-type bound in `Unit_C`), corrects the ASECM3 input sums that only differ by line ends (`Repair-ClientGeneratedHashes`: the author computed some on CRLF, some on LF files, so no checkout passed CMake's stale checks), configures with `-DWOWDECOMP_DISABLE_SIGNATURE_CHECKS=ON -DWOWDECOMP_RETAIL_ASSETS=ON` on the server's Visual Studio instance, builds `WowClient` (RelWithDebInfo) and copies `WowClient64.exe`, `.pdb` and `XvidDecoder.dll` to `Dependencies\ClientExe`. A failure is a NOTE, never a failed update. The update counts a client that is not current as something to do. Phase "client" in the progress list.
- **Into the game and to the players:** `EsteriaServer.InstallClientExe` after an engine run and with *Install* of the Game client window (backup `WowClient64.exe.afk-backup` once; refused while the game runs); the player client pack carries `WowClient64.exe`.
- The engine's patch folders are extracted by prefix (`patches-esteria`, `patches-wowdecomp`).

## 1.3.21

- **Module list in tabs:** *Modules by AFK Realm*, *Recommended by AFK Realm* and *AzerothCore module catalog* are tabs over one list that takes the whole height; before, AFK Realm's own modules sat above the catalog in a box of up to 28 % of the window, and the catalog was left with a small strip. A search looks through all three and marks the entries that are not from the catalog. "Hide modules not changed for 2 years" applies to the catalog only.
- **Recommended modules:** `ModuleEntry.Recommended` (from `ModuleCatalog.ExtraModules`, sent as `recommended`); a recommended module is shown in its own tab and no longer in the catalog's. Dev Menu by ilusixn is the first.

## 1.3.20

- **Build again (Maintenance):** `-Mode Rebuild` keeps the revisions in `revisions.txt` instead of moving to the branch heads (`Resolve-LatestRevisions` only when a revision is missing), and builds incrementally; `-Clean` (the *Clean build* box) throws the build files away as before. The web page had no button for it.
- **Own patches:** `.patch`/`.diff` files in `Patches\core` and `Patches\mod-playerbots` of the server folder go into every build after the module patches (`Invoke-OwnPatches`: check, reverse check, three-way merge). One that does not fit stops the build with its name; the server is unchanged. They are part of the build stamp (`Get-PatchStamp`), so an update notices a new or changed one. *Open the Patches folder* makes the folders and a READ ME.
- **Hand changes are kept:** after the patches went in, the tree of the tracked files is recorded (`Dependencies\source-baseline.txt`, via a copy of the repository's index and `git add -u` / `write-tree`). Before a build resets the source (`Sync-Sources`, `Reset-PatchedSources`), whatever differs from it at the same HEAD is saved as `Patches\<target>\<date>-hand-changes.patch`. New untracked files are not caught.
- **Module folders named by their loader:** `Get-ModuleLoaderName` reads the module's `Addmod_<name>Scripts()`; when exactly one is found and it does not fit the repository name, the clone goes into `modules\<that name>` (ilusixn-dev-menu → mod-ilusixn-devmenu; before, the build failed at link time).
- **Dev Menu by ilusixn** is in the module list (`ModuleCatalog.ExtraModules`) on every server kind; its add-on `client\DevMenu` is handed out like other module add-ons.
- **Module check:** a README that says a module needs *no* core or client patch no longer gets the warning that it needs one.

## 1.3.19

- **EsteriaWoW housing tables:** `Install-EsteriaHousingSql` (after the database updates) applies mod-esteria-housing's `sql\` files, which the updater never reads, in its README's order (world: housing_world, commerce, adventure, collections, household; characters: housing_characters) to a database that lacks `housing_decor_catalog` / `housing_house`. The realm's config has housing on, and the module reads the tables at startup (ERROR 1146, worldserver aborted).

## 1.3.18

- **One game client per server kind:** the client folder AFK Realm remembers (`ClientAddons.ClientFolder`) was one for all servers, so the map data window of the EsteriaWoW server offered the CoA client, and its tables (Spell.dbc with 225,630 rows) stopped the EsteriaWoW worldserver. It is kept per kind now (`client-folder-esteria.txt`, `client-folder-azerothcore.txt`; CoA keeps `client-folder.txt`), and "Create map data" remembers the folder it used.
- **Create map data refuses the wrong client:** EsteriaWoW needs a client with EsteriaWoW archives (`*EsteriaClient*.mpq`); the other kinds refuse it; AzerothCore refuses a CoA client (CoA64.exe/Ascension.exe).

## 1.3.17

- **EsteriaWoW worldserver starts:** `EsteriaServer.ExtractClientDbc` took every table from the client's last archive, and some of them (from the CoA and other patches in that client) have layouts the EsteriaWoW core does not read: the worldserver stopped on Vehicle.dbc (assert `stringOffset < file.stringSize`). It now takes only the seven tables EsteriaWoW's docker-compose.override.yml lays over the stock set (ChrRaces, CharStartOutfit, CharSections, BarberShopStyle, CreatureDisplayInfo, CreatureModelData, Spell); the rest stays map_extractor's. The winner is looked up per table in load order (the same order as EsteriaWoW's own resolver, `tools/esteria_satchel.py`).
- "Only refresh the DBC tables" on EsteriaWoW runs `map_extractor -e 2` first, so the stock tables are put back too.

## 1.3.16

- **EsteriaWoW server starts:** `Install.HasClientDbc` asked for more than 300 tables, CoA's count; EsteriaWoW has the stock set (250, its own content inside), so "Start" refused with the CoA DBC message. For EsteriaWoW it now needs ChrRaces.dbc and 240 tables. The start refusal, the map data dialog and its "only refresh" option name EsteriaWoW / a 3.3.5a client instead of CoA.

## 1.3.15

- **CoA updates and builds work again:** `Sync-Repository` set `$sparse` with `if … else { @() }`, which gives `$null` for a repository without a sparse list (every CoA and AzerothCore repository); `$sparse.Count` then stopped the engine under strict mode ("The property 'Count' cannot be found on this object") right at "Downloading the server source code". Broken since 1.3.1.

## 1.3.14

- **EsteriaWoW character tables:** `esteria-character-look-tables.patch` adds `pending_db_characters/rev_20260901000000000_afk_retail_look_tables.sql` with `character_retail_look` (binary 132, RetailLookWire.h) and `character_body_shape` (binary 49, BodyShapeWire.h): the core prepares statements for them, but no SQL of the repository creates them ("Could not prepare statements of the Character database"). A check of all prepared statements against the repository's CREATE TABLEs found no other missing table.
- **Nemesis order by the engine:** the rename of mod-nemesis-system's base SQL moved from a patch into `Repair-EsteriaSqlOrder`. Module folders are not cleaned on a download, so the renamed copy stayed and the patch no longer applied; the engine replaces an old copy now.

## 1.3.13

- **EsteriaWoW pending SQL in the order it was written:** `Repair-EsteriaSqlOrder` (before every dbimport) renames `data/sql/updates/pending_db_*/rev_<n>*.sql` to `rev_<yyyyMMddHHmmss><ms>_<n>*`: EsteriaWoW mixes dated names (14/17 digits) with Unix times in ms (13) and ns (19), and by file name an October Unix-time update ran before the September one that creates `custom_race_start_spell` (ERROR 1146). The updater knows a renamed file by its hash.

## 1.3.12

- **Patches also without compiling:** Setup ("Repair") runs `Invoke-ModulePatches` before the database step, so a patch that fixes SQL files (EsteriaWoW's nemesis order) reaches the database even when nothing is compiled. Patched files keep their times.

## 1.3.11

- **EsteriaWoW database on a new server:** `esteria-nemesis-sql-order.patch` renames mod-nemesis-system's `base/nemesis_system.sql` to `2026_01_01_00_nemesis_system.sql`. The updater applies module SQL by file name, so its updates (2026_03_22, 2026_04_05) ran before the table existed (ERROR 1146 `character_nemesis`); an existing EsteriaWoW database had the table from before the updates were written.
- **CI:** one release job publishes all files after the builds (the two Linux jobs created the release at the same moment and removed each other's).

## 1.3.10

- **EsteriaWoW links:** `esteria-custom-script-loader.patch` adds the empty `src/server/scripts/Custom/custom_script_loader.cpp` of stock AzerothCore. EsteriaWoW's .gitignore keeps that folder out of the repository (only README.md), while the generated script loader still calls `AddCustomScripts()` (LNK2019 in ScriptLoader.obj).

## 1.3.9

- **EsteriaWoW: the modules in four static libraries.** The Visual Studio generator builds an OBJECT library as a `.lib` too, so 1.3.7/1.3.8 hit LNK1248 again. `esteria-modules-split.patch` (replacing `esteria-modules-object-library.patch`) spreads the module sources over `modules` and `modules_part1-3` with MSVC; the parts get the links of `modules` and, after the modules' own .cmake files ran, its compile definitions, options and include directories. Other compilers keep one library.

## 1.3.8

- `esteria-modules-object-library.patch` also changes `CopyModuleConfig` (ConfigInstall.cmake): an OBJECT library cannot have POST_BUILD steps, so the copy of the module configs into the build folder is left out for it; `install()` still puts them into Server\configs\modules. (CMake stopped with "Target modules is an OBJECT library that may not have ... POST_BUILD commands".)

## 1.3.7

- **EsteriaWoW: modules as an object library.** `esteria-modules-object-library.patch` makes `modules` an OBJECT library: the static `modules.lib` of all EsteriaWoW modules came to 4 GB plus 16 KB (1316 objects) and MSVC's librarian stops at 4 GB (LNK1248). The objects now go straight into the worldserver.

## 1.3.6

- **EsteriaWoW: mod-attunement-plus is not built.** Its folder is the old standalone copy of the Echoes attunement that mod-custom-server carries now ("superseded" in EsteriaWoW's module status); it calls `Player::HandleStatModifier`/`ApplyStatBuffMod`, which the core no longer has (C2039). `$Project.Core.NotBuilt` turns such folders off with `-DMODULE_<NAME>=disabled`.

## 1.3.5

- **AzerothCore with Playerbots again:** the engine builds `mod-playerbots/azerothcore-wotlk` (Playerbot) with `mod-playerbots/mod-playerbots` (master) and `Zyth45/mod-dungeon-clear` (master) as separate parts, as in 1.3.0; the catalog shows both as included again, and the DungeonClear add-on comes with the module as on CoA (`AddEmbeddedDungeonClear`).

## 1.3.4

- **EsteriaWoW builds with Visual Studio:** core patches per server kind (`engine/patches-esteria`, `Get-BuiltInPatchFolder`, embedded as `CoAInstaller.engine.patches-esteria.*` and extracted to `Builder\patches-esteria`). `esteria-windows-names.patch`: `PerkRules.h` returns `EsteriaPerkWire::Unknown` (Windows' winioctl.h has an `Unknown` too, C2872/C2440), and mod-esteria-housing calls its `near` variables `nearObject` (`near` is an empty Windows macro, C2059).

## 1.3.3

- `ClientAddons.AddFoundAddons` runs on CoA servers too (a module added by hand there); the CoA core's own module folders carry no add-on, the modules by AFK Realm name theirs in afk-realm.json as before.

## 1.3.2

- **Add-ons of catalog modules:** on AzerothCore and EsteriaWoW a module without an afk-realm.json counts every folder with a `.toc` of its own name (up to four levels down, not inside another add-on, not `Blizzard_*`) as its add-on (`ClientAddons.AddFoundAddons`); they are installed, packed and handed out like the add-ons modules name.
- **Add-ons for your players:** Game client > "Add-ons for your players …" (`/api/client/shared`, `Dependencies\shared-addons.txt`) picks add-ons of the owner's own `Interface\AddOns`; `BuildClientPack` adds them to the client pack, so the registration page and the AFK Client hand them out and keep them up to date.

## 1.3.1

- **EsteriaWoW** as a third server kind (`esteria`, group Custom). The engine clones STRHercules/EsteriaWoW (main) as a partial clone with a sparse checkout (`apps conf data/sql deps env/dist/etc modules src`, about 2.5 GB instead of 7) and the Eluna submodule; Playerbots and Dungeon Clear are part of that repository (`Get-ExtraParts` lists the separately downloaded parts: only CoA has any). `Copy-EsteriaConfigs` starts a new server from the realm's own `env/dist/etc` configs (only where the build installed a `.dist` and no `.conf` exists); `Eluna.ScriptPath` points at `mod-worgoblin-high-elf/lua_scripts`.
- **Esteria map data:** `EsteriaServer.ExtractClientDbc` writes every `DBFilesClient\*.dbc` from the archive the game reads last (map_extractor only opens the base archives and patch-2 to 5); `ApplyServerFiles` lays the source's server-only AreaTable and SkillRaceClassInfo over them and copies the mod-wxl-dbc continuations to `Data/dbc-continuations` (also after every update).
- **AzerothCore is now the plain core:** azerothcore/azerothcore-wotlk master, no Playerbots and no Dungeon Clear; the catalog does not offer either there (Playerbots needs another core).
- **Client links:** the default game-client link of the registration page and the AFK Client is ChromieCraft's 3.3.5a download for AzerothCore and none yet for EsteriaWoW; the Game client window has "Get a 3.3.5a client …" on AzerothCore. The AFK Client starts `Wow.exe` too.

## 1.3.0

- **Server kind:** a new server is either Conquest of Azeroth or stock AzerothCore, chosen on a new wizard page (`welcome.js` `kindPage`, `/api/setup/install` `kind`, `cli install --kind`). Stored in `Dependencies\server-kind.txt` (`Install.Kind`/`IsCoa`/`SetKind`); a server without the file is CoA.
- **Engine:** `$ServerKind` from that file. AzerothCore builds `mod-playerbots/azerothcore-wotlk` (branch Playerbot) with `mod-playerbots/mod-playerbots` (master) and `Zyth45/mod-dungeon-clear` (master); no built-in core patches (and none in the build stamp), no CoA world import (phase "World data check"), no CoA status-file settings in playerbots.conf.
- **Hidden on AzerothCore:** the modules by AFK Realm (`ModuleCatalog.Merge`), the CoA Custom card, the CoA client download and its banners, CoA Custom update checks, the built-in AFK Realm preset. Module manager texts and the update check name the core accordingly.
- **Play** starts `Wow.exe` when a client has neither CoA64.exe nor Ascension.exe.
- `client.js`: the two export button texts lost their "…" to a broken encoding and were not translated; fixed.

## 1.2.90

- **Memory goes back after work:** `AfkRealm.csproj` turns the server garbage collector of the web SDK off (`ServerGarbageCollection=false`, concurrent on). `app/Web/Memory.cs` runs an aggressive, LOH-compacting collection 3 s after every job, engine run and client check (`Jobs.Run`, `RunEngine` Finished, `Manager.CheckClient`), so the archives and DBC tables those read no longer stay committed.

## 1.2.89

- **Stand-in core header for mod-playerbots:** `engine/patches/afk-companion-loot-standin.patch` adds `src/server/coa/AscensionCompanionLoot.h` with `Ascension::CompanionLooting` answering no (no self-looting companion, no loot appearance, no companion looting or skinning, radius 0), so `CoaLootPetAction.cpp` compiles against the public core. `Invoke-BuiltInPatches` leaves a patch that only adds files out quietly when all of them are in the reset core already.

## 1.2.88

- **Job output keeps flowing:** `Job.Log` sends every line up to 3000 and then about three a second instead of none; `runTaskWithLog` shows the running time and a note after 30 s without output, keeps the newest 1500 lines, and loads `/api/job/log` when it opens.
- **Task windows survive a reload:** `app.js` reopens `runTaskWithLog` for a running non-engine job found by `/api/state`.

## 1.2.87

- **Update schedule:** `src/UpdatePlan.cs` (Dependencies\update-plan.txt: check interval, bar on/off, daily/weekly slot, core/modules, restore on failure, warning minutes, last slot handled) and `app/Web/AutoUpdate.cs`: periodic `CheckForUpdates`, the slot's own update check, in-game warnings, `Update` engine run with `-CoreOnly`/`-ModulesOnly`, start and watch of a server that ran before, and restore of the newest "before update" backup made during the run when the world does not come up. `/api/updateplan`; card in Maintenance. The server-update banner follows the bar setting; the AFK Realm banner does not.
- **Tray icon on Windows:** `app/Web/Tray.cs` (Shell_NotifyIcon on a hidden window, no Windows Forms). `WebHost.Watch` keeps running when the app window closes after the page was seen; "Open" starts the app window again, "Quit" ends AFK Realm. A planned update also keeps AFK Realm alive.

## 1.2.86

- **CoA Custom delta download:** `src/CoaDelta.cs` reads each release ZIP's central directory by HTTP range (ZIP64 included), compares each file with the CoA Custom folder by size and CRC32 (cached in `.afk-coa-custom-files.txt` by size and time), and fetches only differing entries by range (stored or deflate), checked by size and CRC32 before they replace the file. A ZIP with 60 % or more of its bytes or more than 300 files needed, or a server answering without 206, falls back to the whole ZIP (resume and SHA-256 as before), from which only differing files are written. Later ZIPs still win.
- **CoA Custom setup skips unchanged files without reading them:** `CopyStamps` keeps size and time of each package file and its copy in `.afk-coa-copied.txt` next to the game; a match skips the byte-by-byte comparison.

## 1.2.85

- **Qiraji skins:** CoA64.exe paints creature-model races from `Esteria<Race>.bin` (EHM1 table: sex, texture slot 11/12/13, colour, skin texture path). CoA Custom 1.9.9 ships no `EsteriaQiraji.bin`; the exe got an empty table and left the body bare. mod-custom-races 074e49f ships the table and its empty texture list; the type-1 Qiraji models of 1.2.83 are removed again.
- **Esteria skin tables made and completed:** `src/EsteriaTables.cs` reads the `Esteria<Name>.bin` names from `CoA64.exe`/`EsteriaAppearance.dll`, finds the race by name in ChrRaces, and before every use of the root files (`UseInstalledRootFiles`) builds a missing EHM1 table from the race's CharSections skin rows (texture 1 -> slot 11, texture 2 -> slot 12, slot 13 closes the sex) or adds the colours an existing table lacks before the closing row of their sex. Other formats are not touched; errors never stop the client patch.
- **Module root files:** `rootFiles` may now name a file inside the module (a relative path) and `.bin` files, and `"fallback": true` puts a file next to the game only when no chosen folder (CoA Custom's client_root) brings one of that name.
- **Map extraction starts clean in the web version:** the cleanup of 1.2.84 was only in the classic Windows build (`src/ManagerPage.cs`), which the web app does not compile. `MapData` in `app/Web/Api.Server.cs` now removes `maps`, `Cameras`, `Buildings`, `vmaps` and `mmaps` from the game folder before a full extraction.
- **Exit codes are checked:** each tool's exit code is logged; a failed or empty `vmap4_assembler` or `mmaps_generator` run stops before the data is moved, so half-made map data never replaces the server's.

## 1.2.84

- **Map extraction starts clean:** before a full extraction, the generated script now removes `maps`, `Cameras`, `Buildings`, `vmaps` and `mmaps`. A half-finished run used to leave a `Buildings` folder behind and `vmap4_extractor` then waited forever without progress. The "Only refresh the CoA DBC tables" mode is unchanged and does not touch map data.

## 1.2.83

- **Qiraji body textures:** the Qiraji player models used texture type `11` (Monster Skin) in their M2 files, so the client rendered the body without applying the `CharSections` skin. The module now ships the Qiraji M2 files with texture type `1` (player skin); the client patch applies the selected Qiraji skin, face and hair textures again.
- **Client patch file paths:** module client files may now target `Creature\` and `Character\` paths inside the generated MPQ, which the Qiraji model patch needs. Existing `Interface\` and `DBFilesClient\` files are unchanged.

## 1.2.82

- **Qiraji appearance:** the client patch now points the male and female Qiraji character displays at their own `QirajiMale`/`QirajiFemale` models instead of a Thin Human model that a later client patch had put on the male display, and marks both models as player models so their body, skin and customization render.
- **Wings of the Swarm:** the Qiraji racial file now carries the `13990151` spell row, and `mod-custom-races` casts it at login on male Qiraji. It is not learned as an extra racial button; the wings and their slow fall are always present.

## 1.2.81

- **CoASM backup import:** the account import now accepts CoASM backups as `.7z` or `.zip`. It reads `backup.json`, unpacks `auth.sql.zst` and `characters.sql.zst`, and imports the chosen account with the existing AFK transfer.
- **Choose the player account:** CoASM backups contain every account. The import lists only player accounts; RNDBOT/CoABotHost bot accounts and AHBOT/COAMANAGER system accounts are hidden.
- **Only the chosen account moves:** configs, playerbots data and the rest of the CoASM backup are ignored. Characters, items, mail and pets come along as before.

## 1.2.80

- **Launcher builder always uses the current AFK Client:** it downloads the latest `AFK-Client.exe` from the release on every build instead of reusing an old cached copy. If the download fails, the local copy is used.
- **Visible client date:** the builder shows the date of the bundled `AFK-Client.exe`, so a stale copy is obvious.

## 1.2.79

- **AFK Client icon:** the player launcher now carries the AFK Realm icon in Explorer, the taskbar and its window title bar.
- **Update check survives a broken GitHub token:** if GitHub rejects the stored token, AFK Realm retries without it. A corrupted token file is ignored instead of being sent as a token.
- **Launcher builder cleanup:** no stray "null" line under the package buttons.

## 1.2.78

- **AFK Client for Windows:** a player-side launcher with account creation/login, game-folder detection, update and repair from a per-file manifest, automatic `realmlist.wtf`/`Config.wtf`, and Play. A two-step first-start guide creates or logs in to the game account and then asks for the game folder; a profile pill keeps the account visible. It uses the AFK Realm colours and artwork and needs no server-address setup.
- **Launcher builder under Client build:** builds the player client pack from the working client, hashes every file with SHA-256, writes `launcher.json` and the public manifest, optionally downloads `AFK-Client.exe` from the release, and produces `AFK-Client.zip` for players.
- **Per-file delivery instead of one large ZIP:** the player client compares the size and SHA-256 of each file and downloads only changed add-ons, client patches, race files and root files. The full game client stays external.
- **Public page:** when a launcher package exists, players get an **AFK Client** download button; the package contains the preconfigured realm, portal and manifest addresses.
- **Release build:** the Windows build now publishes `AFK-Client.exe` next to AFK Realm and the Linux builds.
- **No 50 MiB ceiling:** the Windows build no longer has to stay below the old WinForms updater's limit; the current updater accepts releases up to 400 MiB.
- **Translations:** all new launcher and client-builder texts are in German, Spanish, French, Portuguese (Brazil), Russian, Simplified Chinese and the template.

## 1.2.77

- **Clearer navigation:** **Server**, **Players**, **Client build**, **Modules & races**, **Bots**, **Game master**, **Database**, **Access** and **Maintenance**. The separate Overview page was removed; the server pills and Start/Stop/Restart/Consoles stay in the top bar on every page.
- **Server** now contains server settings, server name, presets, scheduled restart and map data. **Players** contains account creation and player accounts. **Client build** contains the server's working client, the client-patch build and an admin-only **Test client** action; the global Play button is gone.
- **Access** groups **Player access** (public registration), **Server network** (realm address) and **Admin access** (remote login). Backups moved to **Maintenance**; the **Database** page now only contains the editor.
- **LAN-ready defaults:** on the first open without a registration config, AFK Realm creates a public registration config on port `47820` with the detected LAN IPv4 address and starts it. The Windows Firewall rule is limited to the local subnet; internet access is an explicit **Allow internet access** toggle.
- **The realm address is set automatically before the authserver starts** when it still points to `127.0.0.1`: the detected LAN IPv4 is written to the realm list, bind addresses and the CoA remote-client setting. Existing custom addresses are kept. Account registration starts the database if needed.
- **Translations:** all new and changed texts are present in German, Spanish, French, Portuguese (Brazil), Russian, Simplified Chinese and the template.

## 1.2.76

- **The embedded DungeonClear add-on no longer looks outdated after every AFK Realm update.** Its installer version marker (`.afk-version`) is no longer part of the content fingerprint; only the add-on files themselves decide whether an update is needed. A changed AFK version alone no longer produces the warning.
- **A stale `patch-ZZZZZZZZ.MPQ` after race settings were normalized is rebuilt once and then stays current.** The client patch still has to be installed once after a real race/config change; the warning no longer returns without a real input change.

## 1.2.75

- **Returning players can log in on the public page** with their account name and password and show the downloads again, without creating a second account. The check uses the existing SRP6 salt and verifier read-only; failed attempts are limited per address.
- **The public page now tells players when a new AFK client patch or player client pack is available.** It remembers the last client-file date the player downloaded in the browser and shows a notice after login and on the next visit when the server owner has rebuilt the patch or the pack.
- **No email or push notifications:** the notice is inside the portal and appears the next time the player opens it. The direct download links continue to work as before.

## 1.2.74

- **The public registration page and the remote admin login now use the AFK Realm artwork as a full background, with centered form text.** The form card is placed below the logo, so the AFK Realm lettering stays visible on desktop and mobile.
- **The public page always offers a game-client path:** the official CoA launcher page by default, or a custom download URL set by the owner.
- **The public page can build a complete player client pack** from the server owner's own client: module add-ons (including custom-race and DungeonClear files), the generated AFK client patch and the current subclass patches, plus a realmlist. The pack is cached and can be rebuilt from the Server page after module, race or client changes.
- **Full client files stay outside the AFK server.** A 43 GB client is not pushed through the registration listener; use the official launcher or your own download host. The much smaller AFK client pack patches an existing CoA client and provides the custom-race content.
- **The pack builder reports progress and keeps the previous pack until a new build succeeds.** No admin API or server port is exposed.

## 1.2.73

- **Public registration without AFK Realm:** the Server page has a new **Public registration** card. It starts a second, small web server with only the player page, open account creation, realm-file downloads and the client patch; the admin page and its API stay private.
- **Works over LAN and the internet:** it listens on all network interfaces on a port of its own (default `47820`), adds a Windows Firewall rule, and shows the direct addresses. Use the router's port forward (or a VPN/tunnel) for players outside your network.
- **After registration, players get `realmlist.wtf`, a `Config.wtf` realmList line and the current AFK client patch as a ZIP.** An optional game-client download link can be shown too.
- **Open, but not endlessly:** no email, no invite code; a configurable per-address limit (default 10 per hour) and a 64 KB request limit keep casual abuse away.
- **No race, module or server behaviour changed.** Existing accounts, modules, races, Dungeon Clear and AFK-owned Git modules are untouched.

## 1.2.72

- **AFK-owned modules with a Git checkout are shown as installed**, even when an old installation or a copied folder left them out of `Dependencies\modules.txt` (for example Junk to Gold). They no longer show as "added by hand" when AFK can update them.
- A module without a Git checkout is still marked as added by hand, because AFK cannot update that copy reliably.

## 1.2.71

- **Help ZIPs download like client files:** the support bundle links no longer contain a duplicated `/api/files/download` prefix. The "Get help" dialog always offers a Download button, also when AFK Realm is used through remote access or a remote desktop.
- **Crash-dump ZIP** uses the same corrected download path.

## 1.2.70

- **CoA Custom 1.9.9 subclass compatibility:** `mod-subclass` was brought to Stefan's latest subclass merge (server code, twin features SQL, updated `Ascension_Subclass` addon and the mirrored Thin Twins model). The server core patch now also carries the required `AscensionClassServiceBridge.h`.
- **World Journey on the new Playerbots:** the journey patch is adapted to the new `mod-playerbots` includes and applies again.

## 1.2.69

- **Resource compiler command line fixed:** the Visual Studio projects pass every C++ include folder of CoA, Playerbots and the modules to `rc.exe`. With many modules this exceeded Windows' 32,000-character limit and the build stopped with `MSB6003 ... filename or extension too long`. The engine now shortens that list to the folders the `.rc` file needs.
- **mod-subclass fits the current CoA core again:** the core patch is adapted to the new player hooks and appearance flow, so the module is built instead of being left out.

## 1.2.68

- **Fix "Moved" property error** in the engine: the built-in Playerbots and Dungeon Clear revision entries now always have the optional `Moved` list, so CoA Custom installation and updates work again.

## 1.2.67

- **mod-dungeon-clear is built in:** always cloned from Zyth45's `coa` branch, included in the build stamp and updates, and not removable in the module catalog.
- **DungeonClear add-on:** installed in exactly `Interface\AddOns\DungeonClear`, wrong download folder names are removed, and player ZIPs use the exact path.
- **AFK Realm preset** no longer lists Dungeon Clear separately.

## 1.2.66

- **Live bot snapshot enabled by default:** engine setup writes `AiPlayerbot.CoaStatusFile` and the 5-second interval; existing installs get it filled automatically when the bot roster is opened.
- **One restart/reload** is still needed for the worldserver to start writing the file.
- **Custom paths are preserved.**

## 1.2.65

- **Server presets moved** from the Modules page to the Server page.
- **Map rendering no longer depends on a running database:** art and zones show immediately; missing bot data gets a clear message.
- **Zone map images fixed** (`.png` route) and map status wording clarified.
- **Northrend and real client map extraction** remain from 1.2.64.

## 1.2.64

- **Real map art from the game client** for Eastern Kingdoms, Kalimdor, Outland and Northrend, with zone maps.
- **Automatic per-installation extraction:** bundled map tools, progress/status and a button when images are missing; no client art is committed or shipped.
- **Removed overlapping map hit boxes:** zones are chosen from the list, the map zooms to the zone, bot dots remain clickable, and a back button returns to the continent.

## 1.2.63

- **Bot world map:** Eastern Kingdoms, Kalimdor, Outland and Northrend, with zone counts, live/last-save dots and bot cards.
- **Chat & Loot:** native journal readers with filters and a safe `worldserver.conf` journal setup (backup first, optional player chat).
- **Live overview:** activity, combat/dead/group figures, task distribution and top bots by kills.
- **PvP:** battlegrounds, arenas and arena teams for the last 24 hours.
- **Auction house:** read-only offers, houses, sellers and most expensive auctions.
- **Armory:** character search, equipped gear, item level and stats.
- **Bot personalities:** chat persona from `mod_playerbots_auctions_personas` and trading/crafting traits derived from the auction module's stable bot hash.

## 1.2.62

- **Native Bots dashboard:** AFK-styled overview plus searchable bot roster and detail cards for class, race, level, zone, health, group, kills, position, quests and activity.
- **Live Playerbots activity:** reads `AiPlayerbot.CoaStatusFile` / `bot-status.json`; a button in the dashboard enables the setting in `modules/playerbots.conf`.
- **No Python sidecar:** no SquidBots installation or separate dashboard process; database-only mode works without live status.
- **First native version:** chat, loot and map views remain follow-up work.

## 1.2.61

- **mod-dungeon-clear integrated:** Zyth45's CoA/SquidBots module is now an AFK-listed module and part of the built-in AFK Realm preset.
- **DungeonClear addon:** embedded in AFK Realm and installed automatically by Game client > Install while the module is installed; included in player ZIPs and removed with the module.
- **No manual addon download** and no additional client patch required.

## 1.2.60

- **New own module:** `mod-afk-junk-to-gold`, listed under Modules by AFK Realm, with a setup page for players/bots, sale chat, upgrade and quest-item protection, and a minimum vendor price.
- **Crash-safe:** sells on the next player update instead of destroying an item inside `OnPlayerLootItem`; compatible with Playerbots, custom races, CoA Challenges and Worldforged hooks.
- **Defaults:** players on, bots off; bot junk stays with `mod-playerbots-auctions`.
- **AFK Realm preset:** the built-in preset now includes the new module automatically.
- **Module repository:** https://github.com/aspollon/mod-afk-junk-to-gold

## 1.2.59

- **Server presets:** new page under Modules with a built-in "AFK Realm" preset (auction bots, Immersion Life, World Journey, Classic Classes, Custom Races, subclass support) and the CoA/WCR baseline settings.
- **Save current server as preset:** captures installed modules and settings that differ from their `.conf.dist` defaults; excludes database logins, passwords, local paths and ports.
- **Guided creation:** name/description, module selection and changed-setting selection, then save. Presets can be renamed and deleted.
- **Apply:** installs missing modules through the existing module engine, rebuilds, then writes the preset settings; shows warnings for missing config entries.
- **Share:** export/import `.afk-preset.json` files, including presets created on another server.

## 1.2.58

- **Client patch name:** CoA Custom 1.9.9 now ships `Data\patch-ZZZZZ.MPQ`, so AFK's generated patch moved to `Data\patch-ZZZZZZZZ.MPQ` (sorted after CoA's archive).
- **Migration:** the old AFK `patch-ZZZZZ.MPQ` is removed only when it carries the AFK stamp; CoA's own patch with that name is never deleted. The old `patch-Y.MPQ` cleanup remains.
- **ZIP/export:** player ZIPs and CoA exports contain the new archive name.
- **Fix:** CoA Custom 1.9.9 install no longer fails with "Data\patch-ZZZZZ.MPQ ... was not made by AFK Realm".

## 1.2.57

- **Required racial patch:** `afk-1.9.8-racials.patch` is checked and applied on every build; if it is missing or no longer fits, the build stops instead of silently omitting the Kyrian/Venthyr scripts.
- **Patch-aware build stamp:** `Get-BuildStamp` includes the SHA-256 of all built-in patches. A changed racial patch triggers a server rebuild even when CoA/Playerbots revisions are unchanged, and the update reports that the AFK core patches changed.
- **CoA Custom install:** the web flow now runs `Server > Update` automatically after a successful CoA Custom install and starts the server again. Existing servers therefore receive their one-time rebuild without a separate manual step.

## 1.2.56

- **Gallop client crash fixed:** `ServerRacials` forces `SpellVisualID_1 = 0` for `14001006` in the generated race SQL and in the merged server/client `Spell.dbc`. The speed aura (31/226) is unchanged. In-game verified.
- **Grummle Trail Snack:** `14001032` is bound to `spell_gen_cannibalize`.
- **Audit:** 63 active races / 262 configured racial IDs checked; all IDs present in server and client, all DB overrides present. Remaining dummy rows are covered by `race_racials` code/data or belong to `mod-subclass` (races 85/96). Arakkoa is data-only.

## 1.2.55

- **Kyrian/Venthyr server implementation:** the engine's built-in core patch adds `kyrian_hover.cpp`, `kyrian_racials.cpp` and `venthyr_racials.cpp` plus the shared headers and loader registrations. The compiled worldserver gets the same 1.9.8 scripts the CoA client data expects.
- **Helpers and bindings:** `ServerRacials.ScriptHelpers` adds 111101/111103/111109/111111/111112/111113 and 111205/111207/111210/111211/111212 to the race SQL; `ScriptBindings` writes `spell_kyrian_hover`, `spell_kyrian_hover_wings`, `spell_kyrian_ascendant_charge`, `spell_venthyr_crimson_feast`, `spell_venthyr_anima_hunger`, `spell_venthyr_racial`, `spell_venthyr_hover_height` and `spell_venthyr_bat_form`.
- **111104 Ascended Wings:** the client dummy row is corrected to `SPELL_AURA_SAFE_FALL` on the server.
- **Client patch:** rebuilt from the updated merged server `Spell.dbc`; `ClientAddons.Pending` is empty and the client patch reports Current after the rebuild.

## 1.2.54

- **All-race racial audit:** `ServerRacials.ClientRankGroups` reads every client `Spell.dbc` rank ending in `Racial`; `RacesModel.AutoDetectClientRacials` applies each group to the race whose name/key/file matches. This replaces the stale 1.9.2 Kyrian/Venthyr entries and follows future `<Race> Racial` additions.
- **Kyrian:** `111100 111102 111104 111105 111106 111107 111108 111110` (Ascended Hover, Ascended Resolve, Ascended Wings, Purity of Bastion, Virtue of Courage, Soul Guide, Steward's Craft, Ascendant Charge). Helper rows such as Ascended Descent are skipped.
- **Venthyr:** `111200 111201 111202 111203 111204 111206 111208 111209` (Crimson Feast, Blood Scent, Children of Revendreth, Anima Hunger, Courtly Artifice, Sanguine Hover, Sanguine Resolve, Vampire Bat Form).
- **Void Elf:** `Voidelf`/`VoidElf` alias repaired; active race list uses `VoidElf` with `110520 110522 110523 110524 110525`.
- **Verification:** every configured racial ID is present in the merged server `Spell.dbc` and the AFK client patch; only the inactive old `Voidelf` section remains empty and is no longer in `CustomRaces.Races`.

## 1.2.53

- **Game client player ZIP on CoA:** `client.js` no longer hides the export button when `look.coa`; it labels it "Create player ZIP" and calls `/api/coa/export`. The CoA player ZIP includes CoA files, module add-ons and the AFK patch (merged Spell.dbc).
- **Automatic player ZIP after CoA install:** `coa.js` has a `playerZip` switch (default on); `/api/coa/install` calls `CoaSetup.ExportClientZip` after a successful setup and returns the ZIP as `job.Payload` for download. Export errors are reported without failing the install.

## 1.2.52

- **Client Spell.dbc in the AFK patch:** `ClientPatch.Collect` adds the server's merged `Spell.dbc` (`DBFilesClient\Spell.dbc`) when custom races are configured. Client base 225,534 rows plus package racial SQL -> server 225,579 rows, including 14001005/14001006/14001075; every player now gets the racial spells.
- **No more bundled server Spell as the only base:** `ServerSpellDbc.Install` prefers the game client's current `Spell.dbc`, so CoA updates with new spells are followed; the bundled ZIP remains a fallback.
- **Race -> racial mapping:** `ServerRacials.UseCoreHeader` reads `src/server/shared/CoaCustomRacials.h` when present; the module table remains the fallback.
- **Centaur Gallop:** `ServerRacials.Sync` adds the `spell_centaur_gallop` binding next to CoA's `spell_centaur_gallop_aura`.

## 1.2.51

- **Version string fixed:** `Product.Version` in `src/Core.cs` was still `1.2.49` in 1.2.50, so the app displayed and compared 1.2.49 after updating. Both `Product.Version` and the assembly version are now 1.2.51.

## 1.2.50

- **Startup crash `Table 'acore_world.custom_race_display' doesn't exist` fixed:** `CoaSetup.EnsureRaceDisplayTable` runs CoA Custom's `race_looks.sql` during the CoA install and `ServerControl.StartWorld` repairs the table before every start. No server build needed.
- **No race on/off switches:** `RacesModel` and `CoaSetup` keep every CoA Custom race on, plus `CustomRaces.Enable`, `CoACustomRaces.Enable`, `MoreRaces` and `HighRaces`; the base-race page only selects the base race.
- **Only CoA Custom + stock races:** `HiddenCoaRaces` now also contains 32 (Forgotten) and 40 (Forest Troll Alliance); `WriteRaceRows` writes the package list, keeps imported race-folder races, and uses `Earthen68`/`ThinHuman96` keys so the NPC rows cannot overwrite a package race. `RacesModel` protects package keys from the old duplicate/idle/foreign cleanup and includes them in the base-race view.

## 1.2.41

- **CoA Custom install: copies of client races are no longer carried over** (`CoaSetup.ResetRaceConfig`): only races imported from a race folder are. A carried copy took the section of the package's own race (`RaceKey` by Source: Haranir Horde 70 kept as the copy 76, `Appearance` 0) or came back beside it (the copy of ThinHuman 33 beside Forgotten 32, the copy of Troglodyte 46, the Murlocs' body).
- **`WriteRaceRows`: a section that is a copy of a package row becomes that row** (Id, Copy 0, File, Prefix, displays, Appearance of the Esteria races).

## 1.2.40

- **Update core only** (engine `-CoreOnly`, `/api/engine` `coreOnly`): the core and Playerbots move to their branch heads, the module folders are not fast-forwarded.
- **Update notice:** `UpdateCheck.Result.BaseNew` / `ModulesNew` say whether the core/Playerbots or modules have news; the server banner updates only the modules when nothing else is new, and asks "Update everything" or "Only the modules" when both are.
- **Update modules only** (engine `-Mode Update -ModulesOnly`, `/api/engine` `modulesOnly`): the module folders are fast-forwarded as in a normal update, the core and Playerbots stay at the revisions in `revisions.txt` (or their current checkout), and the server is rebuilt with the module patches applied again. Nothing new in a module: "up to date", nothing built.

## 1.2.38

- **mod-subclass is a hidden part** (`ModuleEntry.Hidden`): not listed in the module manager; the CoA Custom setup installs it when the package needs it, and it is taken out together with mod-custom-races.
- **The CoA Custom install installs the modules its package needs first** (`/api/coa/state` missingModules from `CoaSetup.ModulesForPackage`): one question, the module build with progress, then the CoA Custom install.
- **Required patches** (`"required": true` in a module's `afk-realm.json`): when such a patch does not fit the current target, the module is left out of that build (`-DMODULE_<NAME>=disabled`) instead of failing the whole server build, with a notice; it is built in again as soon as the patch fits. mod-subclass marks its core patch so.

## 1.2.37

- **mod-subclass in the module list** (aspollon/mod-subclass): Stefan's mod-subclass from the CoA Custom 2.0 handover, with its core hooks as `patches/core-subclass.patch` against the current CoA core; it requires mod-custom-races.
- **The modules a CoA Custom package needs** (`CoaSetup.ModulesForPackage`): mod-custom-races always, mod-subclass when the package brings subclassing (a `subclass` folder or `Apply-Subclass.bat`, CoA Custom 1.9.8 and newer). The missing-module notice and the CoA Custom setup offer them.

## 1.2.36

- **A console that is gone no longer fails a task.** On Linux, AFK Realm started from a desktop icon or restarted by its update (it keeps the old terminal) gets EIO on every console write; the CoA Custom install prints each step, so it ended with "Input/output error" (and its own error report failed the same way). `SafeConsole` wraps Console.Out and Console.Error from the start and drops writes once they fail.
- **logs/coa-install.log:** the CoA Custom install tees what it prints, with each step and its time (closing the game, stopping and starting the server, the result), into a log the help ZIP takes along.

## 1.2.35

- **Game detection counted the server as the game.** `ClientRunning` took every program below the game folder; with the server installed inside it (`G:\Games\AscensionWoW\Server\...`) the worldserver, authserver and mysqld made "Play" answer "The game is already running", made the CoA Custom install refuse while the server ran, and 1.2.34's "close the game" would have ended the server. Only programs started from the game folder itself count now (`GameProcesses`, shared by `ClientRunning` and `CloseClient`).
- **The CoA Custom card is always on the Modules page.** It was only shown with mod-custom-races installed, so new users never found the CoA Custom install. Without the module the card explains it and its button installs mod-custom-races (which brings mod-classic-classes).

## 1.2.34

- **The race page undid the CoA Custom install.** The races of the game client are keyed by their name (High Elf -> `HighElf`), the CoA Custom install keys its sections by the row's file name (`BloodElf`, `Troglodyte30`, `SethrakAlliance`). Every refresh of the race settings (right after the install, before each client patch, on the races page) took the install's sections for leftovers: `ClearOrphanNumbers` removed their `Id`, `PruneChosen` took them out of `CustomRaces.Races` - about 30 races of CoA Custom were off on every setup without a race folder, and the server refused them ("invalid race/class pair"). A client race now takes the key of the section that names its row (Source, not a copy); its own section, also one with `Copy = 1`, stays its own. The install checks at its end that every playable race of the package is on and switches missing ones on again (logged).
- **The CoA Custom install prepares everything itself.** A running game is closed after one question; the worldserver and authserver are stopped; the database is started (the race settings ask it which race numbers have characters - without it they could not heal the numbers, which is why the install "only worked with the server on"); after the install the server is started (again) with the new races, when map data and DBCs are there.
- `MissingServerRaces` reads the numbers as mod-custom-races does (the `Id`, else the `Source` below 32) and counts a race put at another number (`Copy = 1`) as on.

## 1.2.33

- **Races the game client offers but the server cannot create.** The races of CoA Custom (by the server's ChrRaces.dbc, as the CoA Custom install reads them) that `CustomRaces.Races` leaves off are named in a notice in the top bar: the character creation offers them, the server refused them with "invalid race/class pair" and the player saw "Error creating character" (seen with race settings written by hand, sent along by another player or made before 1.2.30). A click switches them on: each gets its section as the install writes it if it has none, and joins the list; the races already on and their settings stay. "Keep them off" hides the notice for these races until the next CoA Custom install. logs\race-check.txt names them as well.

## 1.2.32

- **Modules can require other modules** (`"requires": ["mod-classic-classes"]` in `afk-realm.json`). Installing such a module installs the ones it needs together with it (shown under "NEEDED AS WELL" before applying); removing a module another installed one needs warns about it. mod-custom-races requires mod-classic-classes: without it the human-based races (Jinyu, High elves, ...) could not be druids, though the CoA creator offers it, and the server only answered "Error creating character".
- **Notice for missing modules.** Installed modules whose required modules are missing, and a CoA Custom installation without mod-custom-races, show a notice in the top bar; a click installs what is missing (same summary as the module manager). The CoA Custom setup says it too, with a button.
- **mod-custom-races is described as what it is for CoA Custom** in the module list ("Required for CoA Custom: makes its races playable on your server …").

## 1.2.31

- **No more CharSections textures copied from other folders (High elf faces).** 1.2.26 filled missing CharSections textures with the same file from a folder of the same race with a male/female folder in between (`Character\BloodElf\Female\...`, Tauren, Worgen, ThinHuman). Those are the HD textures of the HD models; on the old models they gave the High elves (and others) wrong faces in the creator and in the game. Only the texture lists of EsteriaAppearance.dll are still filled (the Sethrak armor colors). Run **Client > Install** once to build the client patch without them.
- **Module patches can say when they are not needed any more** (`"notNeededWhen": "path/in/target|text"` in `afk-realm.json`): once the target contains the text, the patch is left out quietly instead of the notice that it could not be applied. mod-classic-classes uses it for its class script lookups, which the CoA core now does itself (Reborn spells run their stock scripts as the Reborn spells).
- **The new race settings of 1.2.30 keep the user's own copies of client races.** Only races imported from a race folder were carried over; a copy of a client race under a number of its own (the High elf of older setups: a copy of the Blood elf as race 15, `Copy = 1`) was dropped, and the race could not be created any more after a CoA Custom install. Copies are carried over now (switched on if they were); one whose number a race of the package has now is left out, so that it cannot switch the package's race off.
- **Linux: builds where the system's MySQL client library is MariaDB's.** Arch (`mariadb-libs`, which AFK Realm's own install hint named), Debian (`default-libmysqlclient-dev`) and openSUSE install MariaDB's library under MySQL's name, and the core does not compile with it (`use of undeclared identifier 'mysql_ssl_mode'`, `mysql_stmt_bind_named_param`). The build now links the client library of the portable MySQL AFK Realm downloads for the database when the system's is not MySQL's (with an rpath to it); where that package has no headers, it stops before compiling and names MySQL's library for each distribution. The Arch hint no longer installs mariadb-libs and points to the AUR's libmysqlclient.
- **"Show the logs" and the server consoles open once.** Clicking the button again while the window was open stacked one more window each time.

## 1.2.30

- **CoA Custom > Install / update makes the race settings anew.** `mod_custom_races.conf` was only added to: old numbers, entries and the paths of another computer stayed (a file copied from someone else kept that computer's `CustomRaces.RacialsFolder` and client paths), and the racials of a fresh file were only written the next time something saved the races. The setup now keeps the old file as `mod_custom_races.conf.before-coa-<time>`, starts again from the module's `.dist`, writes the races of the package, and carries over only what is the user's own: races imported from a race folder (and kept in `CustomRaces.Races`), the base race chosen for each race, the race folder and `CoACustomRaces.BotsEnable`. Right after, before the client patch is built, the races page writes the racials, their rows and this computer's paths into it.
- **"Bots use custom races" is no longer switched off by every CoA install** (`CoACustomRaces.BotsEnable` is set to 0 on a first install only).
- **Notice for empty race settings.** With CoA Custom installed and `mod_custom_races.conf` naming no race (deleted, or made again from its `.dist`), the top bar says so; a click opens the CoA Custom setup. (mod-custom-races 0299192 also no longer turns the characters of the custom races into their base race when that happens.)

## 1.2.29

- **The CoA Custom update notice knows what is installed.** It compared the newest release only with the version AFK Realm had downloaded into the race folder (`.afk-coa-custom-version`), so a package downloaded by hand, into another folder, or a race folder that changed kept the notice up after the new version was installed ("1.9.6-x64 available (installed 1.9.2)"). **CoA Custom > Install / update** now records the version it installed (`Dependencies\coa-custom-installed.txt`); the notice takes the newest of that, the downloaded version and the package chosen on the setup page, and compares versions by their numbers ("1.9.6-x64" is the same as "1.9.6").

## 1.2.28

- **Play button in the top bar.** It sets the game client's realm list to this PC and starts the 64-bit `CoA64.exe` from the game folder (`Ascension.exe` only when the client has no CoA64.exe). The address is written in both places the client reads it: every `Data\<locale>\realmlist.wtf` (other lines such as a patchlist are kept) and the `SET realmList` line of `WTF\Config.wtf`, which wins over realmlist.wtf when it is there - changing only realmlist.wtf often did nothing. The address is always 127.0.0.1: this PC plays through it even with "Play with others" set. Without a known game folder the button asks for it; a game already running from the folder is reported; when the game world is not running it asks first. Hidden on Linux and when managing a remote server.
- **Player ZIPs carry the realm address.** With an address set in "Play with others", the CoA player ZIP and the module ZIP contain `Data\enUS\realmlist.wtf` with it, and their READ ME says to change a `SET realmList` line in `WTF\Config.wtf` as well.

## 1.2.27

- **Two Forms after customize, race change and faction change.** The native CoA64 client now prepares and sends both Dracthyr/Worgen looks after these three replies, not only after character creation. Without it a changed character kept the server's default second form. New `CoA64.zip`; users update and run **CoA Custom > Install / update** once.

## 1.2.26

- **Textures the races ask for under a path no archive has are copied from the same race's other folder.** CoA Custom's `EsteriaSethrak.bin` wants armor colors 2-4 under `custom\sethrak\animated\textures\creature\sethrak_melee\`, the files lie in `Creature\sethrak_melee\`: the game drew color 1 for all four (green). CharSections rows of the Worgen beards, the ThinHuman male faces and the female Blood elf scalps 13-26 point one folder above their files the same way. A copy is made only with the same file name, a folder named after the same race in both paths, and for a CharSections row a male/female folder that matches the row; a race that reuses another race's paths (the blank Darkfallen scalps) and look-alike names of other things are left alone. Every copy and every gap is listed in `logs\client-texture-fill.log`.
- **The male Sethrak head follows the skin color.** The head comes from `custom\sethrak\equipment\skin-male-0..4.blp`, one per skin color, but the package ships the five as the same grey picture while the body layers in `EsteriaSethrakTextures.bin` are grey, tan, pink, green and beige. While the five files are identical, the client patch carries four new ones: `skin-male-0` recolored with a gradient map of the matching body layer (LZNT1 layers read, DXT5 written like the original); the cyan marks and the eyes keep their colors. A package with its own head colors is left alone.

## 1.2.25

- **Guard invalid `InventoryType` values in the native CoA64 build.** Negative/out-of-range item inventory types no longer index `s_inventoryTypeSlots` or `s_inventoryTypeTokens`; they are treated as unknown. This fixes the in-game access violation where `0xFFFFFFFF` indexed the 29-entry slot table. New `CoA64.zip`; users update to 1.2.25 and run **CoA Custom > Install / update** once.
- The 1.2.24 client-patch protection (never overwrite the native CoA64 exe) remains.

## 1.2.24

- **The client patch no longer overwrites the native CoA64 1.9.6 build.** `ClientPatch` now skips `CoA64.exe` from the CoA `client_root` and drops an old root-file record for it. 1.2.23 could replace the native exe with the official 127-handle build during **Client > Install**, which made the game crash again. Existing users update to 1.2.24 and run **CoA Custom > Install / update** once.

## 1.2.23

- **CoA64 1.9.6 native HD build with 512 archive handles.** The official 127-handle limit overflowed during startup when the HD archives and `patch-ZZZZS/T/W` were active, causing `0xC0000374` heap corruption. The new native 1.9.6 build removes that limit, uses native Direct3D9 HD (DXVK optional with `-dxvk`), and keeps the full `patch-Z/4/5` and `patch-ZZZZS/T/W` set enabled.
- **Previously quarantined HD archives are restored** by CoA Custom > Install / update for the native 1.9.6 build. Packages without the native build keep the old quarantine.
- The client ZIP README and setup check now describe the full HD archive set instead of recommending disabled archives.

## 1.2.22

- **Create map data writes its whole run to `logs\map-data.log`** (part of the Get help ZIP), and a failed CoA DBC extraction names its last error line in the message instead of only "see the messages above". The help ZIP of a player whose extraction failed had no trace of the run.

## 1.2.21

- **HD for every CoA64.exe, not only CoA Custom 1.9.5.** The official CoA64 opens its HD archives (patch-4, 5, X, U, Z, Q, R, V) and sets up the HD characters only after `x64\d3d9.dll` (DXVK) loaded: one flag, set next to "DXVK loaded:", is checked in the archive filter and in the HD character setup. Where DXVK did not load, the client fell back to system D3D9 without a word and the races were back on the old models. For a package the native HD build was not made for, AFK Realm now changes the package's own CoA64.exe instead of keeping it as it is: both checks are found by their code (both must name the same flag), the filter's `jne` becomes a `jmp` and the setup's `je` is removed - the same thing the native build does in its source. The unchanged exe is kept as `.coa-patcher-backup`; a build without these checks is left alone and reported. The client ZIP carries the changed exe as well.
- **The x64 DXVK files are installed again** (and put into the client ZIP). 1.2.15 stopped installing them together with the native build, so a package that kept its official CoA64.exe had neither the native build nor DXVK: no HD at all. The native build ignores the x64 folder unless started with `-dxvk`.

## 1.2.20

- **`patch-4.MPQ` and `patch-5.MPQ` are now disabled with `patch-Z.MPQ`.** The CoA setup moves all three to `.coa-patcher-backup`; the uninstaller restores them. This removes the placeholder HD archives from the CoA64 archive chain.
- The native-client ZIP README names all three archives.
- 1.2.19's CoA 1.9.5 manifest detection and native download/copy fixes remain.

## 1.2.19

- **Accept every CoA Custom 1.9.5 package variant.** The native HD build is selected from the package's `manifest.json` version, not only two exact CoA64.exe hashes. A 1.9.5 package with another official CoA64 build keeps the native Direct3D9 client and restores it if 1.2.18 replaced it. Newer package versions still use their official exe.
- 1.2.18's final copy check remains; 1.2.16's error display and 1.2.15's native/BOM/patch-T fixes remain.

## 1.2.18

- **Final CoA copy check handles the native CoA64.exe.** `VerifyTree` no longer compares the intentionally native client exe with the package's official size. This fixes the 1.2.16/1.2.17 error "The CoA package file is incomplete after the copy: ...\CoA64.exe".
- 1.2.17's package-version hash guard and all native HD/BOM/patch-T fixes remain.

## 1.2.17

- **Native HD is version-gated against the CoA package.** The setup hashes the package's official `CoA64.exe`; the native build is used only for the supported CoA Custom 1.9.5 exe builds. A newer package's official exe is copied instead, so new race data cannot run on an old native client. The client ZIP follows the same rule.
- 1.2.16's native-download shortcut and exact error message remain; 1.2.15's native D3D9 HD, BOM fix and patch-T check remain for supported packages.

## 1.2.16

- **CoA setup accepts an already-installed native CoA64.exe without downloading.** The native build is recognised by hash before `CoA64.zip` is fetched. This fixes the 1.2.15 setup failure on clients where a test build was already in place.
- **The exact CoA setup error is shown in the window** instead of the generic "See the AFK Realm log" message.
- **The native HD ZIP has two download URLs** (repository and release asset); the local sidecar and cache remain as fallbacks.
- 1.2.15's native D3D9 HD, UTF-8 BOM fix and patch-T check are unchanged.

## 1.2.15

- **Native D3D9 HD for CoA64.** The CoA setup installs a CoA64 1.9.5 build that opens the HD archives and tables with the normal 64-bit Direct3D9 renderer. It needs no x64 DXVK folder, ignores an existing one by default (`-dxvk` remains available), and keeps the HD character models. This replaces the DXVK-only HD path that still failed to cold-start on some PCs.
- **Native HD download.** The 8 MB build is kept as `CoA64.zip` in `%LOCALAPPDATA%\AFK Realm`; a copy next to `AFK-Realm.exe` works offline. The complete-client ZIP contains the native build too.
- **UTF-8 BOM fix for module SQL.** `MySql.RunFile` skips a UTF-8 BOM; the `mod-custom-races` `2026_10_25_00_hide_armor.sql` install no longer fails with `ERROR 1064`.
- **Full patch-T check.** A client with the old 19 MB patch-T now gets a clear setup error instead of missing custom-race models and portraits.
- **patch-Z remains quarantined**; hardware cursor and stale racial SQL handling from 1.2.13/1.2.14 remain.

## 1.2.14

- **DXVK 2.5.3 → 2.7.1.** The CoA setup now validates the existing x64 `d3d9.dll` and `dxgi.dll` and replaces an old version with the bundled 2.7.1 files (backup `.coa-patcher-backup`). This is for the remaining cold-start cases where deleting `Client\x64` fixed the launch.
- Hardware cursor (`SET gxCursor "1"`) and the cleanup of stale `custom-races-racials\*.sql` from 1.2.13 stay included.

## 1.2.13

- **Hardware cursor for CoA64/DXVK cold starts.** `WTF\Config.wtf` now gets `SET gxCursor "1"` (the old file is kept as `.coa-patcher-backup`). This matches the user reports: removing x64 fixed the launch but broke the software cursor, while hardware cursor fixed both.
- **Old custom-race racial SQL is removed.** `Server\configs\modules\custom-races-racials` is synchronised before setup; generated `.sql` files of races no longer active are deleted. The Custom races page now saves/synchronises even when no visible page change is pending.
- No need to delete the `x64` folder; the hardware cursor avoids the DXVK software-cursor path.

## 1.2.12

- **Stable DXVK config for CoA64.** The CoA setup writes `dxvk.enableGraphicsPipelineLibrary = False` and `dxvk.trackPipelineLifetime = False`; an existing `dxvk.conf` is backed up as `.coa-patcher-backup`. This addresses the cold-start access violation where running Ascension first made CoA64 start.
- The complete client ZIP also contains the stable `dxvk.conf` and the x64 `d3d9.dll`/`dxgi.dll`.
- Includes the 1.2.11 fix that clears the stale client-patch offer.

## 1.2.11

- **The client-patch prompt no longer comes back after a successful setup.** `Manager.CheckClient(false)` now clears the old `OfferClient` flag and `client-offered.txt` when `ClientAddons.Pending` is empty. The Next check therefore reports the client as current instead of asking for the same patch again.
- This is a follow-up to 1.2.10 (x64 DXVK, patch-Z quarantine, full patch-T validation).

## 1.2.10

- **CoA64 HD setup.** The CoA installer now embeds and installs the x64 DXVK files `d3d9.dll` and `dxgi.dll` when they are missing from the game's `x64` folder. These are the two wrappers CoA64 uses. Existing files are not overwritten.
- **HD crash workaround.** `Data\patch-Z.MPQ` is moved to `patch-Z.MPQ.coa-patcher-backup` during CoA setup and restored by the uninstaller. CoA64 1.9.5 currently crashes with this Ascension HD world archive; character, creature, item and interface HD remain enabled.
- **Portrait fix.** The setup verifies the full package `patch-T.MPQ`; the stale 19 MB client copy (four DBCs) removed the custom-race models and race portrait icons.
- The release requires a new **CoA Custom > Install / update** run so the x64 files and the patch-Z quarantine reach the game folder.

## 1.2.9

- **The Base races page lists only CoA's own playable races.** It no longer shows NPC rows such as Troglodyte, the Test Race, or old non-playable Tuskarr, Broken, Vrykul and Forgotten copies. Rows that an old race entry copied to a new number (Troglodyte 73, Forgotten 64) are hidden too.
- **A CoA install now makes exactly the playable races of the CoA package active.** Stale keys from older client versions and client-only races are removed from `CustomRaces.Races`; missing race numbers of package races are repaired. There are no on/off switches: the package races are on, and the client's own NPC/test/legacy rows stay off. Base-race choices are kept.

## 1.2.8

- **The client patch is no longer reported as outdated right after a CoA install.** The race settings are refreshed before the patch is built instead of afterwards, so the generated patch record still matches its inputs.

## 1.2.7

- **Classic Classes use the CoA switch again.** `mod-classic-classes` no longer adds the extra classic row or hides `CharCreateSwapClassesButton`; the CoA button now switches from the CoA classes to the classic classes, keeping the module's Reborn class functions.

## 1.2.6

- **CoA client uninstall.** Every CoA setup run now records the client files it touches. **Remove CoA client files** restores files that existed before and deletes files the setup created. It leaves WTF, Cache, screenshots and personal add-ons alone.
- The record is stored in the game folder as `.afk-coa-install.tsv`; installations made before 1.2.6 have no record and cannot be removed safely.

## 1.2.5

- **AFK Realm can run from the game folder.** The "game or launcher is running" check now ignores AFK Realm's own process, so the manager does not block its own CoA setup when its exe is next to `Ascension.exe`.

## 1.2.4

- **Missing race config is recreated.** On a fresh or reset server, `mod_custom_races.conf` can be absent. The CoA setup now creates it from the module's `.conf.dist` before writing the race settings. Without this, `CustomRaces.UseCoAUI` could not be set to 1 and the client patch still contained the old `CustomRaces.lua` race selector.

## 1.2.3

- **CoA setup installs the complete client in one step.** It now also installs the add-ons of the installed modules, then builds the AFK client patch. Running Modules > Game client afterwards is no longer required.
- **One player ZIP for CoA servers.** The CoA player ZIP contains the CoA package, the module add-ons and the AFK client patch. The separate AFK-only export is hidden while a CoA package is configured.

## 1.2.2

- **CoA Custom setup no longer copies silently.** A locked file, a running game or launcher, or a full drive now stops the setup with an error instead of reporting success while CoA files are missing. After copying, every package file is checked for presence and size.
- **The CoA Custom paths are remembered.** Package, server and game-client folders are saved separately and are filled in again when the page is opened.
- **Setup refuses to run while the game or launcher is running.**

## 1.2.1

- **Base races page fixed.** Modules > CoA Custom > Base races now shows only the CoA custom races and only their base-race selection. The old race switches, stock-client races, importer and race-number tools are no longer reachable; visibility remains in the CoA UI.
- **Release check:** 1.2.0 still exposed the old Custom races page through its secondary entry. 1.2.1 replaces that entry with the base-only page.

## 1.2.0

- **CoA Custom setup in AFK Realm.** Modules > CoA Custom installs or updates a CoA Custom 1.9.3 package by copying its finished client files and settings. The setup is part of AFK Realm; there is no separate patcher EXE. The old race importer is no longer part of this path: the CoA UI owns race and class selection. The CoA server DBCs and SQL are copied too (the racial spells live in `Spell.dbc` and the other server DBCs); `worldserver.exe` is never replaced, so the AFK core and `mod-classic-classes` remain authoritative.
- **CoA is installed as-is.** The CoA client package is not run through AFK Realm's old race check/repair. The base-race page lists only CoA custom races, not the stock races of the base client; duplicates such as Pandaren or Forest Troll are marked with their faction, and their base races match that faction. The CoA UI remains authoritative for visibility and class choice.
- **Complete client ZIP.** Modules > CoA Custom can export the complete CoA client package (MPQs, client_root, add-ons and the AFK client patch) as one ZIP, ready to unpack into a game folder on another computer.
- **Private CoA Custom download.** CoA Custom is downloaded only from `ilusixn/CustomRacesCoa`; the old public/fallback package is no longer used. The first click asks for a separate CoA GitHub key (stored apart from the module-catalog token); without it there is no download. Fine-grained tokens need `Contents: Read-only` on that repository.
- **The web version has the same CoA setup.** The Windows and Linux web interface can check, install or update the package, download newer CoA releases, rebuild the client patch and export the complete client ZIP. New MPQs and files of a newer package are copied as well.
- **Linux:** the server page recommends `libjemalloc2` and Redis for noticeably faster databases and world server performance, with the Ubuntu/Debian and RHEL commands.
- **The CoA setup speaks every AFK Realm language.** Its labels, buttons, messages, log lines and the ZIP read-me are translated in German, Spanish, French, Portuguese, Russian and Simplified Chinese, with English fallback.
- **Classic classes and the CoA UI fit together.** The AFK client patch keeps `mod-classic-classes`, hides the CoA class-switch button after every class refresh, lights the race portrait circles for every race and class, and adds the classic classes to `CharBaseInfo` for races 1-127. The CoA and classic class icons use the same smaller scale and are centered in the class container, so the extra row fits the CoA creation screen.
- **Login and loading screens.** The AFK Realm badge stays on the login wallpaper (parented to `AccountLogin`, so it disappears with the login screen) and on the loading screens, not as a permanent glue overlay.
- **Version 1.2.0** in the window and the web project.

## 1.1.17

- Custom races: 1.1.16 gave a race whose model is a stock race's original model (CoA Custom's Darkfallen: the classic Blood Elf) the original hair textures only. The scalp layers it borrows (`Character\BloodElf\Female\ScalpUpperHair00_00.blp`, a copy of it under the unisex name, `Character\BloodElf\Male\Scalp…`) came from the HD patch as well and painted the HD hairline into the classic face. Now every texture such a race borrows from the stock race is the original one; a name only the HD patch has is replaced by the texture Blizzard's own CharSections gives the stock race in the same place (same sex, section, style and colour), and where Blizzard has none - the classic Blood Elf has no scalp layers - the layer stays empty and its HD file leaves the pack. Hair colours only the HD patch has (the man's colours 13-15) take the original texture of the nearest colour. Whether the model is the original one is now told by its body and its hair together (32x32 grid; Darkfallen: 100 % like the classic Blood Elf, 28-29 % like the HD one). The new file names are built with backslashes on every system (on Linux `Path.GetFileName` kept the whole path). Packer version 6: the packs are packed again by themselves at the next **Game client › Install**. Tested by packing CoA Custom's Darkfallen against the Descension client: every hair row points into the race's folder, no scalp layer is left, every texture of its sections is in the pack.

## 1.1.16

- Custom races: CoA Custom's Darkfallen model is the classic Blood Elf model (128x128 hair texture), but it borrows `Character\BloodElf\HairNN_NN.blp`, which the Descension client's HD patch (patch-Q) replaces with a 512x256 texture laid out for the HD Blood Elf. On the Darkfallen the hair, ears, brows, beards and earrings showed pieces of jewelry and black. The race packer now compares where the race model draws its hair on the texture with the stock race's original and replaced model; when the race model fits the original, the original textures from the game's own archives go into the race's folder (`Character\Darkfallen\Female\BloodElfHair00_00.blp` and so on) and its hair rows point there. The Blood Elf keeps the HD ones. Packer version 5: existing packs are packed again by themselves at the next **Game client › Install**.
- Windows: after an update (or a restart of its own) the old AFK Realm window stayed open next to the new one. Since AFK Realm has no console window (1.1.12) nothing closed the old browser window; the old process now closes it before it ends.

## 1.1.15

- Custom races: CoA Custom's Darkfallen has 40 hair styles in CharSections but only 10 (men 9) in CharHairGeosets, while her model has 20 hair shapes (men 16, the Blood Elf ones). A style beyond the table froze the barber and the creation when clicked through, and a character made with one was drawn after the next login with another shape under the Blood Elf hair texture - hair, ears and brows full of ornaments. The race packer now reads the hair shapes from the model (`00.skin`) and adds the CharHairGeosets rows the table never named (shape = style + the race's step): Darkfallen keeps styles 10-19 (men 9-15). Styles and beards that still have no shape are left out of the race's sections. Races of EsteriaAppearance.dll keep their rows (the DLL draws them). Packer version 4: existing packs are packed again by themselves at the next **Game client › Install**.
- Windows: when Edge ends at once with code 0 and no page comes (a browser process left over from an earlier AFK Realm window holds its profile, takes the window over and never shows it), AFK Realm tries once more with a new browser profile before it falls back to the default browser. `startup.log` notes when the page connected.

## 1.1.14

- Custom races: a fresh Descension client has `Interface\CharacterFrame\TemporaryPortrait-<Sex>-<race>.blp` for the stock races only, so a custom race's portrait in the character list and the paper doll stayed blank. The race's icon is put under that name into the race archive when the client has no picture (stamp `portraits 1`, so the next **Game client › Install** rebuilds the archives).
- Custom races: hair rows that name `Character\BloodElf\Female\Scalp…` / `\Male\Scalp…` point at the unisex `Character\BloodElf\Scalp…` when the pack has it; the other file painted a wrong hairline and forehead on Darkfallen.

## 1.1.13

- Windows: when the app window closed before its page ever reached AFK Realm (the browser did not start, an antivirus stopped it, a firewall blocks 127.0.0.1), AFK Realm ended after a few seconds without a word and without an error. It now opens the page in the default browser instead. Every start writes what it did to `startup.log` in the settings folder (`%APPDATA%\AFK-Realm`): administrator restart, another AFK Realm already running, which browser the window used, how it ended. The Get help ZIP includes it.
- Linux, existing server folders: the engine stops with a plain explanation when the database's start script cannot be made executable (a drive without Linux permissions), instead of PowerShell's "Cannot run a document in the middle of a pipeline".
- Linux: a new server folder on a drive mounted with `noexec` is refused with the command that fixes it (`sudo mount -o remount,exec <mount point>` and the same in `/etc/fstab`). The permissions there look right, but no program runs - the database's start script failed with "Cannot run a document in the middle of a pipeline".

## 1.1.12

- **A failed start says why.** Since 1.1.6 the Windows version has no console window, so a start that failed just vanished after a few seconds. Now the error goes into a message box and `startup-error.txt` in the settings folder (`%APPDATA%\AFK-Realm`, also in the Get help ZIP). Answering No to the question for administrator rights says that AFK Realm needs them.
- Custom races: a missing texture of a race (its own client lacks it too - CoA Custom's High Elf has 138 such paths, a skin colour 62 among them) takes the same layer of the nearest colour of the same look. Before, an upper face or the torso was left empty, and the High Elf showed half faces with CoA Custom's looks.
- New server folder: an apostrophe or other signs in the path are refused (the Visual Studio installer rejects `C:\Vol'jin` with error 8004). On Linux a folder on a drive without Linux file permissions (an NTFS/exFAT drive of Windows, a network share) is refused: the database ignored its world-writable settings file there and its start script could not run ("Cannot run a document in the middle of a pipeline").
- mod-custom-races (update the module): the character creation crashed now and then when a race or sex was chosen with many races on - the game's race list ran past the room of the script engine; the race portrait of the navigation is made anew after the game paints it.

## 1.1.11

- **Custom races: reputations and friendly NPCs.** A character of an added race saw every NPC as neutral and an empty reputation page, and a race change to it seemed to wipe the reputations. The server gave the race its base race's reputations (mod-custom-races lends the race masks of the faction table at its start), but the game client works out starting standings and which factions it shows from its own `Faction.dbc`, which knew nothing of the race. The client patch now lends the same masks in the client's `Faction.dbc`: every race mask that admits the base race admits the race too. For a race above 32 the bit the client reads (its number's lowest five bits) is lent, unless a race of the realm with another base race has that number.

## 1.1.10

- Custom races page: races could no longer be imported once a race folder had races - **Add races …** skipped the first step. It now always asks where the races come from (go on with the races you have, take races from CoA Custom's folder, choose another client, or download CoA Custom), and an **Import races …** button sits next to it.

## 1.1.9

- **Moves of client races tidied up by themselves.** Moving the same race again and again wrote chains (`16:76 76:77 77:83 83:84`). The Custom races page now writes one move per race, from its number in the client to where it ends (`16:84`), leaves out moves that do nothing (a race the client does not have, a number that is taken, a move back), and puts them in an order in which every new number is free. Existing settings are tidied at the next opening of the page or client install; what the moves do stays the same.
- **Fixed: moved client races were switched off** ("no row for it (its row is under number N)"). Client races moved to other numbers on the Custom races page (`CustomRaces.MoveClientRaces`) were moved *after* the edits that make a race playable or copy it to its number, while the page writes the number after the move. A copied race found nothing to copy, and a race edited in place had another race's row edited. The moves now come first. A move onto a number another race has, or of a race the client does not have, is left out with a note, as the page reads it (chained moves like `42:65 65:72` keep working).
- **Races with textures their own client lacks stay on.** When packing a race again did not bring the textures the race check missed (CoA Custom's Zandalari Troll has rows for torso skins it does not ship), its rows stop pointing at them: an extra layer (torso, legs, upper face) is left empty as on stock races, a missing main texture takes the one of the nearest colour. Only if textures are still missing after that is the race switched off.
- Race check: a race found under another number by its file name prefers the row with its own name (a Troglodyte and a Murloc of the client share the file name).

## 1.1.8

- Windows: the build stopped at CMake with "Could NOT find Boost (missing: filesystem program_options iostreams regex thread) (found suitable version ...)" when another Boost was set in Windows (environment variable `BOOST_ROOT`, e.g. a newer Boost installed for something else, without the compiled libraries). The core's CMake takes that variable before anything on the command line. The engine now points `Boost_ROOT`/`BOOST_ROOT` at the Boost it uses for its own run (Windows' settings are not changed), says so in the log, and makes CMake look for Boost again (`-U Boost_*`), so a failed run's cache does not keep the other one.

## 1.1.7

- **Fixed: every imported race was switched off at Game client › Install** ("the race table of the game has no row for it"). The race check read the new client patch as if the game loaded it before `patch.MPQ` (by the characters of the names, `patch.MPQ` sorts after `patch-ZZZZZ.MPQ`), so the rows of the client's own `patch-M.MPQ` hid the rows of the imported races. It also left out the race archives (`patch-ZYG..`) with their models. The check now reads every archive the game reads, in the game's order. The final check and **Check the races …** read the installed patch and race archives too.
- Race check: when a race of the game client has no row under its number, it looks for the row by the race's file name and takes it from there (a race moved to another number) instead of switching the race off; the message says where the row is.
- `logs\race-check.txt` lists the race settings (number, source, copy, import, file, base of every race, the moves of client races), so one file shows what the check saw.

## 1.1.6

- Custom races: a race of the game client whose number differs from the number of its row there (an Esteria race given CoA Custom's number by the race check, or a number changed by hand) was switched off at the next client install ("the race table of the game has no row for it"): its rows were edited in place instead of copied to its number. The race check now copies them (as for the High Elf), the page writes `Copy = 1` for such a race, and the numbers check of the page leaves a copied race at its number.
- Windows: the web version no longer opens an empty console window next to its own window (it is a window program now). Started from a command line with `cli`, `--help`, `--no-window` or `--listen`, it writes into that console as before.
- **The web version is AFK Realm now, on Windows too.** The release's `AFK-Realm.exe` is the web version (the classic WinForms exe is no longer built or released). The classic exe of 1.1.5 and older updates itself from that file name, so its usual update notice moves every classic user to the web version in place: same file, same desktop shortcut, same settings and servers, servers keep running. `AFK-Realm-web.exe` stays in the release (the same file) for the web builds 1.1.0-1.1.5; the web version updates from `AFK-Realm.exe` from now on. The build stops if the Windows file reaches the 50 MiB the classic updater accepts.
- Race packs stay up to date by themselves: every pack records the packer version (`packer`) and what its client was (`sourceStamp`: the CoA Custom version AFK Realm downloaded, plus names and sizes of its archives). At **Game client › Install**, a pack made by an older packer, or from an older CoA Custom than the one in the CoA Custom folder now, is packed again from that folder before the patch is built - no re-import by hand. A pack whose client is gone keeps working as it is; `afk-repack-tried.txt` in its folder stops a retry until something changes. Packs of another client (Ashen Order …) are never packed from CoA Custom.
- Linux: names are case-sensitive there, Windows paths use backslashes. Every path into the game folder, the CoA Custom package and the race folder now goes through one function that uses the right separators and the spelling that exists on disk (`Data`/`data`, `Interface/AddOns`/`addons`, `.MPQ`/`.mpq`, `Esteria*.bin`). Fixed on the way: the CoA Custom download and the game client download wrote files named `Data\Retail\...` instead of folders, the Esteria fitting files next to the game landed in the same wrong place, and model heights of imported races were not found.

## 1.1.5

- **Problem? Get help**: a button that is always in view (side bar of the web version, top bar of the Windows version) gathers the logs of the build and the server, crash reports, the settings without passwords, the database error log and the logs, crash reports and file list of the game client into one ZIP in the Downloads folder, and says how to send it on Discord. Crash dumps go into a second ZIP. Every error message of a task offers the same button.
- Custom races page: one list with every race once (grouped by side, "starts like", men/women only, its state), plain-language decisions with the recommended answer first (CoA Custom missing, no room, a place taken), a guided first setup (get races, choose, check, into the game); race numbers, the 64-race patch and file tools moved under "Advanced". A race the game has and CoA Custom too takes CoA Custom's looks by default, with a link to switch back.
- The High Elf (made from the Blood Elf row) is Alliance again and starts like a Human; it was shown as Horde, starting like an Orc.
- Linux: game folders whose archives are named `.MPQ` (upper case, as the game ships them) are found again.
- Race check and repair: before the client patch goes into the game, every custom race that is switched on is checked for both sexes against what the game client will read (race row, model and its .skin, skins/faces/hair/underwear rows, a face and an underwear for every skin colour, double rows, HD rows paired with the wrong look, missing textures, helmet coverage of its prefix, Esteria races without CoA Custom's exe or number) - and repaired: helmets of the base race, strict section rules, CoA Custom's exe and 64-race patch switched on, the Esteria race given CoA Custom's number (mod-custom-races moves its characters along), an imported race packed again from CoA Custom's folder. The patch is built again until the check is clean; a race that cannot be repaired is switched off with the reason. Before that, the Custom races settings are written again from the client and race folder, so a page never saved after an update cannot give stale values. The result goes to `logs\race-check.txt` and the install message; the Custom races page has a **Check the races …** button.
- Copied races (the High Elf from the Blood Elf): Death Knight rows that have an ordinary twin are dropped instead of being made playable, and HD rows keep the pairing the copy gave them. The High Elf showed Death Knight faces and its eyes beside its eyes.
- Custom races: a race counts as having its own helmets only when its prefix has (nearly) every helmet the stock races have, in the game client and its race pack. A race with helmets for some items only (Esteria's Vulpera, Eunoia's races) showed the blue and white placeholder cube for every other helmet, the CoA items above all; it now wears the helmets of its base race, as CoA Custom does it. Save the Custom races page and install the client patch again.
- Race packs: in a model folder the player's client already has in part (`Creature\Banshee`, `Character\Worgen`), files the other client changed under the same name are taken as well, not only those that are missing. CoA Custom's fixed models and textures stayed the old ones. Re-pack the affected races.
- Race packs: races with women only (CoA Custom's Banshee, Harpy and Alpha Goblin) are marked `FemaleOnly`; the character creation offers only the woman and the server makes men of them (bots) women.
- Racials: the rows of an older CoA Custom server pack (1.8) are added to those of mod-custom-races instead of replacing them, so the races of CoA Custom 1.9 (Hozen, Sylvari, Mantid, Ethereal, Kyrian, Venthyr, Slime Giant, Centaur, Banshee, Faceless One) get their racials.

## 1.1.4

- Male-only race packs save `MaleOnly = 1` even when the race folder came from an older client or pack. The web and Windows pages use the same known list as the client script.

## 1.1.3

- Custom races with two faction rows use a base of their own side. A saved Alliance base is not reused for the Horde row: Pandaren Horde falls back to Orc, Dracthyr Horde to Orc, Darkfallen Horde to Blood Elf, and an old wrong base is corrected when the page is saved. The web and Windows pages agree.
- Every known male-only race is now marked as such even when the client tables still carry a female display or a reused female row: Fel Orc, Broken, Vrykul, Tuskarr, Taunka, Forest Troll, Ice Troll, Skeleton, Northrend Skeleton, Troglodyte, Thin Human, Gnoll and Saberon. The client script also carries this list, so older race folders cannot offer the female button.
- Race pack files: decoration texture repair checks `.mdx` models too (Dracthyr female), not only `.m2` (Highmountain Tauren and the other female models). Re-pack the affected races.
- The 1.1.0-1.1.2 web/Linux interface is the current base.

## 1.0.67

- Client: the Esteria texture-worker delay crashed the client before the login screen. The ten-second thunk of 1.0.64-1.0.66 had lost its `pushad`; its `popad` took 32 bytes off the stack that were never put there. The thunk is whole again, and a DLL that already carries the broken thunk is repaired.
- Client: the base relocation of the replaced `push` at the worker site is removed. `EsteriaAppearance.dll` is built for ASLR; loaded at another address, Windows added the difference inside the new jump. This affected every delay version since 1.0.50.

## 1.0.66

- The two faction rows of a race are separate entries on the Custom races page (Pandaren Horde/Pandaren Alliance, Dracthyr Horde/Dracthyr Alliance, Darkfallen and so on). Changing the Alliance entry does not change the Horde one; the page now gives a new Horde entry a Horde default instead of Human. Existing saved bases are kept, so set the Horde row as well.
- The default Horde Vulpera no longer takes VulperaEsteria's racials. `CoaRaceOf` mapped every pack with “vulpera” in its name to CoA Custom row 74; it now uses row 19 for the default Vulpera and row 74 only for VulperaEsteria/Esteria. Stale `Racials` entries are removed when the page is saved.

## 1.0.65

- Custom race packs now include files in folders the player's client already partly has. Before, a race whose male files were already in the client (Dracthyr, Haranir and others) only got the model files for the female side; her textures and meshes outside the model header were skipped. The packer now adds every source file the client lacks without replacing existing files. Re-import/re-pack the races after updating.
- Race archives group up to 16 races or about 1.5 GB per `patch-ZYG##.MPQ` (was four). Small races share archives, so many active races no longer mean dozens of MPQs.

## 1.0.64

- Client download: empty files in the public manifest (`Data\Content\Transmogrification*.json`, `HD_Patches_Description.txt`) are written as empty files instead of looking for a `.part` object that cannot exist. This fixes “Could not put …TransmogrificationItemData.json into the game folder: …\.part not found”.
- Server updates: a PowerShell variable-name collision (`$paths` in the three-way patch helper vs. the global `$Paths`) no longer aborts patch application with “The property 'Log' cannot be found”. Module patches that need a three-way merge can now be applied; failed reverse checks are quiet.
- Client startup: the Esteria appearance texture worker waits ten seconds instead of two before using the D3D9 device, and an already patched two-second DLL is re-patched. This targets the ACCESS_VIOLATION in `EsteriaAppearance.dll` that some female Haranir/Dracthyr characters hit on a cold client start.
- Update notices: the game-client and CoA Custom notices only appear when the package is already installed and newer. A missing client or CoA Custom package is no longer advertised as a download at the top of the main page.
- Race archives: the races now share grouped `patch-ZYG##.MPQ` archives (at most four races or about 1.5 GB each), and the old one-per-race archives are removed. With many active races the client no longer has to load dozens of extra MPQs, which is the suspected cause of the missing-WotLK-data report.

## 1.0.63

- The game-client and CoA Custom update notices now sit in the same top strip as the core and module update notices, instead of inside their cards. Their card buttons still change to “Update game client …”, “Update custom races …” or “Download …”.
- The server line shows uptime as hours:minutes:seconds and adds the worldserver's last update time from `server info` (“5 ms tick”, with the mean) next to the memory usage. The value is fetched over the local SOAP line at most every ten seconds.
- Custom race portraits use the stock round portrait mask again. The round texture is remembered per button so repeated layouts and scrolling do not create a new texture every time; custom race icons stay round without exhausting the client's textures. (Needs the updated mod-custom-races client file.)

## 1.0.62

- Client and CoA Custom update notices: the main page now shows when a newer game-client manifest or a newer `coa-custom` release exists, in the Game client and Custom races cards. The buttons say “Update game client …”, “Update custom races …” or “Download …” and open the relevant window. The Game client dialog also checks the manifest and labels its download button with the available version.

## 1.0.61

- Game client: AFK Realm can download and update the complete client from the public CoA development launcher. The launcher's manifest and content-addressed object store are used directly: every file is checked against its size and SHA-256, interrupted downloads resume from `.part` files, and a state file makes later updates skip unchanged files. WTF, Cache, add-ons, logs and realmlist are never written; DXVK/graphics wrappers and changed game files are kept or backed up. A real Cancel button is available for the 43 GB first download.
- The Game client dialog now has a “Download client …” button; after the download AFK Realm can install the module add-ons and client patch as before.
- Races: Custom races has a “Download CoA Custom …” button. It downloads all ZIP files of the newest `coa-custom-*` release (client and server), verifies every GitHub asset, extracts all of them into the same race folder and opens the race selection. A background check shows when a newer CoA Custom version is available.

## 1.0.60

- Races: the client's stock-copy rows are recognized as placeholders, not as separate races. This is the 51–61 block: Human2 at 51, NightElf2 at 54, Undead2 at 55, Tauren2 at 56, Gnome2 at 57, Troll2 at 58, BloodElf2 at 60 and Draenei2 at 61, plus the Orc2/Dwarf2 rows. A custom race whose intended number is one of these now keeps that number and replaces the copy, instead of being pushed to a free number. This fixes Alpha Goblin 57, Dracthyr 54/58, Eradar 55, Harpy 56, Illidari 60/61, Ogre 53 and Undead Gnome 51, and preserves Esteria appearance/race IDs.
- Client: the old AFK `patch-Y.MPQ` is now removed on patch build/export as well as install, including in locale folders, but only when it carries AFK Realm's own stamp. Previously a ZIP export could leave it behind.
- Portraits: update mod-custom-races; its stock-copy handling and direct icon portraits are needed together with this build.

## 1.0.59

- Core: the CoA core moved to `Conquest-of-AzerothCore/azerothcore-wotlk-coa`. AFK Realm builds from the new address; an existing source folder is switched over on the next build, and the revision recorded under the old address still counts.
- Modules: a module patch whose three-way merge leaves conflict markers is undone completely (files and index) and reported as not applied, instead of leaving a half-patched core that fails to compile (`<<<<<<<` in Player.cpp).
- Races: the updated race module draws icon portraits without `SetPortraitToTexture`; with many custom races the client ran out of portrait textures and every button showed the whole portrait sheet.
- Classic classes: the updated module's core patch no longer depends on the include list of Player.cpp.

## 1.0.58

- Races: Dracthyr Alliance and Horde now use their own CoA source rows (54 and 58) and are no longer treated as the same race when numbers are assigned. This fixes the fresh 1.9.1 import where both asked for 54 and the client reported that 54 was already Night Elf.
- Races: race-folder packs are matched to the client row they came from before falling back to name/file matching, so two variants that share a model file do not both attach to the first row.
- Races: the CoA racial mapping is corrected: Pandaren uses CoA race 20 (not 18/Vrykul), both Vulpera variants use 74 (not Pandaren 20), and Darkfallen uses its source row 80/81. This fixes the wrong Pandaren, Vulpera and Darkfallen racial sets.

## 1.0.57

- Client: CoA Custom's loading screens now come only with a CoA Custom client, not on every server. A stock client keeps the original WoW loading screens.
- Client: the late `patch-ZZZZZ.MPQ` and the AFK badge remain on the CoA loading screens. Stock loading screens are not replaced by AFK Realm at the moment; putting the badge on every stock screen needs a separate pack of modified stock BLPs, because the loading screen is drawn by the engine and is not an add-on frame.
- Races: the character-creation fixes from 1.0.56 remain (native CoA options/icons, no doubled Esteria rows, base-race portrait fallback). The affected user needs the updated module as well as AFK Realm.

## 1.0.56

- Client: AFK Realm's loading-screen branding is now a base client patch, not a module feature. It uses CoA Custom's Ilusixn loading screen for every map, adds a `powered by AFK Realm` badge in the lower left, and is present even when no module or race is installed.
- Client: the AFK client patch is now `Data\patch-ZZZZZ.MPQ`, after CoA Custom's `patch-ZZZD.MPQ`; a `patch-Y` archive would be overridden by CoA's loading-screen archive. The old `patch-Y.MPQ` is removed when it carries AFK Realm's own stamp.
- Races: character creation no longer doubles the Esteria appearance rows on CoA 1.9 clients. Those clients draw the rows themselves (`COA_EsteriaRefresh`); the module skips its old second set.
- Races: a race with a native CoA icon now keeps it instead of being replaced by the generic round atlas, so many-race buttons no longer all show the same picture.

## 1.0.55

- Races: an imported CoA race can keep its source number (Gnoll 83) when the client still has a hidden or non-playable `ChrRaces.dbc` row at that number. It is no longer pushed to a low free number such as 14 just because no visible race uses 83.
- Races: orphan `CustomRaces.<race>.Id` lines from a race deleted out of the race folder are cleared before numbers are assigned, so they cannot block 83 invisibly.
- Races: a client race with its own CoA number is restored from an old copied number when no character uses the copy, and an imported race is matched to the same client race even if a client update renamed its model file.

## 1.0.54

- Races: the automatic number assignment now includes CoA Custom's free numbers 64 to 127 when the high race numbers are on. A client with many free high numbers no longer reports "All 23 free race numbers are taken" while the page shows 23 of 85 free numbers in use; an imported race such as the Hozen can take a free high number.

## 1.0.53

- Races: an imported CoA race keeps its CoA number even when the CoA pack folder is gone. The fallback uses the race pack's source number and the known CoA mapping (Gnoll 83, Sethrak 82, Saberon 97, and so on) instead of assigning a free number such as 14.
- Races: a race that belongs to the client under its own CoA number (for example Gnoll 83) is put back from an old copied number when no character uses the copied number. Characters are never moved silently.
- Races: a race pack whose model file was renamed by a CoA client update is matched to the client's race by its source number and name, so it does not become a second race competing for the same number.
- Races: the high race numbers switch on the page must be on for 83; with it off, only numbers below 32 are available. The page now shows this directly.

## 1.0.52

- Client start/race patch: if the CoA Custom pack folder was deleted after its files were installed, the client patch no longer insists on that folder. It uses the installed `dinput8.dll` next to `Ascension.exe` for state, repair and the ZIP, and keeps the other installed client-root files instead of deleting them.
- Race setup: the 64-race patch and CoA Custom's high race numbers now have visible switches, so they can be turned off when a client has no 64-race DLL. Import still turns both on automatically.
- Race setup: a race saved by an older client or an older race folder is removed from `CustomRaces.Races` when the page is opened or saved. If the client patch is built before that, a stale `ChrRaces.dbc` row is skipped with a note instead of stopping the whole build.
- Config: a hand-edited `.conf` with two lines for the same option now follows the server and uses the last line. Saving replaces all copies, so appending `CustomRaces.MoreRaces = 1` can no longer be overridden by an older `= 0` above it.
- Client patch: the missing-64-race-DLL error now says to import the CoA client again or put the DLL next to `Ascension.exe`; it no longer tells the user to switch off an option that had no switch.

## 1.0.51

- Race import: choosing a CoA Custom pack now finds its `client_root` and 64-race `dinput8.dll` even when the user picks the pack root, `files`, `files\client` or `files\client_root`. The import switches `CustomRaces.MoreRaces` and `CustomRaces.HighRaces` on and fills `CustomRaces.MoreRacesFile` from the DLL in `files\client`, `client_root`, the pack root or the race folder's `_Client` copy.
- Race setup: an already chosen CoA Custom client now fills a missing or stale `MoreRacesFile` and turns `MoreRaces`/`HighRaces` on when the page opens, so an earlier import that left the DLL disabled is corrected.
- Race import: if the pack's DLL is only kept by the race packer in `_Client\dinput8.dll`, that copy is used. A plain repack with a 64-race DLL is configured as well; it still does not invent a CoA `client_root`.

## 1.0.50

- Client patch: AFK Realm now applies both client binary fixes itself when it builds, installs or exports the client patch from a recognised CoA Custom 1.9 `client_root`. The `Ascension.exe` customize/character-select thunks and the `EsteriaAppearance.dll` two-second worker delay are written to temporary copies; the source pack is not modified. Both the installed files and the ZIP use the patched copies, so players no longer run the Python tools by hand.
- Client patch: the patchers are fingerprint-checked. An already patched or unknown client is left unchanged; `mod-custom-races/tools/customize_extra_patch.py` and `esteria_start_delay.py` remain for verification, manual preparation or a different CoA build. The client root still supplies `dxvk.conf`, DXVK 2.7.1 `d3d9.dll` and `Data\Retail\Assets\EquipmentFitting\*.bin`.

## 1.0.49

- Client start: CoA Custom 1.9's `EsteriaAppearance.dll` starts its texture worker before the D3D9 device and its first texture objects are ready. That timing race made cold starts crash before the login screen; another GPU-heavy program only hid it. The client pack now carries a version-checked DLL patch that waits two seconds at the worker start. `mod-custom-races/tools/esteria_start_delay.py` reproduces it; the proper upstream fix is a ready signal from the renderer.
- Client start: the preceding `dxvk.conf`/DXVK 2.7.1 changes remain, but they were not sufficient on their own. The worker delay is the part that removes the crash.

## 1.0.48

- Client patch: CoA Custom keeps the armor-fitting tables for the imported races in `client_root\Data\Retail\Assets\EquipmentFitting\*.bin`. The client-root allowlist treated every `Data\...` path as the game's own folder and silently dropped this subtree. It is now copied to the game's `Data` folder and included in the ZIP for other players, so the new races keep their fitted armor models.
- Client patch: the rest of `files\client` remains a source for the race packer, not a wholesale client overwrite; `files\server\dbc` remains the server source. Importing the CoA package therefore still builds race-specific `patch-ZY<race>.MPQ` files instead of replacing the player's client archives.

## 1.0.47

- Races: customizing an existing Esteria race now keeps the sixth appearance value. The client patch adds the value from the same `HighmountainFields` the preview uses (one byte for Highmountain/Earthen, eight bytes plus `HRC1` for Haranir), and `patches/core-customize-extra.patch` stores it in `characters.extraAppearance`.
- Races: a cold start now sets `EsteriaAppearanceContext` before the character-select hook, so face, hair, beard and tail use the same Esteria sections as the preview. The unit hooks stay untouched; they also run for NPCs and bots, and a non-character pointer there crashed the world entry.
- Races: opening a paid customization no longer randomizes an existing Highmountain look; only a new character starts from the creator's random/first-choice look. A single option can therefore be changed and saved.
- Client start: the client root must use a `dxvk.conf` without `dxvk.enableGraphicsPipelineLibrary` and `dxvk.trackPipelineLifetime`, and the supplied DXVK 2.7.1 `d3d9.dll`. The old settings crashed the Esteria texture loader on a cold start; running another GPU program only hid the timing race.
- Client patch: the patched CoA `Ascension.exe` is built by `mod-custom-races/tools/customize_extra_patch.py`; the server core change is `patches/core-customize-extra.patch`. Characters keep their appearance across logout and a full client restart.
- Module patches: if a patch's code still matches but its context moved (for example after a module update), the engine retries it with a three-way merge instead of silently building without the change. Patches that really conflict are still reported and left out.

## 1.0.46

- Races: the login appearance repair added in 1.0.45 was removed. Esteria races such as Highmountain use appearance values that do not match the stock `CharSections` ranges; the repair treated those values as invalid and reset the look at every login. This release keeps male-only conversion at login, but no longer rewrites a valid look.
- Races: a race-changed character needs one visit to the character customization. Its old race's appearance cannot be mapped to the new race automatically.

## 1.0.45 (withdrawn)

- This release's automatic appearance repair reset valid Highmountain/Esteria looks on login. Use 1.0.46.

## 1.0.44

- Races: the server now receives the appearance tables of the imported races as well (`CharSections`, hair geosets, facial hair and hair textures). Bot creation can randomize skin, face and hair for every imported race, not only for races that happened to be in the server's old DBC files.
- Races: the server's original appearance tables are kept as `.afk-base`; when the last imported race is removed, they are restored. This covers the server side as well as the client patch.
- Races: old male-only bots are repaired at login. Characters with all appearance bytes zero get valid values from their race's server sections.
- Character window: the Hide Gear addon adds a movable button at the character frame and a `/hidegear` command. It hides all armor for everyone; weapons stay visible, and the choice is saved per character.
- Races: Gnoll and Saberon remain male only; old female Gnoll bots are turned into men at login.

## 1.0.43

- Races: an imported race whose model lies under `custom\...` keeps the file name of its source row in `ChrRaces.ClientFilestring` (Gnoll becomes `GnollHorde`, not the pack key `Gnoll`). This fixes the missing body textures and the white customization background.
- Races: the character-customization camera rows of the source race are copied into the client patch, so the Customize step uses the race's own camera instead of the one left from the previous race.
- Races: Gnoll and Saberon are male only, as in CoA Custom. The female choice is no longer offered for them; old female Gnoll characters are turned into men at login.
- Races: the Esteria customization buttons use the labels the appearance DLL returns; Gnoll has its own fallback names (Mane, Eyes, Outfit Color and the armor/outfit choices) instead of the generic skin/hair labels.
- Races: `race.info.json` records the source file and a male-only flag (version 5), so older race packs get the corrected values the next time the page is opened.
- Playerbots: the two walking switches are gone from the server settings. The Immersion module no longer changes them and its walking patch is removed; walking stays off.
- Immersion Life: Feles Noctis and Simple GeekAce are always created with the custom city activities; the obsolete "always create Feles Noctis" switch is gone.

## 1.0.42

- Races: the setup page is now split into imported races at the top and the races already in the game client below. The old armour/male/untested groups are gone.
- Races: one Import races button asks once for a client or repack, detects its archives, `Ascension.exe`, `dinput8.dll` and CoA Custom client files, and keeps the needed files next to the game up to date when the client patch is installed.
- Races: a race already in the game client can be moved to a free number, so an imported race can keep its original number. Stock races and races with characters cannot be moved.
- Races: an imported race whose number is taken now asks what to do - use a free number, move the existing client race, or cancel. Esteria races warn that moving their number can break their appearance.
- Races: `race.info.json` now records the source file beside the model folder, so rows that only share a number are no longer mistaken for each other.
- Races: the client patch now applies the number moves before the imported races are written.
- Immersion Life: beggars have their walking switch on the custom city characters tab.
- Playerbots: the walking switches are in the server settings. The Immersion module turns walking anywhere and indoor walking on when it is installed.

## 1.0.41

- Immersion Life: city residents now have a stable walk chance. 85 % walk, 15 % hurry by default; the value is on the City population tab.
- Immersion Life: beggars walk by default instead of running.
- Playerbots: `AiPlayerbot.RandombotsWalkingRPG` now means walking anywhere, as documented. `AiPlayerbot.RandombotsWalkingRPG.InDoors` now walks only under a roof; before, it was loaded but unused, while the first switch only worked indoors.

## 1.0.40

- Races: the free-number count and the assignment now use the same slots. A race no longer reports "all 21 free race numbers are taken" when most of them are free.
- Races: a CoA Custom race whose own number is taken can still take a normal free number. The page prefers numbers outside CoA Custom's race table, but no longer refuses the race when every free slot happens to appear there.
- Races: IDs above the free slots no longer count against the free-number limit, so the status line and the free buttons agree.

## 1.0.39

- Auction house bots: prices now form a band from what items really sold for: a low, a usual and a high price. Bots ask within it, undercut only down to its low and cannot ask more than its cap.
- Until an item has enough sales, the band is a fallback around the usual vendor-based price. No external scan or price data is needed, so realms with very different prices cannot poison it.
- The band is stored with the existing price memory; older tables get the two new columns automatically.
- The auction house page has the price-band settings on its Prices tab.

## 1.0.38

- Immersion Life: the module's quest system is gone. Quest code, quest settings and the quest hubs are removed; the normal Playerbots do the questing. Old quest hub rows are ignored and cleaned from existing databases.
- Immersion Life: city hub levels now follow World Journey's `journey_zone.bot_min/bot_max` for the zone each hub stands in, so capitals, towns, Outland and Northrend keep the same level brackets as the journey.
- Without World Journey, or for a hub whose zone has no journey bracket, Immersion keeps the hub's original level range as the fallback.
- All hub, custom, fishing and old quest level ranges are clamped to the server's maximum level, so nothing asks for level 80 on a level 60 realm.
- The setup page applies the quest-hub cleanup together with the module's other database files.

## 1.0.37

- The module selection screen can sort the AzerothCore catalog: Recommended, Name A-Z, Name Z-A, newest first, oldest first and most stars. The choice stays while searching and reloading.
- The texts added in 1.0.35 and 1.0.36 are correct in all six languages again; some had lost their accents and non-Latin characters.

## 1.0.36

- Immersion Life: the chatter settings are now on the City population tab. Chat range, conversations, player reactions and the chat timings of legendary residents, beggars and buyers are together there.
- Fishing and PvP have their own chatter cards on their tabs.
- Cities and towns: the quest hubs and their controls are gone from the page. The normal playerbots do the questing; the module's own quest system stays off.
- Custom city characters: every custom location the module ships with remains on the page, per role.
- The legendary residents' config line for the yell chance is a proper option again instead of a broken line.
- No module defaults are changed by the page.

## 1.0.35

- Immersion Life: the setup page now shows only the settings worth changing, in six tabs: city population and time of day, movement and life, every city and town, custom city characters, fishing and PvP.
- Cities and towns: every hub has its own switch and population; quest hubs also have questing and their level range.
- Custom characters: legendary residents, beggars, buyers and training scenes can be switched on, and their population is set per city.
- Fishing: every fishing city has its own switch and population. PvP: every zone has its own switch and population range.
- The raw *All settings* tab is gone. Uncommon internals stay in the config file. No module defaults are changed by the page.
- All new labels are available in the six languages.

## 1.0.34

- Immersion Life: the setup page now has an All settings tab. Every option of the module is generated from its config template, grouped by area, searchable, with its description and the right control for switches, choices and values.
- No module defaults are changed by the page; every default stays as the module ships.

## 1.0.33

- Chatter quality: the automatic variants are gone. The auction bots again use only the 17,721 hand-written lines, and the generated 6,000 Immersion lines and 800 conversations were removed.
- The auction/Immersion databases are cleaned of the generated rows. The hand-written conversations and the level 60 buyer lines stay.
- The installer no longer applies the generated chat catalogs.

## 1.0.32

- Auction house bots: the spoken catalog grows to 40,000 lines and gains 1,000 short conversations between two or three nearby bots (auction life, prices, loot, deaths, guilds and city gossip).
- Immersion Life: 6,000 new ambient lines for legendary residents, beggars, buyers and fishers, plus 800 three-step conversations between nearby residents.
- Immersion Life: buyer advertisements now fit the level 60 realm (55-60 greens, endgame goods) instead of level 70-80.
- Immersion Life: the database installer applies the two new chat catalogs automatically.

## 1.0.31

- Auction house bots: the setup page has a Loot filter tab with the module's built-in filter: on/off, lowest quality, food and drink, other consumables, excluded item ids and excluded name parts.
- Immersion Life: the shared guild of the legendary residents is now "AFK Realm". Existing configurations that still say "The GOATS" are moved to the new name, and an owned "The GOATS" guild is renamed instead of leaving it behind.

## 1.0.30

- Server build: module patches are applied as normalized LF text, so a Git checkout that turns a `.patch` file into CRLF no longer stops the build with "corrupt patch". The update check tests the same normalized text.
- Azeroth flying: the module's patch file is kept at LF in Git (`.gitattributes`), so a fresh checkout no longer breaks the build before the patch is applied.

## 1.0.29

- Immersion Life: the database button now starts the portable database when it is stopped, applies the module's WORLD and CHARACTERS files and leaves the database running. No manual start is needed before the first installation.

## 1.0.28

- Azeroth flying: the module now builds on the current CoA core again. `AscensionMountSpeed.h` declares `IsNoFlyArea`, so `AzerothFlying.cpp` no longer stops with C2039/C3861 during a server build.
- Azeroth flying: mounts whose spell is marked "flying areas only" (most store, achievement and holiday mounts) can now be summoned in Eastern Kingdoms and Kalimdor as well; the core's location check treats the old world as flyable while `AzerothFlying.Enable` is on.
- Immersion Life: the database installer also applies `world_city_life_quest_zones.sql`, so the quest hubs are complete on existing installations as well.
- Immersion Life: the module card no longer calls the module a local test. It names the defaults correctly: PvP Life and Fishing Life off, legendary residents on.

## 1.0.27

- Database editor: dark mode now themes the tab strip, tree, input fields, table headers, row headers and scrollbars too; no white controls with unreadable text are left.
- Immersion Life: the module is now part of AFK Realm's own modules. It brings cities and towns, questing, PvP Life, Fishing Life and legendary residents for playerbots. PvP Life and Fishing Life are off by default; the legendary residents stay on.
- Immersion Life setup page: the shared city budget, the main cities, questing, legendary residents, PvP Life and Fishing Life, plus a one-time installer for the module's database tables.
- Azeroth flying: the module now fits the CoA core with `CoA.LegacyMountFlight`. Leave that option at `0`; the module keeps the core's normal mount rules and adds Eastern Kingdoms and Kalimdor only.
- Auction house bots: a compatibility patch for the Zyth45 Playerbots 2.7 branch and the current CoA core, so Warcraft Reborn bots keep their Mystic Enchants and the server compiles.

## 1.0.25

- Game client: the long-path warning now names the real cause. `Ascension.exe` is not long-path aware, so custom textures can be missing anywhere, not only for Haranir and Esteria Vulpera. A short client path such as `C:\CoA` is the reliable fix.

## 1.0.24

- Custom races: an imported race can no longer take a race number that belongs to another race of the client. A Gnoll saved under 63 is moved to a free number, and the client patch refuses to overwrite Nightborne with it; CoA Custom's Gnoll stays 83 (its Esteria look-up number remains 63 internally).
- Game client: warns when the game folder path is long. Haranir and Esteria Vulpera load many files below the client and need a short path such as `C:\CoA`.

## 1.0.23

- Custom races: the separate “Server data” card is gone. CoA Custom and imported race packs bring their racial rows without choosing another server folder; the setup page now only has the pack folder and the module switch.

## 1.0.22

- Custom races: the separate exe and `dinput8.dll` pickers are gone. Choose the CoA Custom folder once (or let AFK Realm find the usual `Downloads\CoA-Custom\CoA-Custom`), and it takes the exe and the 64-race DLL of that pack automatically. Only the module switch remains.

## 1.0.21

- Custom races: choosing the client_root now finds `Ascension.exe` or `Ascension-b.exe` and the 64-race `dinput8.dll` of the same CoA Custom pack by itself. The separate pickers stay as a fallback for unusual folder layouts; normal users no longer have to choose three files by hand.

## 1.0.20

- Custom races: CoA Custom 1.8.3 renamed its patched game exe back to `Ascension.exe`. The separate exe picker now accepts both `Ascension.exe` and `Ascension-b.exe`, and the client patch copies the chosen file under its own name. The races setup page warns when the client-root folder has neither, and the 64-race `dinput8.dll` is still taken from `files\client` of the same pack.

## 1.0.19

- Custom races: the client-root folder can lack `Ascension-b.exe` (for example when it holds only the Esteria files). The setup page now warns about it and offers a separate picker for `Ascension-b.exe` (`CustomRaces.ClientExe`). The client patch copies that exe next to the game even when the root folder does not contain it.

## 1.0.18

- Module manager: the "Modules by AFK Realm" section no longer squeezes the AzerothCore module catalog out of the window. It now has a resizable split area with its own scrollbar; the catalog always keeps room.
- Azeroth flying: a setup page for mod-azeroth-flying with the master switch, the no-fly area list and the warning that old Azeroth was not built for flying.

## 1.0.17

- Modules by AFK Realm: **mod-azeroth-flying** is listed. It lets mounts with a flying effect fly in Eastern Kingdoms and Kalimdor when `AzerothFlying.Enable` is on (off by default). The old-world capitals and Teldrassil are a configurable no-fly list; flying into one dismounts the player. The module warns that old Azeroth was not built for flying.

## 1.0.16

- Client patch: the row limit of a module now counts only the rows the module really adds. The CoA client carries 31 class rows for Troll 8; *Modules → Game client → Install* no longer stops with "DBFilesClient\CharBaseInfo.dbc would have 31 rows for 8, more than the 30 the game takes". The stock rows stay as they are.
- Installation and server consoles: long lines wrap instead of running off the right edge. The detail log of an install/update and the two server consoles now wrap their text, so the horizontal scrollbar is gone.

## 1.0.15

- Custom races: the archive of an imported race is now built from the files that are really in its race folder, not from the cached list in race.info.json. A pack that was still being copied when the setup page first read it no longer leaves the archive with only its stamp (Grummle showed a blue cube). The stamp covers the real files, so a changed race folder rebuilds the archive.
- Custom races: the race folder importer now offers only player races, keeps races with the same name apart by their file name or side (Vulpera Esteria, Earthen Alliance/Horde), matches existing packs by source number, file and name, and finds their icons under more names. The compositor fallback for Esteria races now runs when the pack is made and chooses a donor on the same model by prefix, name and side; old compositor-only packs need *Create race packs* once more.
- Modules: the update check no longer announces an update that the engine would always skip because the module has local changes. When the local changes are exactly the upstream commit's contents, only the recorded HEAD is moved forward.

## 1.0.14

- Custom races: the importer now borrows skin, face and HD layers from a donor race in the target client when a pack has compositor-only sections (old packs or races without a donor in the source client). This makes the import robust even when packs were created before the compositor fallback was added.

## 1.0.13

- Custom races: races of the CoA client that share a name (Vulpera 19 and VulperaEsteria 74) are now listed separately in the setup page, with keys taken from their file names, so both can be chosen and configured independently.

## 1.0.12

- Custom races: generic fixes for CoA Custom's Esteria races. Race packs whose sections are compositor-only (Esteria races that paint through EsteriaAppearance.dll) now take the skin, face and HD layers of another race on the same model, so they show their own skin instead of neutral placeholders. Icons are found under more names, helmet prefixes are read from the pack's files, and races sharing a name (Vulpera 19 and VulperaEsteria 74) no longer collapse into one pack. MaleOnly detection now accepts a race that brings only one section row per style.
- Labels of the character-creation style buttons are taken from the source race's row.

## 1.0.11

- Custom races: a race of the race folder made from CoA Custom keeps CoA Custom's number when the file name of its row there matches (DrakonidHorde, DrakkinAlliance), not only when its own file name does (HighmountainTauren). The Drakonid and the Drakkin took free numbers instead of 98 and 99, so EsteriaAppearance.dll, which paints their skin, knew nothing of them and they stayed white. Race packs keep that file name (race.info.json is made anew); a race already on under another number keeps it until its number is freed

## 1.0.10

- Race packs take more of what a race needs from the other client: its helmet models and every other item part made for its prefix (Item\...\*_<prefix><M|F>.m2 / .skin / .blp, with the skins and textures the models name - without them every helmet of the race was a checkered box, at the character creation too), its display textures (TextureVariation 1-3, which texture slots of the model take: horns, eyes, a blindfold - they are written into the race's display instead of the base race's), every folder under custom\ named after the race (custom\drakonid\ for the Drakonid, wherever its model lies), the whole folder of its model where the player's client has nothing in that folder (Character\IllidariNightElf\ for example; never a folder of a stock race), and the sounds of its own voice the player's client lacks (their rows of SoundEntries.dbc and their files, so its emotes keep its voice). A race whose pack brings helmets keeps them in the game (CustomRaces.<race>.OwnHelmets). Race packs made before need *Create race packs* once more (reported on Discord)
- Custom races: a race without helmet models of its own wears those of its base race, as CoA Custom does it (its races take the helmet prefix of the closest stock race; only the Goblin has helmets of its own). AFK Realm writes CustomRaces.<race>.HelmetPrefix with the prefix of the race it leans on, and mod-custom-races gives the race that prefix in the client patch (imported races as well); the race keeps its helmets visible in the game. Before, every helmet of such a race was a checkered box, at the character creation too, and the module hid them in the game
- Custom races: the texts name CoA Custom's patched exe as it comes - Ascension.exe in CoA Custom's own packs (AFK Realm keeps the old one as Ascension.exe.afk-backup), Ascension-b.exe in some others - instead of always Ascension-b.exe

## 1.0.9

- Archives: the files of an archive AFK Realm writes (the client patch, the archives of imported races) are compressed with zlib in sectors of 4096 bytes, as the game's own archives are; a file that would not get smaller is stored whole. They were all stored whole, so the archive of a race with many textures grew past the 2 GB the game can read and the install stopped ("The archive patch-ZY24.MPQ.new would be larger than 2 GB", reported on Discord). Archives already installed stay as they are until they are built again

## 1.0.8

- Custom races: the racial rows AFK Realm writes for each race (Server\configs\modules\custom-races-racials\<race>.sql) write the line breaks of a spell text as \n. They were written as they are, so a racial whose description had a line break split its statement over two lines; mod-custom-races runs one statement per line, the database could not read the halves, and the core stops the whole worldserver on such an error - right after "mod-custom-races: ... voice(s) of their base races lent to ... race(s)" (reported on Discord). mod-custom-races now joins such lines itself and leaves out a statement it cannot complete, so files written before start as well
- Server start: when the worldserver stops while starting, the message shows the last lines of Errors.log as well. The core writes the reason of a stop of its own (a database error, an assertion) there, not into Server.log, so the message only showed the last normal line before

## 1.0.7

- Custom races: *Races of CoA Custom's game keep their own numbers (up to 127)* (CustomRaces.HighRaces). CoA Custom's EsteriaAppearance.dll knows its races only by the numbers CoA Custom gave them (Highmountain Tauren 66, Mechagnome 67, Earthen 68/69, Haranir 70/71 …, up to 103), so with AFK Realm's free numbers they had only the stock choices of looks. Switched on, a race of the client keeps its own number above 31 (ClientRace.KeepsNumber), a race of the race folder made from CoA Custom takes CoA Custom's number while it is free (checked against files\dbc\ChrRaces.dbc of the pack), and CustomRaces.<race>.Appearance tells the server which races keep a sixth byte (66, 68, 69) or a 64-bit number (70, 71) of looks. A race played under another number keeps it. Needs the CoA Custom folder (its Ascension-b.exe); the ZIP's READ ME tells the players to start Ascension-b.exe. Race archives may have three digits (patch-ZY103.MPQ)

## 1.0.6

- Client patch: CharSections.dbc and HDCharSections.dbc are written sorted by race, sex, section, variation and colour (rows and ids unchanged). The client counts the rows of a race, sex and section where they lie together; rows of one group spread over the table - imported races' HD rows taken from the nearest style, copies of a client race - made it write past what it counted, which crashes the game at its exit (found and fixed the same way in EsteriaWoW's race guide, where CoA Custom's races come from)
- Archives: an archive AFK Realm writes (the client patch, a race archive) may be 2 GB at most, not 4 GB: the game reads archive offsets as signed numbers and fails past 2 GB
- Game client ZIP: READ ME FIRST.txt says that the game folder must be writable when EsteriaAppearance.dll comes along (it keeps the looks of the races in Interface\AddOns\EsteriaAppearanceCache)

## 1.0.5

- Custom races: the racial abilities of CoA Custom's races. CoA Custom has them compiled into its server (CoaCustomRacials.h), not in a file of its pack, so they were never found. mod-custom-races now carries that table (races.json "coaCustom"); a race gets the racials CoA Custom gives its race number (a race of the client: its row; a race of the race folder: the number it had in its client). The rows of the spells come from the server data folder, else from the race pack (made anew from CoA Custom's client, it carries them) or the game client, as plain spell_dbc rows; they go into Server\configs\modules\custom-races-racials (CustomRaces.RacialsFolder). The code of the racials Spell.dbc alone cannot express is CoA Custom's own, taken over by mod-custom-races; AFK Realm writes CoA Custom's spell rows, script bindings and procs of them (mod-custom-races data\coa-custom\racials.sql) into the file of each race, the spells their code casts besides included. Where a CoA Custom folder is chosen (Files of CoA Custom next to the game), its own rows (files\sql\10_esteria_racials_*.sql) win over that copy, so a newer CoA Custom brings changed rows along by itself. A racial that still needs code is named on the race's card
- Custom races: "Files of CoA Custom next to the game" copies the game's exe as well. CoA Custom 1.8 ships its own Ascension.exe in client_root, and AFK Realm left it out because it never replaces the game itself for a module; for the folder the user chose it does now, keeping the old exe as Ascension.exe.afk-backup (it comes back with *Copy nothing*). The realm list is still never replaced (reported by Feles Noctis)
- Game client ZIP: the files of CoA Custom next to the exe (its client_root: Ascension.exe, EsteriaAppearance.dll with its .bin files, cursors) go into *Export as ZIP …* as well, next to Data\ and Interface\AddOns, so the other players unpack one ZIP into their game folder and have everything (mod-custom-races' "zip": true; a module can still keep files out with "zip": false). READ ME FIRST.txt names them, says to keep a copy of one's own Ascension.exe, and to allow the .dll files in an antivirus program
- Backups: *Restore only parts …* takes just the accounts, the characters (with the Playerbots database) or the settings from a backup and leaves the rest of the server as it is; *From another server …* does the same with the backup folder of another AFK Realm server. The realm list stays this server's; restored settings get this server's database connection and folders again; the restored databases are brought up to this server's version (dbimport and the module SQL files) afterwards, so a backup of an older server works too. The engine mode is RestoreParts (-Snapshot <folder name or full path> -Parts accounts,characters,settings) (suggested on Discord)
- World Journey page: the card *Dungeons alone* (Journey.SoloDungeon.*: on/off, health, melee and spell damage of creatures and bosses in dungeons entered alone)
- Long server folders: a new server in a folder longer than 24 characters builds through a short junction (<drive>\afk\<8 characters>) that leads to its Dependencies folder, because Boost's installer, the compiler and MSBuild fail on paths over 260 characters even with Windows' long paths switched on. A server already built at its long path keeps it. The folder may now be up to 120 characters long (was 60)
- Manastorm return pads: the CoA core spawns Manastorm's Orgrimmar Teleport Pad as gameobject 6901536, and its Basalthane raid updates delete 6901536-6901538 again, so on a fresh server manastorm_hub_return points at nothing and Manastorm does not load ("hub returns require exactly two valid rows … valid resolved rows=1", "Manastorm datastore failed to load"). After the database updates, a return pad that is missing is spawned again under a free guid with the values of Manastorm's own SQL and Manastorm is pointed at it (Comment 'AFK Realm: Manastorm return pad'). Nothing happens while the core's pads are fine; once the core brings its own again, the pads AFK Realm added are taken out (reported on Discord)
- Removing a module: what a module with "ledgers" changed in the world database while the server ran goes back before its folder is gone for good. The ledgers are remembered in afk_modules.ledgers, so a module whose folder disappeared another way has its originals put back at the next server update, too. Before, removing World Journey left the levels of items, creatures and quests as the journey had set them

## 1.0.4

- Client patches: "{height:RACE:SEX}" in a script of the patch becomes how tall the model of that race stands, in yards - its vertices in the standing pose (the box a model file carries can hold all its animations) times the scales of its display and model; imported races are measured from the race folder. mod-custom-races sizes the camera of the character creation by it, so a race much taller than its base race (the Highmountain Tauren) is no longer half out of the picture

## 1.0.3

- Server update: the module patches are taken out and put in again before every build, which gave every patched file a new time - with patched headers of the core the compiler then built nearly the whole server again, even for a change of one file. A patched file whose content is the same as at the last build now gets its old time back (Dependencies\patched-files.txt), so only what really changed is compiled

## 1.0.2

- Dark look: the group headings of lists (the sections of the server settings) are written light instead of in Windows' dark blue, lists and their column headers take the dark style of Windows, a selected row is drawn in the colours of the look, and writing in the accent colour is lighter (reported by SimpleGeekAce)

## 1.0.1

- Server update: a module that changes rows of the world database while the server runs and keeps their originals in tables of its own names them in its manifest ("ledgers"); before the database updates AFK Realm puts the originals back where the module's value is still in place, so the updates of the core see the stock rows they were written for, and the module takes its changes up again at the next start. With World Journey, CoA's new Manastorm caches (mod-manastorm-endless) stopped the update with "pool count mismatch": the journey had moved the required level of Mythic dungeon gear from 60 to its own range, and the update looks for that gear at level 60

## 1.0.0

- Light and dark look: the sun/moon button next to the language button switches between *Automatic (as Windows)*, *Light* and *Dark*. Every open window changes at once, without a restart; on *Automatic* AFK Realm follows Windows when it changes there. The choice is kept in `%APPDATA%\AFK-Realm\theme.txt`. Dialogs, lists, tables, drop-down lists and the database editor follow the look; the window title no longer says "(preview)"
- Custom races: "Files of CoA Custom next to the game" on the races page. Choose the CoA Custom folder once (the pack, its `files` folder or `files\client_root`); installing the client patch copies every file of `client_root` (Ascension-b.exe, EsteriaAppearance.dll with its .bin files, cursors) next to the game. A file of the same name that was there before is kept as .afk-backup; a file already there, the same, is left in place when it is no longer wanted; *Copy nothing* takes the copied files away and brings the backups back. They stay out of the ZIP (the players have CoA Custom's client themselves). The 64-race patch of the same pack is taken when none is chosen yet
- Client patches: "rootFolders" puts every file of a folder of the user's own next to the game's exe (with "zip": false they stay out of the ZIP for the players); "rootFiles" and "rootFolders" remember files that were there already and leave them in place
- Custom races: racial abilities of their own for races of a server pack. AFK Realm writes the rows of their spells from the pack's server data folder for mod-custom-races, which teaches them at login and takes them back when the race goes off. New races speak with the voices of their base race (mod-custom-races)
- Race packs: the importer reads the names of a client's archives from their (listfile) and its folders, finds every file a race needs wherever the client keeps it, and lists what is missing
- Game folder: the game folder is found behind the "Data" folder, a folder inside it, or a repack unpacked into a folder of its own
- Backups: the number of server backups to keep can be chosen in the backups window (1–99, 3 by default)
- GitHub token (optional) on the modules page: 5000 requests an hour instead of 60 for the module list and the update check, kept encrypted for the Windows user; an outdated token is dropped for the session instead of costing the anonymous requests
- `tools/lang.py --module` builds again (System.Security was missing for the module texts)

## 0.9.6-preview

- Setup pages: when a saved change needs the game client (new races, other classic classes, World Journey's map levels), the game client window opens right away – every time, not only once – and says the three steps: Install, restart the server, give the other players the new ZIP

## 0.9.5-preview (in progress)

- Languages: AFK Realm speaks English, German, French, Spanish, Portuguese (Brazil), Russian and Simplified Chinese. It starts in the language of Windows (English when there is none for it) and the language button at the top right of every page switches it; AFK Realm then restarts itself, running servers keep running. "Add a language …" in the same menu writes a file with every text of AFK Realm into `%APPDATA%\AFK-Realm\lang` to translate; files there (or in a `lang` folder next to the exe) are picked up at the next start and can also replace single texts of a built-in language. Chinese uses Microsoft YaHei UI
- Languages of the modules: a module can bring `lang/<code>.json` with the texts AFK Realm shows of it (names and reasons in afk-realm.json, its option descriptions, races and zone names); the four modules by AFK Realm carry all six languages, zones and dungeons with their names in the game's own language
- Messages of the engine (steps of an installation, errors, module notes) are shown in the language of the window; the log stays English, and so do announcements in the game, file names and the batch file of the map data. The READ ME in the ZIP for other players is written in the owner's language and in English
- Settings: an option described in a block of its own after another option's description (`CustomRaces.MoreRacesFile`) no longer shows both descriptions
- Setup pages: a choice whose buttons do not fit beside its label goes below it; bots page and game master tools make room for longer texts
- `tools/lang.py` lists, checks and merges the texts of AFK Realm and of a module (`--module <folder>`)
- Update check: before an update, the patches of the installed modules (in their newest version) are tried on the new CoA core and mod-playerbots; one that would not fit is named in the banner and in the question before the update

## 0.9.4-preview

- Several servers: the top of the side bar shows the server you look at (its realm's name) and opens the list of every server opened in AFK Realm, to switch between them with one click; "Add an existing server …" and "Install a new server …" are there too, and a server can be removed from the list (its folder stays). Switching away from a running server leaves it running

## 0.9.3-preview

- Custom races: after new races were made playable on the races page, AFK Realm offers to make the random bots anew, since the bots keep the races they were made with and only new bots can be of the new races

## 0.9.2-preview

- Custom races: "Create race packs from a client …" on the setup page reads the races of another client or repack (a game folder, or a folder with its patch archives such as the client folder of CoA Custom) and puts the ones you tick into the race folder: their rows, the files your own client lacks and their icon. The other client is no longer needed afterwards. Texture names of models are read in full (some were cut or padded before)
- Custom races: more than 31 races with a 64-race patch of the game client (the dinput8.dll of CoA Custom, kept in the race folder when you make race packs from it). On the setup page under "More than 31 races"; AFK Realm puts the DLL next to Ascension.exe when you install the client patch, keeps a DLL of the same name that was there as .afk-backup, takes it away again when the option is off, and adds it to the ZIP. Races above 32 do what their base race may do (core patch of mod-custom-races: races without a bit of their own use their base race's bit in race masks)
- Client patches: "rootFiles" puts a file of the user's own next to the game's exe while a setting asks for it
- Custom races: races of the race folder are sorted into the groups by looks like the others, not into a group of their own; a race of the folder leans by default on a race of the side it had in its client
- Custom races: the race folder found by itself (Downloads\AFK-Rassen) is saved, and a race whose folder is missing stops the build with a message instead of being left out unseen. Building the client patch with imported races takes seconds instead of minutes. The race columns of the character creation are further apart so their names no longer overlap
- The game archives AFK Realm reads may hold encrypted files
- No more frozen windows with large races: checking the game client, installing and the ZIP run in the background with a window that says what is going on and how far it is (each race archive file by file); the main window checks the game client in the background after a setup page or the game client window closes; the races page reads the game client and the race folder before it opens, with a progress window
- Custom races: a skin or face of a race from the race folder that has no HD row of its own (some skin colours of CoA Custom's Undead Gnome) takes the HD row of the same style in the nearest colour; before, its old texture landed askew on the HD model (eyes in the wrong place)
- Bots page: races added by a module show their names (not "Race 23") and count for their faction in Alliance : Horde
- Faster: a race of the race folder keeps a small summary beside its race.json (race.info.json), so its large race.json is read only for a build; the races of the game client and the client patch to compare with are worked out once and kept until the client, a setting or a module changes

## 0.9.1-preview

- Client patches: "setRows" changes fields of the rows of a DBC table that match (ChrRaces.dbc: a race of the client made playable for a faction); "cloneRows" can "replace" the row a copy would duplicate; "addRows" takes a "maxPerRace" limit (the character creation of the CoA client takes 30 classes per race in CharBaseInfo.dbc)
- Modules: a module that writes rows while the server runs brings SQL in data/sql/remove that takes them back; AFK Realm runs it when the module is removed, before the recorded changes are undone
- New module under "Modules by AFK Realm": mod-custom-races - the races the game client carries but no player can choose (in the CoA client: Goblin, Worgen, Pandaren, Vrykul, Naga and more, 23 in all) playable for players and bots, each leaning on a stock race of your choice for its start, quests, racial abilities and faction; with a setup page (Modules → Custom races) that reads the races from your own game client - after an update of the game too - and hands out its free race numbers; a race without helmet models of its own keeps helmets hidden, for players and bots
- Custom races from other game clients: a race folder (one folder per race with its rows in race.json and its files) is offered on the setup page next to the races of your client; a race of your client can take the looks of the race folder instead. The rows go into the client patch, the files into an archive of their own for each race (Data\patch-ZY<number>.MPQ), built once and kept while the race is on, and into the ZIP for the other players. Every race gets its icon on the race choice when the race folder has one
- Custom races: the character creation of the Ascension client no longer crashes or paints wrong textures on added races: every skin, face, hair and underwear row is usable, a face and an underwear for every skin colour, women's rows for races that only have men, the rows of a race in one block, HD rows on the ids of their plain rows, empty textures no longer drawn as the Human skin (found by ilusixn for CoA Custom)
- Client patches: "importRace", "sectionRules" and "addFile" for modules that bring races
- Client patches: "copyRows" with "idGroup" and "idKey" gives copied rows the same new ids in tables that pair by id (the HD tables of the Ascension client: HDCharSections row n is the HD version of CharSections row n)
- Client patches: an edit or a "fill" with "forEach" stands for one per word of a setting, with "{each}" replaced by the word ("{conf:KEY}" in a fill line: the value of a setting); a setting can give a text ("text": true)
- Client patches: a file or edit can depend on server settings ("when"), a number of an edit can come from a setting, "fill" takes several markers and {words} and {text}, "copyRows" copies rows by field (with new ids), and "setRows"/"copyRows" can write texts
- A copied or moved server folder (a test copy of the server, say) builds again: the build folder still named the old place and CMake refused it; it now starts afresh there. A build that fails while it is prepared no longer blames a module that was just added

## 0.9.0-preview

- New: the Bots page (side bar, under Server). How many random bots there are and how many are in the world, the players in the world, the average level and Alliance : Horde; then the bots by faction, class (with the names the game shows for CoA's classes), race, level band and zone (the fifteen zones with the most bots, the rest together). It counts the bots in the world or all bots, reads the database in the background and refreshes every 30 seconds while the page is open

## 0.8.4-preview

- Client patches: "fillRows" fills the empty rows of a DBC table from a sibling row (CharStartOutfit.dbc: an outfit that only shows armour takes the items of the same class and sex of another race of the same faction)
- Client patches: "cloneRows" copies rows within a DBC table with some bytes changed and a new id (for tables with byte fields such as CharStartOutfit.dbc); "addRows" takes a "maxRows" limit and stops with an error instead of building a table the game cannot hold, and keeps only the first of rows a table holds twice
- mod-classic-classes: the character creation no longer crashes. The CoA client holds CharBaseInfo.dbc in a list of about 300 rows; the module now keeps it at 300 (the Death Knight and the Hero, who cannot be created next to the classic classes, make room) and gives the Orc Druid the start outfit the client lacks. The new pairs wore a showcase of high level armour in the character creation and started without gear; they now wear and get the start outfit of their class

## 0.8.3-preview

- Client patches: "dropRows" reads the fields of a DBC table in the width the table stores them in (CharBaseInfo.dbc of the CoA client has a byte per field); before, it read four bytes and failed on such a table. mod-classic-classes needs it: the character creation of the client crashed with all 32 classes for a race, so the module takes out the Death Knight's rows

## 0.8.2-preview

- Client patches: a module can add rows to a DBC table of the client ("addRows": every combination of the value lists in "cross", one list per field; rows the table has are skipped, the field width of the table is kept). mod-classic-classes uses it to let every race choose every classic class in the character creation (CharBaseInfo.dbc)

## 0.8.1-preview

- Update check: whether the CoA core, Playerbots, a module or AFK Realm has something new is asked of Git (git ls-remote), which GitHub does not limit. Before, the check used only the GitHub API, which answers 60 questions an hour without signing in; after many starts it stayed silent and no update was shown. The API now only adds how many changes there are; when it refuses, the banner says "new version" and from when GitHub counts again. All modules are checked, not only the first ten
- A newer AFK Realm found while GitHub refuses opens its release page instead of updating in place
- The update notes sit under the server buttons now, as wide as the window, and the bar grows with them; before, they stood right of the status and ran out of the window. The server note names the parts with news ("CoA core, Playerbots and 3 more"); the whole list with the number of changes is in its tooltip and in the question before the update
- An update check that answered before the window was ready was lost; it now waits for the window

## 0.8.0-preview

- New module under "Modules by AFK Realm": mod-classic-classes - the classic classes (Warrior to Druid, without the Death Knight) next to the classes of CoA, for players and the random bots, played the way CoA plays Ascension's Warcraft Reborn classes; with a setup page (Modules → Classic classes) for which classes can be created
- New: client patches. A module can change files of the game client in its afk-realm.json ("client": {"patch": ...}): files of its own, lines added to text files of the client, rows taken out of DBC tables. AFK Realm builds one archive, Data\patch-Y.MPQ, from the player's own game client (so it never hands out files of the game), builds it anew when the client, a module or a setting it reads has changed, takes it out with its module and puts it into the ZIP for other players with a note on the client version it fits
- New: a module can ask for new random bots ("bots": {"reset": true}); AFK Realm then offers once, after the module came, to reset the random bots
- "Game client add-ons" is now "Game client" and also lists the client patch; after a setting on a setup page changed, the window opens by itself when the client patch has to be built again
- The module check no longer takes Lua files under a module's client/ folder for Eluna scripts, and no longer warns about client files a module made for AFK Realm brings itself
- World Journey setup: the Extra hard text names only the values coa.conf holds; the manual describes CoA's creature multipliers without fixing their values

## 0.7.3-preview

- World Journey setup, Difficulty: an "Extra hard" switch next to the presets. It turns CoA's own creature multipliers on (CoA.CreatureScaling.Enable in coa.conf, since October 2026) on top of the chosen level - open world creatures 2.5x health and 2x damage against players and pets, dungeons 2.5x health and 1.5x damage, with the values read from coa.conf. World Journey switches them off by default; "Reset to defaults" does too
- Setup pages can write options of a second config file and save them together with the module's

## 0.7.2-preview

- World Journey setup: the switch "Every character plays the scaled world" now says what it does with the question at character creation (it still appears, but "off" no longer counts) instead of pointing to the Destiny Weaver

## 0.7.1-preview

- Fix: the module check said a module needs Eluna when it only brings an add-on for the game client (World Journey); Lua files next to an add-on's .toc no longer count as Eluna scripts

## 0.7.0-preview

- New look: the server management is now a window with a side bar (Server, Settings, Modules, Game master, Accounts, Database, Maintenance) instead of one long page; the state of the database, login and game world and the Start/Stop/Restart buttons stay at the top on every page
- New look everywhere: rounded buttons, switches, sliders and cards in AFK Realm's colours, every window with the same header, lists and tables with flat headers, the installation steps on a white sheet, flat progress bars
- New: setup pages for the modules by AFK Realm (Modules → World Journey / Auction house bots), shown only when the module is installed. Sliders, switches and choices instead of numbers in a list; they write the module's own .conf file, so editing the file by hand keeps working
- World Journey setup: where each part of the world begins (with a picture of the journey from 1 to 60), the endgame, every zone and dungeon with its level on the journey and the option to move one by hand, the level window with a preview, difficulty presets and multipliers by rank, also for one part of the world, and what follows the journey
- Auction house bots setup: who trades, trips and pace, what is sold and for how much, buying, crafting, deals by chat and chatter, and the Trading Post
- Fix: AFK Realm closed right after starting when a module had a new add-on for the game client waiting
- New module under "Modules by AFK Realm": mod-world-journey - the old world, Outland and Northrend as one journey from 1 to 60, for the classes of CoA
- New: game client add-ons (Server management → Game client add-ons). A module can bring an add-on for the game client in its afk-realm.json ("client"); AFK Realm asks once for the game folder, copies the add-on into Interface\AddOns, clears the client's cache when the module asks for it, updates the add-on when the module changes and takes it out when the module is removed
- After a module brought, changed or lost an add-on, the game client window opens by itself once; the management page says when the game is not up to date
- "Export as ZIP …" packs the add-ons for other players, with a note on where to unpack them and which folder to delete
- Nothing is copied while the game or its launcher runs from the chosen folder
- The module check shows when a module brings a client add-on
- Server settings: section titles keep "the" in lower case ("The Shape of the Journey")

## 0.6.6-preview

- New: scheduled restart (Server management → Scheduled restart). The server can be restarted on its own after it has run for a number of hours, every day at a set time, or when the worldserver uses more than a set amount of memory
- Players are told in the game beforehand (at the chosen number of minutes, then at five and at one minute); then the server is stopped cleanly and started again, as with "Restart server"
- The management page shows how long the worldserver has been running, how much memory it uses and when the next restart is due; an announced restart can be postponed by an hour
- Every scheduled restart is written to logs\scheduled-restart.log
- The restart is done by AFK Realm itself, so it only happens while AFK Realm is open; nothing is handed to the server that would shut it down with nobody there to start it again

## 0.6.5-preview

- New: database editor (Server management → Database editor): browse the server's databases and tables, filter rows with a WHERE condition, edit cells, add and delete rows (written only on "Save changes", in one transaction), and a SQL tab that runs any statements and shows the results
- Database editor: "Import SQL file …" runs a file after saying what it does (tables replaced, created, rows deleted or written); the database is only asked for when the file does not name it. "Export …" writes the ticked tables or whole databases (structure and rows) to one SQL file
- Database editor: "Undo last change …" takes back the last save in the Table tab (the old rows are restored), the last statements of the SQL tab or the last import (the tables they name are copied beforehand to Backups\\undo; newly created tables are removed); the last ten changes are kept
- Database editor: every change while the worldserver is running (save, SQL, import, undo) first warns and offers to stop the server; "Yes" stops it cleanly and then carries out the change
- Server management: new button "Restart server" (clean stop of world- and authserver, then start; the database keeps running)
- The editor is read-only until "Allow changes" is ticked; that shows a warning and offers to back up the whole server first ("Back up the server first …" does it at any time)
- Manual: new chapter "Database editor", including when a change shows in the game (restart or reload, client cache, characters that are online)

## 0.6.4-preview

- Game master tools: choosing a character shows its quest log, with how far each objective is ("Large Candle 3/8"); "Quest log" and "Refresh" read it fresh from the running server
- "Quests near the character" is now "New quests nearby" and lists only quests the character does not have in its log yet

## 0.6.3-preview

- Fix: "Reset random bots" reported "The worldserver started normally instead of deleting the bots. Nothing was deleted." on fast PCs although the bots had been deleted: the worldserver finished loading before it shut itself down

## 0.6.2-preview

- Module manager: new section "Modules by AFK Realm" at the top of the list, with modules made for this server
- First module of that kind: mod-playerbots-auctions – the bots use the auction house like players (sell, buy, bid, craft, gather)
- Modules can bring changes for the CoA core or Playerbots and settings for other config files (file afk-realm.json in the module). AFK Realm applies the patches to the fresh source with every build, leaves one out when it no longer fits or is no longer needed, and takes patches and settings back when the module is removed
- Fix: every update and every module change compiled the whole server again (20 to 30 minutes), because the build folder was thrown away each time; now only what changed is compiled
- Fix: in the server settings, "Save changes" stayed grey after typing a new value until the field was left; a change now counts while typing
- The update notice at the top of the server management now also tells when an installed module has new changes (before, only "Check for updates and install" looked at modules)

## 0.6.1-preview

- Game master tools: "Change name" lets the player choose a new character name at the next login

## 0.6.0-preview

- AFK Realm updates itself: a click on the "new version" banner downloads the release from GitHub, checks it, replaces the program and restarts it; a running server keeps running

## 0.5.0-preview

- Server name: a new installation asks for the name players see in the realm list; "Server name" in the server management renames the server later
- A database error without a message from MySQL no longer shows an empty error window

## 0.4.1-preview

- Fix: game master actions failed with "character does not exist" for characters with a first and last name (CoA allows a space in names)
- The character list in the game master window is wider, so long names are shown in full

## 0.4.0-preview

- Game master tools: connection to the running server (SOAP, this PC only, own administrator account)
- Quest helper: find quests by NPC name, quest title or id, or list the open quests around a character; give, complete, reward, remove and check them with one click, for offline characters too
- Player actions: unstuck, revive, kick, set level, send gold and mail, customize appearance, change race or change faction at the next login, server-wide announcement
- Server console in the window for every other GM command, with the server's answer
- Authserver and worldserver run without console windows; "Open server consoles" shows both in one window, with a command line for the worldserver (the classic windows can be switched back on)
- User guide (docs/MANUAL.md) that explains every window
- Fix: the build stopped at "Prepare the build (CMake)" with "the version field is not 4 integer components" on PCs with more than one Visual Studio 2022 installation

## 0.3.0-preview

- Module manager: the AzerothCore module catalog with search and filters; tick to install, untick to remove; a check of each module before installing (database changes, settings, core patches, client files, Eluna, age) and its README in the window; modules by Git address
- Module installs and removals back up the server and rebuild it; a module that does not compile is taken out again and the server stays unchanged
- Database changes of modules are recorded (schema `afk_modules`, part of every backup) and undone when the module is removed; rows changed later are kept and reported
- Restoring a backup also brings the module folders back to the state of the backup
- Playerbots versions listed in the catalog are shown as included, since AFK Realm always builds the CoA version

## 0.2.0-preview

- Automatic server backup before every update, manual backups, one-click rollback (newest 3 kept)
- Player account management: list real player accounts with their characters, delete accounts, set new passwords, change access levels
- Account transfer between servers via `.afkaccount` files (export and import with renumbered ids)
- Update notice for newer server code and newer AFK Realm releases
- Settings: shared descriptions show only the option's own default; 0/1 variants are shown as a choice
- Neutral wording instead of fixed time estimates
- Fix: the build stopped with "Git was NOT FOUND" when Git was installed but not on PATH

## 0.1.0-preview

- First public preview: guided installation, automatic build tools, newest CoA core and Playerbots, portable MySQL, CoA world data, databases prepared before the first start
- Map data and CoA client DBC extraction from the game client
- Server management: start/stop, accounts, play over VPN or LAN
- Settings editor for the worldserver, Playerbots and all module configs
- One-click random bot reset
- Update and repair functions
