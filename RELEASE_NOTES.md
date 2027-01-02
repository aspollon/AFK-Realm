# AFK Realm 1.3.133

- **The game's cache really goes.** *Play* in AFK Realm now empties the game's `Cache` folder before the start, as AFK Client does. AFK Client deletes it file by file, so that a single locked file no longer keeps the whole folder, and tells you if something stayed. Players need the new AFK Client: build the launcher package again.
- **The client (AFK64), now really included.** The client announced with 1.3.131 was missing in the download. It fixes a crash while textures load (often when entering the world inside a house), lets lamps and fires light the houses by day, too, and no longer paints a character green when a texture is missing.
- **Hearth & Home.** The doormats of the Blood Elf houses and the two treehouses lie in front of their doors.
- **Parked Mounts.** If you cannot get off high in the air, your mount no longer disappears under you.
- Update the modules, rebuild the server, then update the client files.

# AFK Realm 1.3.132

- **Bots live in Outland and Northrend again.** With World Journey both continents belong to the journey up to level 60, but newer versions of Playerbots keep random bots off them unless a setting allows it. World Journey now turns that setting on by itself (`AiPlayerbot.CoaLive.FarMaps.Allow`).
- **Bots keep the custom races.** The setting `CoACustomRaces.BotsEnable` is now on by default, and an interrupted CoA Custom install no longer resets your race settings. If it is 0 on your server now, switch it on once.
- **Everember and Hearthcraft.** Dungeons no longer fill the whole box with embers, `.everember reset confirm` covers invented dishes too, and made things no longer show a question mark.
- **Personal Journey.** Dungeon tasks only choose bosses who are there on every visit.
- Update the modules and rebuild the server.

# AFK Realm 1.3.131

- **A compiler crash no longer ends the build.** Visual C++ sometimes breaks down by itself ("internal compiler error" C1001, D8040), mostly when memory is short. AFK Realm now builds again with one project at a time. If a build fails all the same, the old server goes on running, so new add-ons can meet an old server: then rebuild first.
- **Hearth & Home.** *Expand* works on realms where it costs nothing, *Travel* comes back by itself when the wait is over, and a plot without a house uses the plot's waiting time instead of the camp's. Messages of the house editor are shown in full.
- **Seamless Sea.** The crossing between the Eastern Kingdoms and Kalimdor is half as long (about 24,000 yards, due west from Stormwind). `SeamlessSea.ShortCrossing = 0` brings the long way back.
- **The client (AFK64).** In the houses lamps and fires light the rooms by day, too; a crash while textures load is fixed; a missing texture no longer paints a character bright green.
- Update the modules, rebuild the server, then build the client pack again.

# AFK Realm 1.3.130

- **Hearthcraft: cooking without the mini-game.** Lay one to four things into the pot, press *Prepare*, and watch them simmer until the dish is done. Dishes you invent are now common, uncommon, rare, epic or, once in a blue moon, legendary; the quality is found out once and stays with the recipe. A new mixture can burn at the first try, what you know never fails. Anything one can eat or drink is an ingredient, and a single one is enough. Cooking opens this window straight away, and one click leads back to the ordinary one.
- **Everember.** What you wear can be dragged straight into the reliquary, and the places show which of them have to be filled.
- **Hearth & Home.** You can remove any room, not only the newest. The Front Door mat of the Westfall barns and the Grimtide Manse lies at the door, where one can reach it. A plot grows as far as the land around it is free, and says what is in the way.
- **Fits today's CoA core.** The core changed its Reaper and Runemaster code on 1 January. Without the new versions of Subclass and Custom Races, Subclass would be left out of the next build and second forms would not be saved. Update both before you rebuild.
- All of this comes with the modules: update them all, rebuild the server, then build the client pack again. The add-ons and the server belong together, so players need the new pack.
- German is complete again, Freeborn and Seamless Sea included.

# AFK Realm 1.3.129

- **New module: Hearthcraft.** Cook by hand, over your own fire: keep the heat with the bellows, drop each ingredient in when its ring closes, stir, and take the pot off in time. A dish turns out burnt, simple, fine or masterful, and the better it is, the more it does. It works with every recipe from the trainers, for 1 to 20 portions at once, and with a language model you can invent dishes nobody ever cooked; they go into your cookbook. The first round explains itself. The ordinary cooking window stays. Tick it under *Modules*, rebuild, then build the client pack again.

# AFK Realm 1.3.128

- **One bag for all minimap buttons.** The new *Addon Satchel* collects the minimap buttons of your add-ons in one small bag. Click it to open, Alt-click a button to keep it on the map, `/satchel off` puts everything back. Tick it under *Add-ons by AFK Realm* for your own game, for your players, or both; players get it with the next client pack.

# AFK Realm 1.3.127

- **New module: Everember.** Items that never existed before. Slain foes sometimes leave a veiled relic, and every character has the *Everember Reliquary* (the new button on the minimap): lay in two to four things, and a language model decides what they become, from a sad little ring to a staff with a wolf at its side. What you find goes into a recipe tree, and the same things make the same item for everyone on your server. It needs the Ollama chat module with a working language model. Tick it under *Modules*, rebuild, then build the client pack again.

# AFK Realm 1.3.126

- **The Living Inn.** With Hearthbound UI your characters now spend the evening in the Goldshire inn on the character select: they walk in, sit down, drink and stand together. Look around with the right mouse button, move with W A S D, and click *Inn* above *AddOns* to choose who is there. The inn is by Zachary Kaiser (Kalibros, Esteria). To hand it to your players, build the client pack again; they need Hearthbound UI switched on.

# AFK Realm 1.3.125

- **NPC voices of the right people and sex again.** The client pack could hand out an old voice add-on, and then every NPC spoke with a male voice. AFK Realm now keeps the voices as new as the game client. Build the client pack again after the update.

# AFK Realm 1.3.124

- **Worgen and Dracthyr on a second PC.** The client ZIP left out the file that gives both races their second form, so a game folder filled from it had no form to choose at the character creation, and Two Forms and Visage did nothing. Make the ZIP again and unpack it over the game, or copy `Data\Retail\RetailRaces.csv` from the server PC's game folder.

# AFK Realm 1.3.123

