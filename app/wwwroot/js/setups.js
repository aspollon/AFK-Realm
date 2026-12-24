// The setup pages of classic classes, Azeroth flying, the auction house bots and Immersion Life.
import { h, T, F, C, meta, post } from './core.js';
import { secondary, confirm, runProgress, alert } from './ui.js';
import { setupPage } from './setupkit.js';

// ---------------------------------------------------------------- classic classes

export function classicSetup() {
  return setupPage({
    file: 'modules/mod_classic_classes.conf', title: T('Classic classes'), subtitle: T('mod-classic-classes  ·  modules\\mod_classic_classes.conf'),
    icon: 'gamemaster', masterKey: 'ClassicClasses.Enable', masterText: T('Classic classes on'),
    build(p) {
      p.tab(T('Classes'));
      const classes = p.card(T('Which classic classes can be played'), T('Next to the classes of Conquest of Azeroth, in the way Ascension\'s Warcraft Reborn realms played them: their Reborn spells, trainers, talents and summons. The random bots are created in the same classes.'), 'gamemaster');
      p.flags(classes, 'ClassicClasses.Classes', [1, 2, 3, 4, 5, 7, 8, 9, 11],
        [T('Warrior'), T('Paladin'), T('Hunter'), T('Rogue'), T('Priest'), T('Shaman'), T('Mage'), T('Warlock'), T('Druid')], 3, ' ');
      classes.add(p.small(T('The Death Knight is left out: his spells begin at level 55, so he would skip almost the whole world.')));
      const after = p.card(T('After a change'), null, 'client');
      after.add(p.small(F('The class choice of the game shows the classes of the client patch. After a change, open Modules › Game client and choose Install: {0} builds the patch anew. The other players need the new ZIP. Bots already made keep their class; Maintenance › Reset random bots makes them anew.', meta.product)));
    }
  });
}

// ---------------------------------------------------------------- Azeroth flying

export function flyingSetup() {
  return setupPage({
    file: 'modules/mod_azeroth_flying.conf', title: T('Azeroth flying'), subtitle: T('mod-azeroth-flying  ·  modules\\mod_azeroth_flying.conf'),
    icon: 'journey', masterKey: 'AzerothFlying.Enable', masterText: T('Flying in old Azeroth on'),
    build(p) {
      p.tab(T('Old Azeroth'));
      const fly = p.card(T('Flying mounts'), T('Mounts with a flying effect may fly in Eastern Kingdoms and Kalimdor. Outland, Northrend, battlegrounds and instances keep their normal rules.'), 'journey');
      p.text(fly, 'AzerothFlying.NoFlyAreas', T('No-fly areas'), T('Area or zone ids separated by commas. Entering one of them while flying dismounts the player. Empty: no no-fly list.'));
      p.note(T('Azeroth was not built for flying: expect clipping, stuck spots, skipped quest paths, unintended shortcuts and PvP advantages. Use it at your own risk.'));
    }
  });
}

// ---------------------------------------------------------------- Freeborn

export function freebornSetup() {
  const P = 'Freeborn.';
  const Standing = v => {
    const n = Math.trunc(v);
    const word = n >= 42000 ? T('Exalted') : n >= 21000 ? T('Revered') : n >= 9000 ? T('Honored') : n >= 3000 ? T('Friendly')
      : n >= 0 ? T('Neutral') : n >= -3000 ? T('Unfriendly') : n >= -6000 ? T('Hostile') : T('Hated');
    return word + ' (' + n + ')';
  };
  return setupPage({
    file: 'modules/mod_freeborn.conf', title: T('Freeborn'), subtitle: T('mod-freeborn  ·  modules\\mod_freeborn.conf'),
    icon: 'accounts', masterKey: P + 'Enable', masterText: T('Ways of one\'s own on'),
    build(p) {
      p.tab(T('The ways'));
      const ways = p.card(T('Who may go where'), T('At creation every character picks its way: Alliance, Horde, Freeborn (at war with no one) or Freeborn cast out (every people hostile). Switched off, every character follows its race\'s side again; chosen ways stay stored.'), 'accounts');
      p.toggle(ways, P + 'RacesForAll', T('Any race may join either side'), T('An Alliance tauren, a Horde human. Off: only Freeborn are free in their race.'));
      p.slider(ways, P + 'ClaimMinutes', T('A new character may still choose for'), 5, 240, 5, v => F('{0} min', Math.trunc(v)), T('Played time at level 1. The creation screen sends the choice at the first login.'));
      const standing = p.card(T('Standing at the start'), T('How the peoples greet a new character. Below Neutral, vendors and quest givers turn away.'), 'globe');
      p.slider(standing, P + 'FreebornStanding', T('A Freeborn with every people'), 0, 9000, 500, Standing);
      p.slider(standing, P + 'HomeStanding', T('At home, for one who joined the other side'), 0, 9000, 500, Standing);
      p.slider(standing, P + 'OutcastStanding', T('A cast out Freeborn with every people'), -6000, 0, 500, Standing, T('Hostile: guards attack on sight.'));
      p.tab(T('Bots'));
      const bots = p.card(T('Bots of every people'), T('New random bots may be of any race on either side, custom races included. Bots made before keep their side.'), 'accounts');
      p.toggle(bots, P + 'BotsAnySide', T('Bots of any race on either side'));
      p.note(T('After a change, restart the server. Races that crash a client stay out through mod-playerbots\' own race filter.'));
    }
  });
}

// ---------------------------------------------------------------- auction house bots