- **Racials that did nothing.** Dreamtalon: Call of the Pack summons its hatchlings and Dream Chase ends when a fight starts. Quillboar: Bristling Retaliation strikes back. Savage Bite (Gnoll, Venthyr) bleeds again. Update mod-custom-races and rebuild the server as well; the rest happens by itself at the next server start.

# AFK Realm 1.3.122

- **Murloc racials.** The Alliance Murloc gets its racials again at the next server start.

# AFK Realm 1.3.121

- **Murloc Alliance is back.** On some servers the Alliance Murloc had turned into a male-only "Troglodyte" without racials. AFK Realm repairs this by itself at the next server start.

# AFK Realm 1.3.120

- **Custom racials are back.** On some servers the custom races only had the racials of their base race (Dreamtalon with Night Elf racials, Dracthyr with Human ones, no Visage). AFK Realm now writes the missing racials by itself the next time it starts the server. If writing them fails, the reason is in the log and in the help zip.

# AFK Realm 1.3.119

- **New module: Parked Mounts.** Your mount now behaves like a real horse: using it calls it to your side, a click puts you in the saddle, and when you get off it waits right there. No getting off high in the air, and you can name your mount with `.mount name`. Dungeons, battlegrounds, combat and bots are left as they were. Tick it under *Modules* and rebuild.

# AFK Realm 1.3.118

- **Spoken Players voices for your players, wherever your server runs.** The AFK Client now has *Settings › Spoken Players voices › Install*: it installs sahnetee's voicepack on the player's own PC. The Voices page only offers its own button when AFK Realm runs on the Windows PC you play on (on Linux it points players to the AFK Client).

# AFK Realm 1.3.117

- **Much better voices for chat, NPCs and journey texts.** Under *Game client › Voices* there is now a button *Install Spoken Players voicepack*: it fetches sahnetee's free voicepack from his site and starts its setup (choose your game and races there). With it every people speaks with its own voice, custom races included, every NPC keeps a voice of its own, and famous characters such as Brann, Thrall or the Lich King sound like themselves. Then press *Install* on the Voices page to get voices release 0.7.28.

# AFK Realm 1.3.116

- **Dreamtalon and other CoA Custom 2.0.8 changes now show with Seamless Sea installed.** Its ship data covered parts of the newer client data; AFK Realm now lays the ship rows over the current tables. Run *Install updates*, then update the game through the AFK Client.

# AFK Realm 1.3.115

- **AFK Client clears the game's Cache on every start.** Before, it did so only after an update, so changes made on the server in between (modules, database tweaks) could still show old values.
- **Russian and Chinese:** the Immersion Life description and the loot filter texts showed only question marks. Fixed.

# AFK Realm 1.3.114

- **The server builds again with mod-aoe-loot.** Its update of 23 December was made for plain AzerothCore and stopped the CoA build; AFK Realm now fixes it on the fly while building. Just run *Install updates* again.

# AFK Realm 1.3.113

- **New module: Seamless Sea.** Buy a ship from a shipwright and sail from continent to continent without a loading screen: hulls from rowboat to Zandalari destroyer, cargo, salvage from wrecks, pirates, cannons, and a deck you can walk and furnish. Made by Kalibros for Esteria and brought to CoA with his permission. Install it under Manage › Modules › Modules by AFK Realm; AFK Realm then downloads its sea maps (about 850 MB) into your game, and your next player pack carries them to your players. Needs the AFK64 client (update the voices).

# AFK Realm 1.3.112

- **Set up Freeborn:** the new module gets its own page under Manage › Modules: who may join which side, the starting standing with every people, how long a new character may still choose its way, and bots of any people on either side.

# AFK Realm 1.3.111

- **New module: Freeborn.** Every people in one list, then your way: Alliance, Horde or **Freeborn** - at war with no one, welcome everywhere, quests of both sides - and any starting area. Bots of every people on either side too. Install it under Manage › Modules › Modules by AFK Realm; it brings a new character creation (needs the AFK64 client, which AFK Realm installs).
- **New game client:** update the voices (Living Voices 0.7.25) for the newest AFK64.exe, then build the player pack again.

# AFK Realm 1.3.110

- **CoA Custom install:** AFK Realm finds the package even one or two folders deeper, and tells you straight away if you picked the player ZIP instead of the CoA Custom release.
- **Ollama chat:** the playerbots' own AI chat (CoA Mind) is switched off when the Ollama chat module is installed, so bots no longer answer twice.

# AFK Realm 1.3.109