export function auctionSetup() {
  const P = 'PlayerbotsAuctions.';
  const q = s => C('quality', s);
  const Qualities = [q('Poor'), q('Common'), q('Uncommon'), q('Rare'), q('Epic'), q('Legendary')];
  const Minutes = v => v >= 120 && v % 60 === 0 ? F('{0} h', v / 60) : F('{0} min', Math.trunc(v));
  const Times = v => '×' + String(Math.round(v * 100) / 100);
  const Percent = v => Math.trunc(v) + ' %';
  const Plain = v => String(Math.trunc(v));
  const yd = v => F('{0} yd', Math.trunc(v));
  return setupPage({
    file: 'modules/mod_playerbots_auctions.conf', title: T('Auction house bots'), subtitle: T('mod-playerbots-auctions  ·  modules\\mod_playerbots_auctions.conf'),
    icon: 'auction', masterKey: P + 'Enable', masterText: T('Auction house bots on'),
    build(p) {
      p.tab(T('The bots'));
      const who = p.card(T('Who trades'), T('Every bot has a character of its own that never changes: whether it collects or tidies up, haggles or pays, crafts for profit or for skill. These settings set the frame.'), 'accounts');
      p.slider(who, P + 'MinBotLevel', T('Lowest level of trading bots'), 1, 80, 1);
      p.slider(who, P + 'Character.AvoidersPercent', T('Bots that never use the auction house'), 0, 100, 1, Percent, T('They sell everything to a vendor, as many players do.'));
      const trips = p.card(T('Trips to the auction house'), T('Like a player, a bot decides for itself when it is time to go: when its bags fill up or it has collected enough to sell. Out in the world it takes its hearthstone to a capital, walks to the auctioneers and later returns.'), 'globe');
      p.toggle(trips, P + 'CityTrip.Enable', T('Bots set out for the auction house on their own'));
      p.pair(trips, P + 'CityTrip.ItemsMin', P + 'CityTrip.ItemsMax', T('Things to sell before setting out'), 1, 30, 1, Plain, T('Tidy bots go with few, collectors with many.'));
      p.pair(trips, P + 'CityTrip.CooldownMinutesMin', P + 'CityTrip.CooldownMinutesMax', T('Time between two trips'), 10, 600, 10, Minutes);
      p.pair(trips, P + 'VisitCooldownMinutesMin', P + 'VisitCooldownMinutesMax', T('Time between visits in town'), 5, 240, 5, Minutes);
      p.slider(trips, P + 'AuctioneerRange', T('Distance to the auctioneer'), 5, 100, 1, yd);
      const pace = p.card(T('Pace'), T('How often the module looks at the bots and how many of them do their business each time; keeps the load even with thousands of bots.'), 'server');
      p.slider(pace, P + 'IntervalSeconds', T('Look at the bots every'), 5, 300, 5, v => F('{0} s', Math.trunc(v)));
      p.slider(pace, P + 'BotsPerCycle', T('Bots per look'), 1, 100, 1, Plain);
      p.toggle(pace, P + 'DailyRhythm', T('Busier in the evening and at the weekend than at night'));
      const memory = p.card(T('Memory and mail'), null, 'database');
      p.toggle(memory, P + 'SaveMemory', T('Bots remember prices over a restart'), T('What things sold for and what came back unsold is kept in two small tables of the characters database.'));
      p.toggle(memory, P + 'PauseAuctionsWhileOffline', T('Auctions pause while the server is off'), T('On a server that only runs for an evening, the auctions would otherwise be gone by the next one.'));
      p.toggle(memory, P + 'CollectAuctionMail', T('Bots empty their auction mail'));
      p.toggle(memory, P + 'Debug', T('Write what the bots do to the server log (for testing)'));

      p.tab(T('Selling'));
      const what = p.card(T('What is sold'), T('A bot only sells what it does not need itself and what is not soulbound. Items that bind when picked up and quest items are never sold.'), 'auction');
      p.choice(what, P + 'Sell.MinQuality.Equipment', T('Weapons and armor from'), ['0', '1', '2', '3', '4'], Qualities.slice(0, 5));
      p.choice(what, P + 'Sell.MinQuality.Other', T('Everything else from'), ['0', '1', '2', '3', '4'], Qualities.slice(0, 5));
      p.choice(what, P + 'Sell.MaxQuality', T('Up to'), ['2', '3', '4', '5'], Qualities.slice(2));
      const classes = p.card(T('Kinds of items'), T('What may go into the auction house. Projectiles are left out: bots are handed their ammunition.'), 'modules');
      p.flags(classes, P + 'Sell.ItemClasses', [0, 1, 2, 3, 4, 5, 7, 9, 11, 12, 13, 15, 16],
        [T('Consumables'), T('Bags'), T('Weapons'), T('Gems'), T('Armor'), T('Reagents'), T('Trade goods'), T('Recipes'), T('Quivers'), T('Quest items (tradable)'), T('Keys'), T('Pets, mounts, misc.'), T('Glyphs')]);
      const how = p.card(T('How'), null, 'settings');
      p.toggle(how, P + 'Sell.ChargeDeposit', T('Bots pay the deposit like players'));
      p.toggle(how, P + 'Sell.KeepFromVendor', T('Bots keep what is worth an auction from the vendor'));
      p.toggle(how, P + 'Sell.JunkToVendor', T('Bots sell their junk to a vendor nearby'));
      p.slider(how, P + 'Sell.MinAuctionValueSilver', T('Smallest auction worth creating'), 0, 100, 1, v => F('{0} silver', Math.trunc(v)));
      p.slider(how, P + 'Sell.MaxAuctionsPerHouse', T('Auctions per auction house at most'), 1000, 50000, 1000, Plain);
      const never = p.card(T('Never sold'), null, 'maintenance');
      p.text(never, P + 'Sell.ExcludedItemIDs', T('Item ids'), T('Separated by commas.'));
      p.text(never, P + 'Sell.ExcludedNameParts', T('Names containing'), T('Parts of names separated by commas; keeps test and technical items out.'));

      p.tab(T('Loot filter'));
      const filter = p.card(T('What bots pick up'), T('Random bots leave behind what they do not need, so their bags stay free for the auction house. Quest items, items of a quest the bot is doing and the always-loot list are never filtered. Bots of real players are left alone.'), 'maintenance');
      p.toggle(filter, P + 'LootFilter.Enable', T('Filter what random bots pick up'));
      p.choice(filter, P + 'LootFilter.MinQuality', T('Bots pick up from'), ['0', '1', '2', '3', '4', '5'], Qualities, T('Anything below this quality stays on the corpse.'));
      p.toggle(filter, P + 'LootFilter.SkipFood', T('Leave food and drink on the corpse'), T('The bot gets its own food and drink from Playerbots when it needs them.'));
      p.toggle(filter, P + 'LootFilter.SkipOtherConsumables', T('Leave potions, elixirs, flasks, scrolls and bandages'), T('Food and drink are covered by the switch above.'));
      const neverLoot = p.card(T('Never picked up'), null, 'maintenance');
      p.text(neverLoot, P + 'LootFilter.SkipItemIDs', T('Item ids'), T('Separated by commas.'));
      p.text(neverLoot, P + 'LootFilter.SkipNameParts', T('Names containing'), T('Parts of names separated by commas; upper and lower case do not matter.'));

      p.tab(T('Prices'));
      const scans = p.card(T('Prices of the real CoA auction house'), T('The CoA Playerbots fork carries what 17,000 items fetched on the official CoA auction house. That is the usual price, so an empty auction house still knows its prices; what the bots really sell for moves it from there. Items it does not know use the factors below.'), 'auction');
      p.slider(scans, P + 'Price.CoaScanPercent', T('Share of the real price'), 0, 200, 5, v => v === 0 ? T('off') : Percent(v));
      const factors = p.card(T('Starting prices'), T('The vendor value of an item times the factor of its quality. What auctions really sell for moves this usual price over time.'), 'auction');
      p.slider(factors, P + 'Price.Poor', T('Poor (grey)'), 0.5, 10, 0.5, Times);
      p.slider(factors, P + 'Price.Normal', T('Common (white)'), 0.5, 20, 0.5, Times);
      p.slider(factors, P + 'Price.Uncommon', T('Uncommon (green)'), 1, 40, 0.5, Times);
      p.slider(factors, P + 'Price.Rare', T('Rare (blue)'), 1, 60, 1, Times);
      p.slider(factors, P + 'Price.Epic', T('Epic (purple)'), 1, 100, 1, Times);
      p.slider(factors, P + 'Price.Legendary', T('Legendary (orange)'), 1, 200, 1, Times);
      const limits = p.card(T('Limits'), null, 'settings');
      p.toggle(limits, P + 'Price.LearnFromSales', T('Prices learn from what really sold'));
      p.slider(limits, P + 'Price.MinVendorFactor', T('Never below the vendor value'), 1, 5, 0.1, Times);
      p.slider(limits, P + 'Price.MaxBuyoutGold', T('Highest buyout'), 0, 20000, 100, v => v === 0 ? T('no limit') : F('{0} g', Math.trunc(v)));
      const band = p.card(T('Price band'), T('Bots ask within the low, usual and high prices an item really sold for. Until there are enough sales, a band around the usual vendor-based price is used. No external price data is needed.'), 'auction');
      p.toggle(band, P + 'Price.Band.Enable', T('Only ask within what really sold'));
      p.slider(band, P + 'Price.Band.MinSales', T('Sales before the band is its own'), 1, 20, 1, Plain);
      p.slider(band, P + 'Price.Band.FallbackLowPercent', T('Fallback low'), 10, 100, 5, Percent);
      p.slider(band, P + 'Price.Band.FallbackHighPercent', T('Fallback high'), 100, 300, 5, Percent);
      p.slider(band, P + 'Price.Band.MaxRegularPercent', T('Highest price'), 100, 1000, 25, Percent, T('Of the usual vendor-based price. A wild sale cannot lift the band above this.'));

      p.tab(T('Buying'));
      const buy = p.card(T('Buying and bidding'), T('A bot looks through some of the items on offer for things it has a use for: upgrades, things it uses up, bags, materials for its professions. Of several offers it takes the cheapest.'), 'auction');
      p.toggle(buy, P + 'Buy.Enable', T('Bots buy and bid'));
      p.toggle(buy, P + 'Buy.FromPlayers', T('From players'));
      p.toggle(buy, P + 'Buy.FromBots', T('From other bots'));
      p.toggle(buy, P + 'Buy.PlaceBids', T('Bots bid too (a bid can outbid a player)'));
      p.toggle(buy, P + 'Buy.UseBotMoney', T('Bots pay with their own money'));
      p.toggle(buy, P + 'Buy.CoaGearScore', T('Gear upgrades by the CoA gear score'), T('The clearer the upgrade, the more a bot wants it.'));
      p.slider(buy, P + 'Buy.MinUpgradePercent', T('Smallest upgrade worth buying'), 0, 25, 1, Percent);
      p.slider(buy, P + 'Buy.ItemsLookedAt', T('Items looked at per visit'), 10, 500, 10, Plain);
      p.slider(buy, P + 'Buy.MinVendorFactor', T('Always willing to pay'), 1, 5, 0.1, Times, T('Times the vendor value, so selling to the bots is never worse than selling to a vendor.'));
      p.slider(buy, P + 'Buy.VendorItemMaxPercent', T('For vendor goods at most'), 10, 100, 5, Percent, T('Of the vendor\'s price, so nobody can buy from a vendor and sell to the bots for a profit.'));

      p.tab(T('Crafting'));
      const craft = p.card(T('Crafting'), T('At the auctioneers a bot thinks through its recipes and compares what a product would bring with what its materials cost. What it makes and does not need, it sells.'), 'maintenance');
      p.toggle(craft, P + 'Crafting.Enable', T('Bots craft'));
      p.toggle(craft, P + 'Crafting.WalkToAnvilForgeFire', T('They walk to an anvil, forge or fire when a recipe needs one'));
      p.toggle(craft, P + 'Crafting.BuyMaterials', T('They buy missing materials in the auction house'));
      p.toggle(craft, P + 'Crafting.BuyVendorMaterials', T('They buy thread, vials and the like from a vendor'));
      p.toggle(craft, P + 'Crafting.TakeApart', T('Prospecting, milling and disenchanting'));
      p.toggle(craft, P + 'Crafting.Scrolls', T('Enchanters sell their enchantments as scrolls'));
      p.toggle(craft, P + 'Crafting.Glyphs', T('Scribes make glyphs'), T('The classes of Conquest of Azeroth cannot use the glyphs of Wrath of the Lich King.'));
      const worth = p.card(T('When it is worth it'), null, 'settings');
      p.slider(worth, P + 'Crafting.MinProfitPercent', T('Least profit'), 0, 200, 5, Percent);
      p.slider(worth, P + 'Crafting.SkillUpBonusPercent', T('A recipe that raises skill is worth more'), 0, 300, 10, v => '+' + Math.trunc(v) + ' %');
      p.slider(worth, P + 'Crafting.MaxMaterialPriceFactor', T('Most paid for a material'), 1, 5, 0.1, Times, T('Times its usual price.'));
      p.slider(worth, P + 'Crafting.RecipesPerVisit', T('Recipes thought through per visit'), 5, 200, 5, Plain);
      p.slider(worth, P + 'Crafting.MaxInARow', T('Most of one thing in one go'), 1, 20, 1, Plain);

      p.tab(T('Chat'));
      const deals = p.card(T('Deals by chat'), T('A player writes WTB or WTS into a channel - the item typed out or linked, a number before it, a price after it - and bots answer by whisper. The goods come by mail, cash on delivery.'), 'accounts');
      p.toggle(deals, P + 'Chat.Enable', T('Bots answer WTB and WTS'));
      p.slider(deals, P + 'Chat.Answers', T('Bots answering one line at most'), 1, 10, 1, Plain);
      p.text(deals, P + 'Chat.Channels', T('Channels read'), T('Parts of channel names separated by commas, for example general, trade. Empty: every channel.'));
      p.toggle(deals, P + 'Chat.Meet', T('A bot nearby offers to meet'));
      p.slider(deals, P + 'Chat.MeetDistance', T('Nearby means within'), 10, 2000, 10, yd);
      p.slider(deals, P + 'Chat.MailDelay', T('The parcel takes'), -1, 3600, 1, v => v < 0 ? T('like mail') : v < 120 ? F('{0} s', Math.trunc(v)) : F('{0} min', Math.trunc(v / 60)), T('"Like mail" follows Mail.DeliveryDelay of worldserver.conf.'));
      const chatter = p.card(T('Chatter'), T('Every bot is somebody in chat too: 65 personalities with more than 16000 lines between them.'), 'accounts');
      p.toggle(chatter, P + 'Chatter.Enable', T('The bots talk'));
      p.slider(chatter, P + 'Chatter.Interval', T('Something said out of the blue about every'), 20, 3600, 10, v => v < 120 ? F('{0} s', Math.trunc(v)) : F('{0} min', String(Math.round(v / 6) / 10)), T('Lower is livelier.'));
      p.toggle(chatter, P + 'Chatter.Replies', T('They answer a hello, a ding, a thanks, a joke request'));
      p.toggle(chatter, P + 'Chatter.Nearby', T('A bot within earshot says something now and then'));
      p.toggle(chatter, P + 'Chatter.WorldChannel', T('Use the realm\'s channel when no bot is in the player\'s zone'));
      p.slider(chatter, P + 'Chatter.Mixed', T('Bots that mix two personalities'), 0, 100, 5, Percent);
      p.slider(chatter, P + 'Chatter.EasterEggs', T('A wink at AFK Realm once in'), 0, 2000, 10, v => v === 0 ? T('never') : F('{0} lines', Math.trunc(v)));

      p.tab(T('Trading Post'));
      const tp = p.card(T('The Trading Post'), T('A last resort at every auctioneer for what bots hardly come by: materials and what crafters make for everybody, well above the usual price. Only players can use it; the money is gone from the world.'), 'auction');
      p.toggle(tp, P + 'TradingPost.Enable', T('Auctioneers offer the Trading Post'));
      p.toggle(tp, P + 'TradingPost.Flyer', T('Players get its flyer once a day'));
      p.toggle(tp, P + 'TradingPost.FreeSample', T('A free sample once a week (always junk)'));
      p.choice(tp, P + 'TradingPost.MaxQuality', T('Best quality sold'), ['1', '2', '3', '4'], Qualities.slice(1, 5));
      p.slider(tp, P + 'TradingPost.ScarceBelow', T('Sells a material while the house has fewer than'), 1, 200, 1, v => F('{0} pcs', Math.trunc(v)));
      const tpPrice = p.card(T('Its prices and stock'), T('Prices as multiples of what a thing usually goes for: the buyout is delivered at once, a bid when the auction ends.'), 'settings');
      p.slider(tpPrice, P + 'TradingPost.Price.Materials', T('Buyout of materials'), 1, 10, 0.1, Times);
      p.slider(tpPrice, P + 'TradingPost.Price.Crafted', T('Buyout of crafted goods'), 1, 10, 0.1, Times);
      p.slider(tpPrice, P + 'TradingPost.Bid.Materials', T('Lowest bid for materials'), 1, 10, 0.1, Times);
      p.slider(tpPrice, P + 'TradingPost.Bid.Crafted', T('Lowest bid for crafted goods'), 1, 10, 0.1, Times);
      p.slider(tpPrice, P + 'TradingPost.Stock.Materials', T('Pieces of a material per day'), 1, 500, 1, Plain);
      p.slider(tpPrice, P + 'TradingPost.Stock.Crafted', T('Pieces of a crafted thing per day'), 1, 200, 1, Plain);
      p.slider(tpPrice, P + 'TradingPost.Daily.Materials', T('Most a character buys a day (materials)'), 1, 200, 1, Plain);
      p.slider(tpPrice, P + 'TradingPost.Daily.Crafted', T('Most a character buys a day (crafted)'), 1, 100, 1, Plain);
      const tpNever = p.card(T('Never at the Trading Post'), null, 'maintenance');
      p.text(tpNever, P + 'TradingPost.ExcludedItemIDs', T('Item ids'), T('What is meant to be scarce: materials made on a cooldown and the like.'));
    }
  });
}

// ---------------------------------------------------------------- Immersion Life

const Seconds = v => v >= 60 ? F('{0} min', Math.trunc(v / 60)) : F('{0} s', Math.trunc(v));
const Pct = v => Math.trunc(v) + ' %';
const Yards = v => F('{0} yd', Math.trunc(v));

function placeName(key) {
  const questing = key.endsWith('Questing');
  if (questing) key = key.slice(0, -'Questing'.length);
  const name = key.replace(/(?<=[a-z])(?=[A-Z])/g, ' ');
  const shown = T(name);
  return questing ? shown + ' – ' + T('Questing') : shown;
}

export function immersionSetup() {
  return setupPage({
    file: 'modules/mod_playerbots_immersion.conf', title: T('Immersion Life'), subtitle: T('mod-playerbots-immersion  -  modules\\mod_playerbots_immersion.conf'),
    icon: 'accounts', masterKey: 'CityLife.Enable', masterText: T('Immersion Life on'),
    also: ['modules/playerbots.conf'],
    // The CoA Playerbots fork has its own city stations, idle fishing, world PvP and city duels: one of each runs.
    beforeSave(p) {
      const pb = p.also('modules/playerbots.conf');
      if (!pb) return;
      const link = (ours, theirs) => {
        const on = p.flag(ours, false);
        for (const k of theirs) if (pb.has(k) && p.flag(k, true, pb) === on) p.set(k, on ? '0' : '1', pb);
      };
      link('CityLife.Enable', ['AiPlayerbot.CoaLive.City.Enable']);
      link('FishingLife.Enable', ['AiPlayerbot.CoaLive.Immersion.Enable']);
      link('PvPLife.Enable', ['AiPlayerbot.CoaWorld.WorldPvp.Enable', 'AiPlayerbot.CityDuels.Enable']);
    },
    build(p) {
      const keys = p.conf.keys;
      const groups = (prefix, filter) => {
        const out = new Map();
        for (const k of keys) {
          if (!k.toLowerCase().startsWith(prefix.toLowerCase()) || (filter && !filter(k))) continue;
          const g = k.slice(prefix.length).split('.')[0];
          if (!out.has(g)) out.set(g, []);
          out.get(g).push(k);
        }
        return out;
      };

      p.tab(T('City population'));
      const population = p.card(T('City population'), T('These bots are borrowed from the normal playerbot pool and reserved while they stay. The limit is shared by city residents, questers, legendary characters and fishers; PvP has its own budget.'), 'accounts');
      p.slider(population, 'CityLife.Population.MaxTotal', T('At most at once'), 20, 1000, 10, v => String(Math.trunc(v)));
      p.toggle(population, 'CityLife.Time.Enable', T('More people in the evening'), T('The population follows the time of day: fewer in the morning and at night, full in the evening.'));
      const day = p.card(T('Time of day'), null, 'sun');
      p.slider(day, 'CityLife.Time.MorningMultiplierPct', T('Morning'), 0, 200, 5, Pct);
      p.slider(day, 'CityLife.Time.DayMultiplierPct', T('Day'), 0, 200, 5, Pct);
      p.slider(day, 'CityLife.Time.EveningMultiplierPct', T('Evening'), 0, 200, 5, Pct);
      p.slider(day, 'CityLife.Time.NightMultiplierPct', T('Night'), 0, 200, 5, Pct);
      const life = p.card(T('Movement and life'), null, 'globe');
      p.toggle(life, 'CityLife.Behaviour.Relocate', T('Residents move between places'));
      p.pair(life, 'CityLife.Behaviour.RelocateMinSeconds', 'CityLife.Behaviour.RelocateMaxSeconds', T('Time between two moves'), 30, 3600, 30, Seconds);
      p.slider(life, 'CityLife.Behaviour.StaticServiceChancePct', T('Standing at auction house and bank'), 0, 100, 5, Pct);
      p.slider(life, 'CityLife.Behaviour.ServiceSpotWeightMultiplierPct', T('Pull toward service spots'), 0, 500, 10, Pct);
      p.slider(life, 'CityLife.Behaviour.LeashRadius', T('Distance from their place'), 10, 100, 5, Yards);
      p.toggle(life, 'CityLife.Behaviour.Emotes', T('Emotes'));
      p.slider(life, 'CityLife.Behaviour.EmoteChancePct', T('Chance for an emote'), 0, 100, 5, Pct);
      p.pair(life, 'CityLife.Behaviour.EmoteMinSeconds', 'CityLife.Behaviour.EmoteMaxSeconds', T('Time between two emotes'), 30, 3600, 30, Seconds);
      p.slider(life, 'CityLife.Behaviour.WalkChancePct', T('Residents that walk instead of running'), 0, 100, 5, Pct);
      const chatter = p.card(T('Chatter'), null, 'accounts');
      p.slider(chatter, 'CityLife.Custom.Chat.Range', T('Chat range'), 5, 100, 5, Yards);
      p.toggle(chatter, 'CityLife.Custom.Conversations.Enable', T('Conversations between residents'));
      p.pair(chatter, 'CityLife.Custom.Conversations.MinSeconds', 'CityLife.Custom.Conversations.MaxSeconds', T('Time between two conversations'), 30, 3600, 30, Seconds);
      p.slider(chatter, 'CityLife.Custom.Conversations.MaxConcurrent', T('At most at once'), 1, 10, 1);
      p.slider(chatter, 'CityLife.Custom.Conversations.Range', T('Conversation range'), 1, 40, 1, Yards);
      p.slider(chatter, 'CityLife.Custom.Conversations.PartnerRange', T('Distance between speakers'), 1, 25, 1, Yards);
      p.pair(chatter, 'CityLife.Custom.Conversations.ReplyMinSeconds', 'CityLife.Custom.Conversations.ReplyMaxSeconds', T('Reply after'), 1, 30, 1, Seconds);
      p.toggle(chatter, 'CityLife.Custom.PlayerReactions.Enable', T('React to players'));
      p.slider(chatter, 'CityLife.Custom.PlayerReactions.ChancePct', T('Chance for a reaction'), 0, 100, 5, Pct);
      p.slider(chatter, 'CityLife.Custom.PlayerReactions.CooldownSeconds', T('Reaction cooldown'), 0, 600, 5, Seconds);
      p.slider(chatter, 'CityLife.Custom.PlayerReactions.Range', T('Reaction range'), 1, 40, 1, Yards);
      for (const [prefix, title] of [['CityLife.Custom.Legendary', T('Legendary residents')], ['CityLife.Custom.Beggar', T('Beggars')], ['CityLife.Custom.Buyer', T('Buyers')]]) {
        const card = p.card(title, null, 'accounts');
        p.pair(card, prefix + '.ChatMinSeconds', prefix + '.ChatMaxSeconds', T('Time between two lines'), 30, 3600, 30, Seconds);
        p.slider(card, prefix + '.YellChancePct', T('Yell chance'), 0, 100, 5, Pct);
      }

      p.tab(T('Cities and towns'));
      for (const [g] of groups('CityLife.Hub.')) {
        const root = 'CityLife.Hub.' + g + '.';
        if (keys.some(k => k.toLowerCase() === (root + 'Questing').toLowerCase())) continue;
        const card = p.card(placeName(g), null, 'globe');
        p.toggle(card, root + 'Enable', T('On'));
        p.slider(card, root + 'Population', T('Population'), 0, 100, 1);
      }

      p.tab(T('Custom city characters'));
      const custom = p.card(T('Custom city characters'), null, 'accounts');
      p.toggle(custom, 'CityLife.Custom.Enable', T('Custom city characters on'));
      p.toggle(custom, 'CityLife.Custom.CreateMissing.Enable', T('Create missing bots'));
      p.slider(custom, 'CityLife.Custom.CreateMissing.MaxBots', T('At most at once'), 0, 100, 1);
      p.toggle(custom, 'CityLife.Custom.Legendary.Enable', T('Legendary residents'));
      p.toggle(custom, 'CityLife.Custom.Legendary.FixedIdentity', T('Fixed names and outfits'));
      p.toggle(custom, 'CityLife.Custom.Beggar.Enable', T('Beggars'));
      p.toggle(custom, 'CityLife.Custom.Beggar.Wander.Walk', T('Beggars walk instead of running'));
      p.toggle(custom, 'CityLife.Custom.Buyer.Enable', T('Buyers'));
      p.toggle(custom, 'CityLife.Custom.TrainingDummy.Enable', T('Training scenes'));
      for (const role of ['Legendary', 'Beggar', 'Buyer', 'TrainingDummy']) {
        const pre = 'CityLife.Custom.' + role + '.';
        const list = keys.filter(k => k.toLowerCase().startsWith(pre.toLowerCase()) && k.toLowerCase().endsWith('.population'));
        if (!list.length) continue;
        const title = role === 'Legendary' ? T('Legendary residents') : role === 'Beggar' ? T('Beggars') : role === 'Buyer' ? T('Buyers') : T('Training scenes');
        const card = p.card(title, null, 'accounts');
        for (const k of list) p.slider(card, k, placeName(k.slice(pre.length).split('.')[0]), 0, 100, 1);
      }

      p.tab(T('Fishing'));
      const fishing = p.card(T('Fishing Life'), T('Fishing Life places fishers at the waterfronts. It is off by default and counts inside the city limit. While it is on, the Playerbots fork\'s own idle fishing is switched off.'), 'journey');
      p.toggle(fishing, 'FishingLife.Enable', T('Fishing Life on'));
      p.toggle(fishing, 'FishingLife.CreateMissing.Enable', T('Create missing bots'));
      p.slider(fishing, 'FishingLife.CreateMissing.MaxBots', T('Fishers at most'), 0, 120, 1);
      for (const [g] of groups('FishingLife.', k => k.toLowerCase().endsWith('.population'))) {
        const card = p.card(placeName(g), null, 'journey');
        const root = 'FishingLife.' + g + '.';
        p.toggle(card, root + 'Enable', T('On'));
        p.slider(card, root + 'Population', T('Population'), 0, 50, 1);
      }
      const fchat = p.card(T('Fishing chatter'), null, 'journey');
      p.slider(fchat, 'FishingLife.Chat.Range', T('Chat range'), 5, 100, 5, Yards);
      p.pair(fchat, 'FishingLife.ChatMinSeconds', 'FishingLife.ChatMaxSeconds', T('Time between two lines'), 30, 3600, 30, Seconds);
      p.slider(fchat, 'FishingLife.YellChancePct', T('Yell chance'), 0, 100, 5, Pct);

      p.tab(T('PvP'));
      const pvp = p.card(T('PvP Life'), T('PvP Life brings duels, world PvP and faction campaigns. It is off by default for Conquest of Azeroth and uses its own budget. While it is on, the Playerbots fork\'s world PvP skirmishes and the duels in front of Orgrimmar and Stormwind are switched off; its invasions and capital raids go on.'), 'gamemaster');
      p.toggle(pvp, 'PvPLife.Enable', T('PvP Life on'));
      p.slider(pvp, 'PvPLife.Bots.MaxPerSide', T('Bots per side'), 0, 200, 5);
      p.toggle(pvp, 'PvPLife.Duel.Enable', T('Duel zones'));
      p.toggle(pvp, 'PvPLife.World.AlwaysActive', T('World PvP'));
      p.toggle(pvp, 'PvPLife.ForTheHorde.Enable', T('Horde'));
      p.toggle(pvp, 'PvPLife.ForTheAlliance.Enable', T('Alliance'));
      for (const [g] of groups('PvPLife.Zone.')) {
        const card = p.card(g.replace(/_/g, ' '), null, 'gamemaster');
        const root = 'PvPLife.Zone.' + g + '.';
        p.toggle(card, root + 'Enable', T('On'));
        p.pair(card, root + 'MinPopulation', root + 'MaxPopulation', T('Population'), 0, 100, 1);
      }
      const pchat = p.card(T('PvP chatter'), null, 'gamemaster');
      p.toggle(pchat, 'PvPLife.BotChat.Enable', T('Chatter'));
      p.slider(pchat, 'PvPLife.BotChat.WorldChance', T('World chat chance'), 0, 100, 5, Pct);
      p.slider(pchat, 'PvPLife.BotChat.YellChance', T('Yell chance'), 0, 100, 5, Pct);

      p.tab(T('Database tables'));
      const database = p.card(T('Database tables'), T('The module keeps its cities, custom characters, fishing spots and PvP locations in the world and characters databases. Install these tables once before the first start.'), 'database');
      const status = p.small(T('Only needed once. Existing tables and rows are kept.'));
      database.add(secondary(T('Install the database tables ...'), async () => {
        if (!await confirm(T('Install the database tables now? This creates the module\'s tables in the world and characters databases. It is only needed once; existing tables and rows are kept.'))) return;
        const j = await runProgress(() => post('/api/setups/immersion/database'), T('Installing the database tables ...'), { quiet: true });
        if (!j) return;
        status.textContent = j.ok ? j.message : T('The database tables could not be installed:') + ' ' + j.message;
        if (!j.ok) alert(T('The database tables could not be installed:') + '\n\n' + j.message);
      }), status);
      p.note(T('Stop the worldserver before installing the tables. The changes show after the next start.'));
    }
  });
}