- **CoA Custom 2.0.8:** the new Dreamtalon (a sabretooth raptor of the Emerald Dream, Alliance, male only) is playable with its racials, and the fixes of the release (chat for the Forgotten and the Twins, the Beginner's Book in Deathknell, Resilient Constitution for the vanilla classes) come along.

# AFK Realm 1.3.108

- The server build no longer stops at the racial patch after the CoA core update of 21 December.

# AFK Realm 1.3.107

- **The world remembers you.** With the newest Ollama chat module, guards, merchants and farmers answer when you target them and speak; they know what you did, word of your deeds travels from village to land, and bots pass the rumours on. Set it up on the new *Memory & townsfolk* tab of the Ollama chat page.
- **Reputation from Personal Journey tasks**, as with the game's own quests.
- **An endless saga with choices** in Personal Journey: acts planned ahead, local errands between, a climax and a choice with consequences after every act.
- **World events**: raids on villages with their leaders, champions, captives, lost travellers, feasts and world bosses - public, in everyone's quest log and on the map.

# AFK Realm 1.3.106

- **New module: Personal Journey.** Quests written just for your character by a language model: one long story, journeys across the world, rewards for your class, heirlooms and an Adventurer's Journal written as a diary or a novel. Install it under Manage › Modules › Manage modules; it brings the Ollama chat along. Best with a free Google AI Studio key (Ollama chat page › Get a free Google key …).
- **All languages complete again:** German, French, Spanish, Brazilian Portuguese, Russian and Simplified Chinese now cover every text of the window, including the newer pages (Hearth & Home, Ollama chat, bots dashboard, presets, update schedule).

# AFK Realm 1.3.105

- **Free language model for the Ollama chat and the Personal Journey quests:** Manage › Modules › Ollama chat › Connection has two new buttons. **Get a free Google key …** opens Google AI Studio; paste the key, press **Use Google AI Studio** and save: the models and their fallbacks are filled in for you. Your own Ollama can be added as the last fallback.

# AFK Realm 1.3.104

- **Hearthbound UI** comes with its own loading screens: 60 camp scenes, a different set for each continent. Like the rest of Hearthbound it is optional and switched on per player in the AFK Client.
- **Ollama chat:** *Check the connection* now works for online services too (Google AI Studio, OpenRouter, Anthropic). Before, it always reported 404 for them.

# AFK Realm 1.3.103

- **Fix:** CoA Custom setup no longer stops with "The CoA package file is incomplete after the copy: …RetailRaces.csv". That file belongs to AFK64.exe, which installs its own version right after the package copy.

# AFK Realm 1.3.102

- **Hearth & Home setup page:** prices, sizes, travel times and the house interior with sliders instead of the .conf. Manage › Modules › **Set up Hearth & Home …**
- **Add-ons by AFK Realm:** a new card under Modules for extras that only touch the game client. You decide whether your players are offered each one; they switch it on themselves in the AFK Client (off by default). Build the player pack again so your players get the new launcher.

# AFK Realm 1.3.101

- **Race icons too big, Hide Races not working, subclass races missing in the character creation?** Fixed: an old race selector could get back into the client patch. Update AFK Realm, then build the player pack again.

# AFK Realm 1.3.100

- **Players' game cache is now cleared after server updates**, so new item, creature and quest values show up without deleting the `Cache` folder by hand. Update AFK Realm, then build the player pack again so your players get the new launcher.

# AFK Realm 1.3.99

- **Housing assets and missing retail decor:** the CoA64 release now carries `RetailPrefetch.txt`, and AFK Realm copies it plus the client's `RetailRaces.csv` into the game folder even when the exe is already current. The exe caches the housing models in the background on first start. Also fixed in that CoA64 build: a missing LOD skin no longer turns decor into an error cube, and a failed CDN fetch no longer hides an asset for 12 hours.

# AFK Realm 1.3.98

- **Map data fails with "The CoA DBC tables could not be extracted" and "[WinError 6] The handle is invalid"?** Fixed. Afterwards the worldserver stopped at start with "Failed to find map files for starting areas". Update AFK Realm, then run **Create map data** again.

# AFK Realm 1.3.97

- **Repair graphics now also removes the flickering HD pack shaders.** Server owners: Game client → **Repair graphics**, then build the player pack again. Players get the fixed HD files through the launcher.

# AFK Realm 1.3.96

- **HD pack flicker fixed for real:** the pack's own shaders caused it, so AFK now leaves them out (textures, models and fonts stay). Server owners: Game client → HD pack → **Install / apply** once, then build the player pack again; players get two updated HD files through the launcher. If you want the shaders back anyway, there's a switch for it.

# AFK Realm 1.3.95

- **HD pack flickering in colours with Lumenveil or LuxVelum?** Hopefully fixed: AFK now translates every version of the HD pack's shaders, not just one. On the first game start after the update it translates once more (a minute or two). Rebuild the client pack so your players get the new launcher, and tell us on Discord whether it's gone.

# AFK Realm 1.3.94

- **New: Database → Quick tweaks.** Small, tested changes with one click, each with a description and a Reset button that brings back the original values: just one [SERVER] in announcements, your own greeting after login, and bigger item stacks (potions, food, reagents, cloth, herbs, ore …). Tell us on Discord which little things you'd like added!

# AFK Realm 1.3.93

- **Authserver won't start after the CoA update ("HWID.Secret is missing")?** Fixed: AFK Realm switches the new HWID bans off when no secret is set. Just start the server again.

# AFK Realm 1.3.92

- **White Ethereal?** CoA Custom 2.0.7 got a late fix part (Client 23). AFK Realm now notices such parts and offers the update; after it, rebuild the client pack so your players get it too.

# AFK Realm 1.3.91

- **AFK Client clears the game's cache after updates**, so no old item or quest data hangs around. Rebuild the client pack once so your players get the new launcher.

# AFK Realm 1.3.90

- **Repair graphics.** Flickering, black or red textures after an update? Game client > Repair graphics fetches the newest client exe, translates the Vulkan shaders again on your PC and clears the game's cache.

# AFK Realm 1.3.89

- **Keep module add-ons from your players.** Under Game client > Add-ons for your players you can now untick add-ons that modules bring, such as GM or developer tools. They stay in your own game; players no longer get them with the client pack, the AFK Client or the CoA player ZIP.

# AFK Realm 1.3.88

- **New module: Hearth & Home.** Pitch a camp anywhere in the open world, furnish it, rest by the fire and travel home. Install it under Modules > Modules by AFK Realm; its add-on comes into your game by itself. The first step towards player housing.

# AFK Realm 1.3.87

- **New:** CoA Custom 2.0.7: the Tortollan, Satyr and Quillboar get their start areas, the Harpy can fly with her new Take Wing, and the Murloc keeps its new armor-wearing model. Update mod-custom-races too, it brings the new racials.

# AFK Realm 1.3.86

- **Fix:** downloading or updating CoA Custom could stop with "(429) Too Many Requests". AFK now asks GitHub for fewer, larger pieces, and if GitHub still says "slow down", it waits and carries on by itself.

# AFK Realm 1.3.85

- **New: "Only check for updates"** (Maintenance > Updates). Looks for new versions of everything (AFK Realm, server code, the game client and its program, CoA Custom, modules) without installing anything, and shows a list of what it found.

# AFK Realm 1.3.84

- **Fix:** after a server update the worldserver could stop with `Duplicate entry '12101022' for key 'creature.PRIMARY'`: a new CoA update wanted spawn numbers that CoA Custom's content already used. AFK now moves those spawns aside before the update runs. Just click "Try again", nothing needs to be restored.
- The CoA links now point to the new community site, https://conquestofazerothcore.to/ (it needs a free account).

# AFK Realm 1.3.83

- **Fix:** AFK could save a file `Patches\mod-playerbots\...-hand-changes.patch` although you changed nothing, and it then took the features of mod-playerbots-auctions, World Journey and Ollama Chat out of mod-playerbots in every build. AFK no longer saves such a file, and one already saved is set aside on the next build.

# AFK Realm 1.3.82

- **Fix:** glowing eyes (elves and others) and some effects showed as bright squares on Vulkan. The shaders are translated once more on the next start (a minute or two).
- Update Living Voices on the Voices page as well (0.6.9): it fixes the fog over the whole screen with Lumenveil and the other visual packs, brings back the realm's custom skies under Azeroth Remastered and adds the CoA Custom 2.0.4 client fixes.

# AFK Realm 1.3.81

- **Azeroth Remastered on Mado's engine:** with Visuals 3 the game now has AMD FSR 3.1 with frame generation and NVIDIA DLSS (Video options, Upscaling). AFK downloads Mado's Azeroth Remastered package for you; Living Azeroth, LuxVelum and Lumenveil stay. Update Living Voices (0.6.7, the new exe) on the Voices page, then build your player pack / launcher pack again.
- **Fix:** at night, models and trees could turn completely red, blue, magenta, green or black depending on the camera angle, and fonts were red and pixelated. The Vulkan shaders are translated once more on every PC to fix it (a minute or two on the first start).

# AFK Realm 1.3.80

- **Fix:** the player pack could carry the wrong Vulkan shaders when something had overwritten them in your own game folder, and AFK did not notice. AFK now checks the whole shader set and puts the right one back by itself, the next time you build the player pack or update the exe.
- **Fix:** players on Azeroth Remastered could still get torn, stretched models through the launcher, while copying the Living Voices files by hand worked. AFK Client now translates the Vulkan shaders on each player's PC for their own game files, once (the first time it downloads Python and glslang, a minute or two) and again whenever the game files change, e.g. when a player switches the HD pack on. Build your player pack / launcher pack again after updating: that repairs your shaders and gives your players the new AFK Client.

# AFK Realm 1.3.79

- **AFK Client:** changed your own `dxvk.conf` or swapped in another DXVK build? The launcher now asks whether to keep your version instead of overwriting it, and only asks again when the server ships a new version of that file. Repair still restores everything.

# AFK Realm 1.3.78

- **CoA Custom 2.0.3:** the new Snagtooth race starts in Dun Morogh like the Gnome, the Sureki at the Night Elf start. Update mod-custom-races too, it brings the Snagtooth racials.

# AFK Realm 1.3.77

1.3.76 did not build; this is the same release, now complete.


- **Fix:** with the Ultra-HD pack, ground and buildings could flicker red, green and blue or turn black. AFK now translates the game's own shaders for Vulkan (Lumenveil, LuxVelum, Azeroth Remastered), once, automatically: the HD pack's and any newer patch's. The first time it downloads Python and glslang once. Already installed the pack? Open the HD page and click Install once, then build your player pack again.

# AFK Realm 1.3.75

- Groundwork for the Death Knight test of mod-classic-classes: module client patches can now switch single flags in the game data. Nothing changes for your server until a module uses it.

# AFK Realm 1.3.74

- **New:** the SquidBots Manager add-on (Zyth's bot add-on with the World panel for invasions, gold rushes, guild orders and bot artisans) now comes with every CoA server and is kept at its newest version. Open Modules › Game client and choose Install; create the player ZIP / launcher pack again so your players get it too.
- **Fix:** the Nemesis module failed on CoA servers because its base SQL file ran after its updates. AFK now puts it first by itself; just update the server.

# AFK Realm 1.3.73

- **Fix:** after a new player ZIP or launcher pack, Azeroth Remastered could show torn, stretched models on the players' PCs: the pack carried CoA Custom's shaders instead of AFK64's. Create the player ZIP / launcher pack once more after this update; players then get the right shaders with their next launcher update.

# AFK Realm 1.3.72

- **Fix:** after installing CoA Custom 2.0.2, AFK still showed "2.0.1 installed" and kept the update notice up. It now goes by the release you downloaded. The notice goes away after this update; run the CoA Custom install again only if it is still there.

# AFK Realm 1.3.71

- **Fix:** the CoA Custom install on Linux could still stop on a read-only file or folder in the game folder; AFK now makes those writable in that step too.

# AFK Realm 1.3.70

- **Fix:** installing CoA Custom stopped on Linux with "Access to the path … is denied" for a read-only file in the game folder. AFK now makes such files writable itself; if a file belongs to another user, the message tells you the one command that fixes it.

# AFK Realm 1.3.69

- **Fix:** on some Linux systems the database stopped itself while the worldserver started ("Binary logging not possible"), so the worldserver closed too. The database no longer keeps the binary log it never needed; AFK switches it off by itself on the next start and frees the space the old log files took.

# AFK Realm 1.3.68

- **Fix for Windows:** building the server stopped at the very end with "modules-playerbots.lib cannot be opened" since the Playerbots update of 14 November. Fixed – update AFK Realm and build the server again.

# AFK Realm 1.3.67

- **Fix for CoA Custom 2.0.2:** AFK put a few older files of the package over the newer ones (a game patch, CoACustomRace.exe and the subclass addon). Click the CoA Custom update once more; it only downloads the files that were wrong.

# AFK Realm 1.3.66

- **Modules:** new button **Reset to the GitHub version** in a module's details. If you edited a module's files, it stopped taking updates; the button puts it back like a fresh download (your edits are kept as a git stash). Build the server once afterwards.
- **Game client download:** the CoA team changed their download server and it no longer gives the client to other programs. AFK now tells you so and links the official CoA launcher: install it, let it download the game, then choose that game folder in AFK.
- **Fix:** installing or updating CoA Custom stopped with "The CoA package file is incomplete after the copy: …forever_data…". Fixed – just run CoA Custom > Install / update again.

# AFK Realm 1.3.65

- **You hear about new game client versions now:** when there is a newer AFK64.exe (like today's with the Azeroth Remastered water fix and Living Azeroth), the server page shows a notice. One click installs it into your game folder – close the game first.

# AFK Realm 1.3.64

- **Easier first installation:** the wizard asks for your game client right away (or downloads the CoA client for you) and checks that it is the right one for the server. CoA Custom and the modules by AFK Realm (or the AFK Realm preset) can be chosen before installing and are built in with the server in one go. After the build, AFK Realm installs CoA Custom and creates the map data from your client by itself. If the installation fails, "Try again" goes through these questions once more.
- **Voices and the HD pack can be chosen in the installation wizard too:** AFK Realm installs them into your game client after the build (for the HD pack, download its ZIP into Downloads while the server builds; the wizard links to it).
- **A CoA server no longer accepts a wrong game client** for its map data.
- **CoA Custom 2.0.1:** Fading Island's own map data now goes into the server too, so its NPCs and players stand on the ground. Install 2.0.1 under CoA Custom to get the Hardluck NPCs.
- **HD pack:** just download it into your Downloads folder; AFK Realm finds the ZIP (also when Google Drive splits it into several parts) and unpacks it itself when you install.
- **Graphics:** the HD choice is now called by its real name, Azeroth Remastered (it was "Forever").
- **New game client (AFK64.exe):** Azeroth Remastered's water finally looks right (clear shores, depth, reflections), and its fog, shadows and ambient occlusion measure distances correctly. New: **Living Azeroth** – trees and bushes sway in the wind, wind per zone, denser grass, snow that lies on the ground; set it up under Video options > *Living Azeroth*. Lumenveil's fog and sky colours are fixed. AFK Realm installs the new exe and its data when you install or update the voices.
- **Get help, improved:** a short form (what did you do, what went wrong) goes straight into the help ZIP, with an automatic check of the setup. Every error now points to it. Please send that ZIP on Discord instead of screenshots.

# AFK Realm 1.3.63

- **Fix:** installing CoA Custom stopped with "The CoA package file is incomplete after the copy" for a file in VulkanShaders. That came from 1.3.62 putting the new exe's own Vulkan shaders in place; the install goes through again.

# AFK Realm 1.3.62

- **New AFK64.exe with Forever (Azeroth Remastered):** the game's own Video options now have a Graphics dropdown under Graphics: Standard, Lumenveil, LuxVelum or Forever. Forever is the full HD look on Vulkan and needs a strong graphics card; the choice applies after a restart. The custom races now look right on Vulkan too. AFK Realm brings the new exe and its Vulkan shaders with the CoA Custom install, the HD pack page and the voices; rebuild the player client pack afterwards (Client build) so your players get it as well.
- **AFK Client:** Forever can be chosen under the graphics effect.

# AFK Realm 1.3.61

- **Add-ons for your players:** add-ons whose names start with "!" (such as !BugGrabber, which BugSack needs) are listed and handed out now. The add-ons of the CoA Custom package are in the list too, marked "CoA Custom brings it": they go out unless you untick them. Rebuild the player client pack afterwards (Client build).

# AFK Realm 1.3.60

- **The Ollama page's "Answers at once" now sets what really runs:** the slider wrote `MaxConcurrentQueries`, but the module's worker pool uses `WorkerThreads`, so a default of four workers could send four 2B requests at once. The slider now sets `WorkerThreads`; use 1 for a model on the CPU, so the prompt cache stays warm.

# AFK Realm 1.3.59

- **A recreated Ollama config gets the module's values back:** after an install or update recreated `mod_ollama_chat.conf`, the page's settings were gone and the module ran with several answers at once. AFK Realm now applies a module's recommended values when a config file is newly created, and whenever an option still has the template's default. For Ollama chat that means one answer at a time and the longer timeout, so a slow 2B model no longer loses questions in a queue.
- **Bots keep their actions out of the say chat:** with the updated mod-ollama-chat-coa, second-person narration after the quoted words becomes an emote, speech tags such as "you say" are dropped, and a full queue of ambient chatter makes room for a direct question. Update the modules.

# AFK Realm 1.3.58

- **The Ollama chat page matches the module:** the module no longer keeps long-term memories, relationships, bonds or a mood towards each player, so their switches and the "Thinking and remembering" card are gone. Recent conversation and the Auctions/Immersion voice are together in a new "Conversation" card.
- **Bots keep their actions out of the say chat:** everything a bot does goes out as an emote (/em); only the words it says are spoken. Update the modules to get the new mod-ollama-chat-coa.

# AFK Realm 1.3.57

- **The Forgotten of CoA Custom 2.0 can be created:** like the Goblin in 1.3.56, the server had no start data for it. Update AFK Realm and restart the server.
- **Murloc Alliance can be created again** on servers where an old race entry from an earlier client took its number (the server log said "Id is 30, which another race has"). Update the modules (mod-custom-races) and restart.

# AFK Realm 1.3.56

- **The Horde Goblin can be created:** the game offered it, but the server had no start data for it and answered "Error creating character" for every class. AFK Realm now switches it on like every CoA Custom race. Update AFK Realm and restart the server; no reinstall needed.

# AFK Realm 1.3.55

- **CoA Custom 2.0 setup no longer fails on XvidDecoder.dll:** the AFK64 step replaced the package's small XvidDecoder.dll with the voices release's larger copy, and the setup's final size check then stopped with "The CoA package file is incomplete after the copy: ...\XvidDecoder.dll". An existing XvidDecoder.dll is now kept, and a game folder that already has AFK64.exe is no longer checked against the package's copy. The 2.0 package is fine — update to 1.3.55 and run **Install / update** again; no new download is needed.

# AFK Realm 1.3.54

- **Lumenveil's in-game keys stay on:** CoA Custom 2.0's client files bring a CoAVolFog.ini with Overlay=0, and the CoA setup copied it over your settings. That switches the settings window and all its keys off: Ctrl+F7 (settings), Ctrl+F12 (on/off), Ctrl+F3/F4/F5/F6 and the other Lumenveil shortcuts. The setup now keeps an existing CoAVolFog.ini; a fresh folder gets the package file with Overlay=1; an older install that still has the package's own file gets its overlay switched back on. The AFK Client repairs it after an update and whenever Lumenveil is chosen, and player packs carry the owner's CoAVolFog.ini.

# AFK Realm 1.3.53

- **Choose the graphics effect:** the HD pack page and the AFK Client launcher now have a choice "Off / Lumenveil / LuxVelum" instead of the LuxVelum switch. Before, switching LuxVelum on did nothing, because the game only loads what Visuals.txt says. "Off" is the plain game, for weak computers.
- **Gilgoblins get all their racials:** they only got Brineborn Cascade, and Current Rider, Brine Mending and Brineborn Cascade did nothing without CoA Custom's own server. Update the modules (mod-custom-races brings the three scripts), then rebuild.
- **Fading Island: dying there sends you to the island's spirit healer** instead of a capital (with the updated mod-custom-races).
- **CoA Custom's world content runs once:** a reinstall no longer imports the large mount and pet files again; a changed file in a new package runs again. The manastorm cache file is left out, because the CoA core already has it and the copy could undo newer values.

# AFK Realm 1.3.52

- **The AFK Client launcher starts AFK64.exe:** it looked only for CoA64.exe, so even a freshly installed AFK client started the old package exe. AFK64.exe now wins, then CoACustomRace.exe (CoA Custom 2.0), then CoA64.exe and the plain clients. "The game is already running" recognises AFK64 too.
- **Client build carries the AFK client, Lumenveil and Visuals.txt:** both the player ZIP and the AFK Client manifest now include AFK64.exe, Lumenveil64.dll and Visuals.txt. The client build fetches the newest voices release when the owner's game folder does not have them yet; an offline build keeps what is already there.
- **The choice survives launcher updates:** the AFK Client never replaces an existing Visuals.txt, exactly like the installer. A fresh install gets Lumenveil (1); 0 stays the plain game and 2 stays LuxVelum.
- **Every install path installs AFK64.exe:** CoA Custom setup, the HD pack page and Voices now put AFK64.exe next to an existing CoA64.exe instead of keeping only the old exe. Lumenveil64.dll and Visuals.txt travel with it.

# AFK Realm 1.3.51

- **Lumenveil is the standard client effect:** the voices release now carries AFK64.exe for CoA Custom 2.0, Lumenveil64.dll and a commented Visuals.txt (0 = default graphics, 1 = Lumenveil, 2 = LuxVelum). Every AFK install (client download, HD page and Voices) puts the AFK exe, the engine DLL and the choice in place; an existing player choice is kept.
- **Linux builds survive system header updates:** clang no longer stops at "stdint.h has been modified since the precompiled header was built". Linux configures without precompiled headers, and the stale-PCH retry also updates the existing cache.

# AFK Realm 1.3.50

- **Windows build with many modules fixed:** "modules.lib: fatal error LNK1248: image size exceeds maximum allowable size" no longer stops the build. AFK Realm splits the modules into several libraries. The first build after the update compiles the modules again.
- **CoA Custom needs no GitHub key any more:** the CoA Custom repository is public now, so the download works for everyone.

# AFK Realm 1.3.49

- **New CoA Custom races get their racials:** the races added in CoA Custom 1.9.9 (Dreadlord, Titan, Sureki, Wretched, Fungarian, Sporeling, Stormforged, Mo'arg, Nerubian, Lich, Mogu, Lost One, Thin Human, Two-Headed Ogre) had none. Update the modules as well (mod-custom-races brings the spells), then rebuild.
- **Racials of the base race stay on the action bars:** with mod-custom-races updated, a custom race no longer loses and relearns its base race's racials (War Stomp on a Highmountain Tauren, for example) at every login.

# AFK Realm 1.3.48

- **"401 Unauthorized" on the HD pack or Voices page fixed:** an old or mistyped GitHub token on the modules page stopped AFK from fetching the newest CoA64.exe. AFK now simply fetches without it. (To clear the old token: Modules > GitHub token, empty it.)

# AFK Realm 1.3.47

- **Command line:** `AFK-Realm --no-window cli start` now starts the server. Before, a switch in front of `cli` opened only the web page in the background. (`AFK-Realm cli start` always worked.)
- **Start the server together with the web page:** `AFK-Realm --no-window --listen 0.0.0.0 --password <password> --start` runs the web interface for other computers and starts the game server right away, for example from Windows' task scheduler or a Linux service.

# AFK Realm 1.3.46

- **Linux: clang really used again.** On Ubuntu 26.04 clang could not link (it looked in a GCC folder without the C++ library), so every build quietly used the slower g++. AFK now shows clang the right folder. The next build starts once from scratch, after that it is fast.

# AFK Realm 1.3.45

- **Faster builds on Linux again:** since 1.3.35 the server was compiled with g++ instead of the much faster clang. clang is used again wherever it works. The next update builds once from scratch, after that it is quick again.

# AFK Realm 1.3.44

- **HD pack for your players, by choice:** after "HD pack …" in your own game, build the client launcher again. Your players then find "HD pack" and "LuxVelum" in the AFK Client's settings, both off. Whoever wants them switches them on and the launcher downloads them; nobody gets the 8.8 GB unasked. Players need the new AFK Client from your server page for the switches.

# AFK Realm 1.3.43

- **HD pack:** Game client > HD pack … puts fueryin's Ultra-HD graphics pack into your CoA Custom game without breaking the custom races, and lets you switch every part off again (HD world, LuxVelum fog/light/water, effects, sounds, add-ons), for example on a weak laptop. Download and unpack the pack first; the page finds it in Downloads.
- **Always the newest game exe:** Voices, HD pack and the CoA Custom setup all install the same, newest CoA64.exe. It runs fine whether you use voices, LuxVelum or the HD pack or not.
- **Dance music for every race:** the pack's dance music add-on now plays for CoA Custom races too (the song of the race they come from).

# AFK Realm 1.3.42

- **Voices: the right CoA64.exe.** The CoA64.exe that came with the voices until now lacked twelve races of CoA Custom 1.9.9 (Titan, Lich, Mogu, Dreadlord ...: no textures). "Install" on the Voices page now puts the corrected one in place, also over the old one.

# AFK Realm 1.3.41

- **Ollama chat page:** new switches for the newest options of mod-ollama-chat-coa: "Only bots in a group with a real player", the processor cores the model may use, and the roleplay sheets (on, read in chat, write ahead, language) plus the Companion Voice labels. No more editing the config by hand.

# AFK Realm 1.3.40

- **Voices for everyone:** the Voices page now brings the CoA64.exe that loads plugins itself (your own exe is kept as a backup). Anyone with AFK Realm and CoA Custom gets quest voice-over and chat read aloud with one click: Game client > Voices … > Install.

# AFK Realm 1.3.39

- **Fix: the AFK Client launcher now brings CoA Custom.** "Build client launcher and manifest" (and the client pack on the registration page) left out the client files of the CoA Custom package: players got the module add-ons and the AFK patch, but not the CoA Custom MPQs, so the game showed no custom races. On a CoA server the pack now carries the package's client MPQs, root files, DXVK and add-ons, the same as the player ZIP.

# AFK Realm 1.3.38

- **Voices for CoA64** (Game client > Voices …): quest givers speak their quest texts (Living Voices), and party chat, whispers, say and yell of players, bots and NPCs are read aloud in a voice that fits each race (Companion Voice), both by Crono141. Needs a CoA64.exe that loads plugins (your own build). Volume, speed and channels are set on the page.
- **Players get it too:** the player ZIP and the AFK Client launcher carry your CoA64.exe, the voice plugin and the voices from your game folder.
- A CoA Custom install keeps your own CoA64.exe instead of putting the official one back.

# AFK Realm 1.3.37

- **Linux:** when you close the window, AFK Realm can keep running in the background (registration page, remote access). A desktop notification now says so. To end it: right-click AFK Realm in the application menu and choose "Quit AFK Realm", or use the new power button at the bottom left of the window.

# AFK Realm 1.3.36

- **Linux fix:** replacing the copy of AFK Realm in the server folder (which the menu entry starts) no longer breaks one that is still running.

# AFK Realm 1.3.35

- **Linux fix:** the build uses g++ first, so a fresh Ubuntu no longer stops at "-lstdc++ not found".
- **Fix:** the menu entry (desktop shortcut on Windows) kept starting the old AFK Realm after you downloaded a new one. A newer version now replaces it by itself.

# AFK Realm 1.3.34

- **Linux fix:** on a fresh Ubuntu the build could stop with "-lstdc++ not found". AFK Realm now checks which compiler really works and uses it, or tells you the one command that fixes it.
- **Fix:** a fresh server build could stop at the racial patch with the current CoA core.
- **CoA Custom 1.9.9:** the Titan's Aegis of the Keepers and the Qiraji's Swarm Flight work.

# AFK Realm 1.3.33

- **Server settings:** the window is bigger, the divider between list and description can be dragged, and long values (like the Ollama prompts) are shown and edited in full, wrapped, instead of cut off.
- **World Journey** (module update): the portals to the Blasted Lands in the capitals open at the level Outland starts on the journey instead of 58.

# AFK Realm 1.3.32

- **New files you added to the server's source code are kept** when the server is updated or built again: they go into your hand-changes patch with your other changes instead of being deleted.
- **Fix:** an update could stop with "mod-dungeon-clear is at ... instead of ." on servers set up before Dungeon Clear was downloaded on its own.

# AFK Realm 1.3.31

- **Ollama chat:** settings for the new memory of the bots - they recall what matters, reflect on what they went through, have goals of their own and tell each other about you. Optional: an embedding model (nomic-embed-text) so they remember by meaning.

# AFK Realm 1.3.30

- **Ollama chat:** a new setting for how long a bot stays with you while you talk to it, instead of walking off mid-sentence.

# AFK Realm 1.3.29

- **Module updates bring their new recommended settings along.** Until now a module's recommended setting was set once at install; a better value in a later version of the module only reached new servers. Now it is taken over too, unless you changed the option yourself.
- **Ollama chat page:** bots that speak to you on their own, chatter in the General and Trade channels on or off, how many exchanges a bot remembers, the bots' knowledge of the world, bonds and romance, Auctions and Immersion speaking through the model, and the prompt length.

# AFK Realm 1.3.28

- **Ollama chat has its own setup page** under *Modules & races*: the connection to Ollama with a connection check that lists your models, how often bots talk on their own and to each other, and roleplay, memory and relationships.

# AFK Realm 1.3.27

- **Immersion works without the extra click.** Its database tables used to be installed only by the button on its setup page; without them the module spawned no city, fishing, legendary or PvP bots. AFK Realm now puts them in by itself when the server starts.

# AFK Realm 1.3.26

- **New, experimental: mod-ollama-chat-coa** under *Modules by AFK Realm* - bots whose chat comes from a language model (Ollama on your PC): they answer you, chat with each other, remember and form opinions. It needs Ollama installed and running; see the module's README.

# AFK Realm 1.3.25

- **More robust fix for "detected dubious ownership"** (servers on exFAT/FAT32, USB or network drives): AFK Realm's own portable Git now also trusts the server folders in its own settings.

# AFK Realm 1.3.24

- The update texts under *Maintenance* name your server's own core: CoA core and Playerbots, AzerothCore and Playerbots, or EsteriaWoW and its game client.

# AFK Realm 1.3.23

- **Fix: servers on some drives could not be updated or built.** On drives that do not record who owns a file (exFAT and FAT32, many USB and network drives) – or in a server folder made under another Windows account – Git stopped at "Downloading the server source code" with "detected dubious ownership" and exit code 128. AFK Realm now tells Git that its own folders are safe; nothing in your Git settings is changed.

# AFK Realm 1.3.22

- **EsteriaWoW uses its AFKRealm branch**, the state its author keeps for AFK Realm. Run an update once to move your server there.
- **The EsteriaWoW game client is built too.** With every update that brings new client code, AFK Realm builds `WowClient64.exe` from wowdecomp (with its fixes for crashes and freezes of the custom races), puts it into your game folder and into the client pack for your players. The first build of the client takes a while. If it fails, the server update still finishes and your game keeps its program.

# AFK Realm 1.3.21

- **The module list uses the whole window again.** *Modules by AFK Realm*, *Recommended by AFK Realm* and the *AzerothCore module catalog* are now tabs, each with the full height; the search looks through all of them.
- **Recommended modules** have a tab of their own, starting with Dev Menu by ilusixn (an in-game world editor for game masters).

# AFK Realm 1.3.20

- **Build again without an update.** Under *Maintenance* there is now *Build again*: it builds the server from the versions it has, without updating anything.
- **Your own changes to the source code survive.** Put `.patch` files into the new `Patches` folder of the server (*Open the Patches folder*), and they go into every build. Changes you make by hand in `Dependencies\Source` are saved there as a patch automatically before the next build, instead of being overwritten. If an update no longer fits one of your patches, the build stops, tells you which one, and your server stays as it was.
- **Dev Menu by ilusixn** is in the module list: an in-game world editor for game masters (`/dev`). Its add-on is handed out with the other add-ons.

# AFK Realm 1.3.19

- **EsteriaWoW:** the tables of EsteriaWoW's housing are set up. The module keeps its SQL where the server's updater does not look, so the worldserver stopped on startup when it looked for them.

# AFK Realm 1.3.18

- **Each server remembers its own game client.** AFK Realm remembered one game folder for all servers, so the EsteriaWoW server was given the tables of the CoA client and its worldserver stopped. Now Conquest of Azeroth, EsteriaWoW and AzerothCore each keep their own client folder, and "Create map data" refuses a client that does not belong to the server.

# AFK Realm 1.3.17

- **EsteriaWoW:** the worldserver no longer stops while loading its data. AFK Realm had taken all game tables from the EsteriaWoW client, including some in a format the server cannot read; now it takes only the seven tables with EsteriaWoW's races, looks and spells, as EsteriaWoW's own setup does. Run "Create map data" once more with "Only refresh the DBC tables" ticked - that takes about a minute.

# AFK Realm 1.3.16

- **EsteriaWoW:** the server can be started - AFK Realm took EsteriaWoW's map data for incomplete because it counted the DBC tables like for CoA, and asked for "CoA DBC tables". The map data window speaks of the right client now.

# AFK Realm 1.3.15

- **Important fix: server updates of Conquest of Azeroth servers work again.** Since 1.3.1, every update, rebuild and new installation of a CoA (and AzerothCore) server stopped at "Downloading the server source code" with "The property 'Count' cannot be found on this object". Your server was not changed by it: the backup was made and nothing was built. Update AFK Realm and run the server update again.

# AFK Realm 1.3.14

- **EsteriaWoW:** two character tables the EsteriaWoW server needs (for the retail looks and body shapes of characters) are created by AFK Realm - the EsteriaWoW repository has no SQL for them, so a new server could not start its character database.

# AFK Realm 1.3.13

- **EsteriaWoW:** the database updates of EsteriaWoW are applied in the order they were written - two naming styles mixed in its update files made a newer update come before the older one it builds on.

# AFK Realm 1.3.12

- **"Repair" uses AFK Realm's fixes too.** Setting up the database and configuration again without compiling now also brings in AFK Realm's corrections to the server's files, so the EsteriaWoW database fix of 1.3.11 works from "Repair" as well.

# AFK Realm 1.3.11

- **EsteriaWoW:** the database of a new server is set up completely - one module's tables were created only after its updates, which stopped the setup.

# AFK Realm 1.3.10

- **EsteriaWoW:** the worldserver links - a small file EsteriaWoW keeps out of its repository (the empty loader for custom scripts) is added by AFK Realm.

# AFK Realm 1.3.9

- **EsteriaWoW:** the modules are now built in four parts, each well below the 4 GB Visual Studio allows for one file. (The way 1.3.7 tried did not get around the limit with Visual Studio.)

# AFK Realm 1.3.8

- **EsteriaWoW:** the build preparation (CMake) accepts the new way the modules are built.

# AFK Realm 1.3.7

- **EsteriaWoW builds further:** with all its modules, the module part of the server became larger than Windows' build tools allow for one library file (4 GB). AFK Realm now builds it in a way that has no such limit.

# AFK Realm 1.3.6

- **EsteriaWoW builds further:** an old copy of a module that EsteriaWoW replaced long ago (mod-attunement-plus; the current one is part of mod-custom-server) is left out of the build, as it no longer fits the core.

# AFK Realm 1.3.5

- **AzerothCore comes with Playerbots and Dungeon Clear** again, kept up to date with every update like on Conquest of Azeroth; the DungeonClear add-on is installed into the game and handed out to players by itself. Players who do not want bots switch them off in the bot settings.

# AFK Realm 1.3.4

- **EsteriaWoW compiles on Windows.** Two places of the EsteriaWoW code used names Windows reserves for itself, so Visual Studio stopped with hundreds of errors. AFK Realm now fixes them in the downloaded code before it builds, and leaves the fix out by itself once EsteriaWoW changes those places.

# AFK Realm 1.3.3

- **Add-ons of modules on every server.** A module with an add-on in its folder now gets it into your game and to your players on Conquest of Azeroth servers too, not only on AzerothCore and EsteriaWoW - also when the module was not made for AFK Realm.

# AFK Realm 1.3.2

## Add-ons for your players

- **Hand out your own add-ons.** Game client > "Add-ons for your players …" lists the add-ons in your game; the ones you tick go to your players with the client pack and the AFK Client, which keeps them up to date - on every kind of server.
- **Add-ons of modules are found by themselves.** On AzerothCore and EsteriaWoW, a module that carries an add-on in its folder gets it into your game and to your players, even when the module was not made for AFK Realm.

# AFK Realm 1.3.1

## EsteriaWoW

- **A third server: EsteriaWoW.** Choose it when you set up a new server (under "Custom"). AFK Realm downloads only what the server is built from (about 2.5 GB of the 7 GB project), builds it natively - no Docker - and sets it up with the settings the EsteriaWoW realm runs with: its races, the third faction, Eluna, Playerbots, Dungeon Clear and its other modules.
- **Map data from the EsteriaWoW client:** "Create map data" takes the race, look and spell tables straight from the client's patch archives, so the server knows the same races as the game.
- The EsteriaWoW game client is not downloaded by AFK Realm yet; point AFK Realm at the client you have.

## AzerothCore

- **AzerothCore is now the plain core,** exactly as published: no Playerbots, no Dungeon Clear, no other module. Modules from the catalog can be added later.
- **Getting a client:** the Game client window, the registration page and the AFK Client send players to ChromieCraft's clean 3.3.5a client.

**Experimental:** EsteriaWoW and AzerothCore are new in AFK Realm and have had little testing. Please report what does not work.

# AFK Realm 1.3.0

## Conquest of Azeroth or AzerothCore

- **Choose your server.** When you set up a new server, AFK Realm now asks which one: **Conquest of Azeroth**, as before, or the stock **AzerothCore** (WotLK 3.3.5a) with Playerbots. Both are built from source and managed the same way: start and stop, updates, update schedule, backups, accounts, bots, modules, game master tools, map data.
- **AzerothCore** uses the core and Playerbots of the mod-playerbots project and Dungeon Clear, and needs a normal 3.3.5a game client (build 12340). The modules by AFK Realm (World Journey, the auction house bots, classic classes, custom races …) are made for CoA, so they are not offered there; everything from the AzerothCore module catalog is.
- Your existing server stays a Conquest of Azeroth server; nothing changes for it.
- **Experimental:** the AzerothCore build is new and has had little testing. Please report what does not work.