// ---------------------------------------------------------------- junk to gold (AFK)

export function junkSetup() {
  return setupPage({
    file: 'modules/mod_afk_junk_to_gold.conf', title: T('Junk to Gold (AFK)'), subtitle: T('mod-afk-junk-to-gold  -  modules\\mod_afk_junk_to_gold.conf'),
    icon: 'modules', masterKey: 'JunkToGold.Enable', masterText: T('Junk to Gold on'),
    build(p) {
      p.tab(T('Selling'));
      const who = p.card(T('Who sells'), T('The module sells poor-quality loot for real players by default. Bots are left to mod-playerbots-auctions, which already sells what they do not need.'), 'accounts');
      p.toggle(who, 'JunkToGold.Players', T('Sell for real players'));
      p.toggle(who, 'JunkToGold.Bots', T('Sell for Playerbots too'), T('Only enable this when mod-playerbots-auctions is not selling bot junk; otherwise the same drop is handled twice.'));
      const keep = p.card(T('What is kept'), T('These safeguards prevent the module from selling something that is still useful.'), 'maintenance');
      p.toggle(keep, 'JunkToGold.KeepUpgrades', T('Keep gray armor and weapons that are upgrades'));
      p.toggle(keep, 'JunkToGold.KeepQuestItems', T('Keep quest items'));
      const chat = p.card(T('Sale message'), T('A short chat line for real players. Bots never receive the message.'), 'accounts');
      p.toggle(chat, 'JunkToGold.SaleChat', T('Show what was sold and for how much'));
      p.slider(chat, 'JunkToGold.MinSellPrice', T('Minimum vendor price'), 0, 100000, 1, v => F('{0} copper', Math.trunc(v)));
      p.note(T('The sale runs after the loot hooks of Playerbots, custom races and the challenge modules, so no other module receives a destroyed item.'));
    }
  });
}
// ---------------------------------------------------------------- Ollama chat (mod-ollama-chat-coa)

export function ollamaSetup() {
  const O = 'OllamaChat.';
  const sec = v => F('{0} s', Math.trunc(v));
  const pct = v => F('{0} %', Math.trunc(v));
  return setupPage({
    file: 'modules/mod_ollama_chat.conf', title: T('Ollama chat'), subtitle: T('mod-ollama-chat-coa  -  modules\\mod_ollama_chat.conf'),
    icon: 'accounts', masterKey: O + 'Enable', masterText: T('Ollama chat on'),
    build(p) {
      p.tab(T('Connection'));
      const con = p.card(T('Language model'), T('Ollama runs the language model on your own PC. Install it from ollama.com, load a model once (for example: ollama pull qwen3:8b) and enter its name here. An online service that speaks the OpenAI or Anthropic format works as well.'), 'server');
      // Google AI Studio is free with a key: one click to the key page, one to fill in the whole chain
      con.add(h('div.row', { style: { marginLeft: '258px', gap: '8px' } },
        secondary(T('Get a free Google key ...'), () => { window.open('https://aistudio.google.com/apikey', '_blank', 'noopener'); }),
        secondary(T('Use Google AI Studio'), () => {
          p.set(O + 'Provider', 'openai');
          p.set(O + 'Url', 'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions');
          p.set(O + 'Model', 'gemma-4-26b-a4b-it');
          p.set(O + 'FallbackModel', 'gemma-4-31b-it, gemini-3.5-flash-lite, gemini-3.1-flash-lite');
          p.set(O + 'ThinkMode', 'off');
          p.reload();
        })));
      con.add(p.small(T('Free: sign in to Google, create a key, paste it into API key below and press Use Google AI Studio. Models and fallbacks are filled in for you. If you also run Ollama, enter it as the local fallback: it answers when every Google model is busy.'), 258));
      const prov = p.choice(con, O + 'Provider', T('Service'), ['ollama', 'openai', 'anthropic'], [T('Ollama'), T('OpenAI format'), T('Anthropic')]);
      const url = p.text(con, O + 'Url', T('Address'), T('Ollama on this PC: http://localhost:11434/api/generate'));
      const model = p.text(con, O + 'Model', T('Model'), T('8 billion parameters (qwen3:8b, llama3.1:8b) is the least for good roleplay; 4b models need less graphics memory but speak plainer.'));
      p.text(con, O + 'FallbackModel', T('Fallback model'), T('Optional: more models on the same service, separated by commas, asked in turn when the one before does not answer. For Google AI Studio for example gemma-4-31b-it, gemini-3.5-flash-lite, gemini-3.1-flash-lite.'));
      p.text(con, O + 'LocalFallback.Url', T('Local fallback address'), T('Optional: your own Ollama, asked when every model above fails. A bare address is enough, for example http://localhost:11434.'));
      p.text(con, O + 'LocalFallback.Model', T('Local fallback model'), T('The model installed there, for example llama3.2:3b.'));
      const key = p.text(con, O + 'ApiKey', T('API key'), T('Only for an online service; Ollama on your PC needs none.'));
      const result = h('div.small', { style: { margin: '4px 0 0 258px' } });
      con.add(h('div.row', { style: { marginLeft: '258px' } }, secondary(T('Check the connection'), async () => {
        const service = (prov && prov.get && prov.get()) || 'ollama';
        const ollama = service === 'ollama';
        result.textContent = ollama ? T('Asking Ollama …') : T('Asking the service …'); result.className = 'small muted';
        try {
          const r = await post('/api/setups/ollama/check', { url: url.value, provider: service, key: key ? key.value : '' });
          if (!r.ok) { result.textContent = F(ollama ? 'Ollama does not answer at this address: {0}' : 'The service does not answer at this address: {0}', r.error); result.className = 'small bad'; return; }
          const has = r.models.some(m => m === model.value || m === model.value + ':latest');
          if (!ollama) {
            result.textContent = T('The service answers.') + ' ' + (has ? T('The model entered is there.') : F('The service does not list the model "{0}": check its exact name.', model.value));
            result.className = 'small ' + (has ? 'ok' : 'warn');
            return;
          }
          result.textContent = (r.models.length ? F('Ollama answers. Models: {0}.', r.models.join(', ')) : T('Ollama answers, but has no model yet.')) + ' ' +
            (has ? T('The model entered is there.') : F('The model "{0}" is not there: load it with ollama pull {0}.', model.value));
          result.className = 'small ' + (has ? 'ok' : 'warn');
        } catch (e) { result.textContent = e.message; result.className = 'small bad'; }
      })));
      con.add(result);
      p.choice(con, O + 'ThinkMode', T('Thinking'), ['off', 'auto', 'on'], [T('Off'), T('Automatic'), T('On')], T('Models like qwen3 can think before they answer. Off answers in seconds; on is slower and rarely better for chat.'));
      p.choice(con, O + 'NumCtx', T('Prompt length'), ['4096', '8192', '16384'], [T('Short'), T('Normal'), T('Long')], T('How much the model reads at once: voice, knowledge and the conversation. Shorter needs less graphics memory, but a prompt that does not fit loses its instructions.'));
      p.slider(con, O + 'WorkerThreads', T('Answers at once'), 1, 8, 1, v => String(Math.trunc(v)), T('How many lines the model writes at the same time. One keeps the prompt cache warm; more needs more graphics memory.'));
      p.slider(con, O + 'NumThreads', T('Processor cores for the model'), 0, 16, 1, v => v === 0 ? T('automatic') : String(Math.trunc(v)), T('Without a graphics card the model shares the processor with the worldserver. Leave two cores free (for example 4 of 6), or the game lags while a bot writes.'));
      p.slider(con, O + 'MaxQueueDepth', T('Waiting lines at most'), 1, 64, 1, v => String(Math.trunc(v)), T('Lines that wait for the model beyond this are dropped instead of piling up. Without a graphics card keep it small (about 4): each line takes half a minute, and a long queue only brings stale answers and lag.'));
      const who = p.card(T('Which bots use the model'), T('Every line a bot writes costs the model time. On a slow PC, let only your own group talk.'), 'accounts');
      p.toggle(who, O + 'OnlyPartyBots', T('Only bots in a group with a real player'), T('All other bots stay normal playerbots: no answers, no chatter, no comments. Takes a lot of load off a PC without a graphics card.'));

      p.tab(T('Talking'));
      const own = p.card(T('Bots talking on their own'), T('Bots near a real player say something from time to time, ask questions and answer each other. Without a real player nearby they stay quiet, so the language model is not busy for nothing.'), 'accounts');
      p.toggle(own, O + 'EnableRandomChatter', T('Bots talk on their own'));
      p.pair(own, O + 'MinRandomInterval', O + 'MaxRandomInterval', T('Time between'), 10, 900, 5, sec);
      p.slider(own, O + 'RandomChatterBotCommentChance', T('Others answer'), 0, 100, 1, pct, T('How likely another bot nearby answers what a bot said on its own.'));
      p.slider(own, O + 'RandomChatterMaxBotsPerPlayer', T('Bots per player'), 1, 6, 1, v => String(Math.trunc(v)));
      p.slider(own, O + 'Approach.Chance', T('Bots speak to you first'), 0, 100, 1, pct, T('When a bot\'s turn to talk comes while you stand near it, it speaks to you by name: a question, a request, a remark about what it is doing. Answer it without naming it.'));
      p.toggle(own, O + 'Chatter.UseGeneralChannel', T('Also in the General channel'));
      p.toggle(own, O + 'Chatter.UseTradeChannel', T('Also in the Trade channel'));
      p.slider(own, O + 'BotConversation.MaxChainDepth', T('Conversation length'), 0, 8, 1, v => String(Math.trunc(v)), T('How many times bots answer each other in a row before one lets it rest.'));
      const ev = p.card(T('Things that happen'), T('Bots comment on quests, rare loot, deaths, level-ups, duels and kills.'), 'journey');
      p.toggle(ev, O + 'EnableEventChatter', T('Bots comment on what happens'));
      p.slider(ev, O + 'EventChatterBotCommentChance', T('Chance'), 0, 100, 1, pct);
      p.toggle(ev, O + 'EnableGuildRandomAmbientChatter', T('Guild members talk in the guild chat'));
      const you = p.card(T('When you talk to them'), T('The bot you name, target or are already talking with answers alone, without being named every time. A line to nobody in particular gets one answer.'), 'accounts');
      p.slider(you, O + 'SayDistance', T('Hearing distance'), 5, 100, 1, v => F('{0} yards', Math.trunc(v)));
      p.slider(you, O + 'Conversation.HoldSeconds', T('Bots stay while you talk'), 0, 300, 10, v => v === 0 ? T('off') : sec(v), T('A bot you are talking with stops its errands, turns to you and follows a few steps, until this long after the last line or until you say goodbye. Never in combat, dungeons, raids or battlegrounds.'));
      p.toggle(you, O + 'EnableWhisperReplies', T('Bots answer whispers'));
      p.toggle(you, O + 'DisableRepliesInCombat', T('No chatting in combat'));
      p.toggle(you, O + 'EnableTypingSimulation', T('Bots take time to type'), T('A longer answer arrives a little later, as if it were typed.'));

      p.tab(T('Roleplay'));
      const rp = p.card(T('Roleplay'), T('Every race of Conquest of Azeroth and CoA Custom and every class has its own voice: how it speaks, what it cares about, where it comes from. On top of that, each bot has a temperament of its own.'), 'races');
      p.toggle(rp, O + 'Roleplay.Enable', T('Race and class voices'));
      p.choice(rp, O + 'Roleplay.Strictness', T('Staying in character'), ['0', '1', '2'], [T('Flavour only'), T('In character'), T('Strictly')], T('In character: no game terms such as dps or lfg. Strictly: also injuries and distances in words, and in-world topics for chatter.'));
      p.toggle(rp, O + 'EnableRPPersonalities', T('A temperament for every bot'));
      p.toggle(rp, O + 'Roleplay.CrossFactionGibberish', T('No answers across the factions'), T('The game shows the other faction\'s speech as gibberish, so an answer would only be noise.'));
      p.toggle(rp, O + 'EnableBotEmotes', T('Bots use emotes that fit what they say'));
      const sheets = p.card(T('Roleplay sheets'), T('The AFK Roleplay add-on shows a sheet for every character (/rp, or the RP button on the target frame). Players write their own; the model writes the bots\' and bots read both when they talk.'), 'races');
      p.toggle(sheets, O + 'RP.Enable', T('Bots get a sheet'), T('Written once, the first time someone opens it; it takes a moment.'));
      p.toggle(sheets, O + 'RP.UseSheetsInChat', T('Bots read the sheets when they talk'));
      p.toggle(sheets, O + 'RP.Pregenerate', T('Write sheets ahead'), T('While the model has nothing to do, it writes sheets for the bots in your group and near you. Only with a graphics card: without one, it keeps the processor busy and the game lags.'));
      p.text(sheets, O + 'RP.Language', T('Language of the sheets'), T('For example German. Empty: English.'));
      p.toggle(sheets, O + 'VoiceLabels', T('Bot lines for Companion Voice'), T('Marks the lines the model wrote, so the Companion Voice add-on reads them aloud and keeps the bots\' status messages quiet.'));
      p.toggle(rp, O + 'Lore.Enable', T('Bots know the world'), T('The story of their people, the tradition of their class, the place they stand in, and the persons, peoples and events you name - Arthas, Gilneas, the Scourge. Built into the module.'));
      p.slider(rp, O + 'Lore.MaxTopics', T('Things recalled at once'), 0, 4, 1, v => String(Math.trunc(v)), T('How many things named in your message a bot recalls.'));
      const talk = p.card(T('Conversation'), T('How much of the current conversation a bot keeps in mind, and how it speaks through other modules.'), 'database');
      p.toggle(talk, O + 'EnableChatHistory', T('Recent conversation'));
      p.slider(talk, O + 'MaxConversationHistory', T('Exchanges remembered'), 2, 20, 1, v => String(Math.trunc(v)), T('How many of the last exchanges with a person a bot keeps in mind while talking.'));
      p.toggle(talk, O + 'Voice.Enable', T('Auctions and Immersion speak through the model'), T('The trade whispers of Playerbots Auctions (items and prices stay exact) and the lines of the Immersion residents are said in the bot\'s own words.'));

      p.tab(T('Memory & townsfolk'));
      const mem = p.card(T('The world\'s memory'), T('The world remembers real players in short sentences: tasks done, rare and great foes slain, conversations with bots and townsfolk. A prompt gets only the few that fit the moment, so it never grows. Word travels: a deed is known around its place at once and further out with time, a great one across the land.'), 'database');
      p.toggle(mem, O + 'Memory.Enable', T('The world remembers'));
      p.slider(mem, O + 'Memory.PromptFacts', T('Remembered things in one prompt'), 1, 10, 1, v => String(Math.trunc(v)));
      p.slider(mem, O + 'Memory.PerPlayer', T('Kept per player'), 50, 1000, 50, v => String(Math.trunc(v)), T('Beyond it, the smallest and oldest are forgotten.'));
      p.slider(mem, O + 'Memory.RumorSpeed', T('How fast word travels'), 100, 3000, 100, v => F('{0} yards an hour', Math.trunc(v)), T('For a middling deed; bigger ones go faster and further, small ones never leave the village.'));
      p.slider(mem, O + 'Memory.RumorChatter', T('Bots pass on rumours'), 0, 50, 1, pct, T('Part of a bot\'s idle lines that tell what they heard of a real adventurer, as far as word of it has come.'));
      p.toggle(mem, O + 'Memory.Conversations', T('Conversations are remembered'), T('A finished conversation with a bot or one of the townsfolk is summed up in a sentence (one short request to the model) and goes into the Personal Journey\'s journal.'));
      p.slider(mem, O + 'Memory.ConversationIdle', T('A conversation is over after'), 30, 600, 10, sec);
      const folk = p.card(T('Townsfolk who talk'), T('Target a friendly guard, merchant or farmer and say something: they answer as themselves, with what they know of you. The bots leave such a line be.'), 'accounts');
      p.toggle(folk, O + 'NpcTalk.Enable', T('Townsfolk answer'));
      p.slider(folk, O + 'NpcTalk.Range', T('How close'), 5, 40, 1, v => F('{0} yards', Math.trunc(v)));
      p.toggle(folk, O + 'NpcTalk.Approach', T('Townsfolk speak to you first'), T('Only when the model is not busy with what people asked.'));
      p.slider(folk, O + 'NpcTalk.ApproachChance', T('Chance per minute'), 0, 100, 1, pct);
      p.slider(folk, O + 'NpcTalk.ApproachCooldown', T('Pause between two'), 60, 3600, 60, sec);
      p.slider(folk, O + 'NpcTalk.TaskChance', T('They may ask for help'), 0, 100, 1, pct, T('With Personal Journey and the journey on, such a request becomes a task from them.'));
      p.note(T('Changes take effect after .ollama reload in the game (GM account) or a restart of the server.'));
    }
  });
}
