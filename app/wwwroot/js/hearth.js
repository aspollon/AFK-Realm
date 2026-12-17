// The setup page of mod-hearth-and-home: camps, plots and houses, and the retail house interior.
import { T, F } from './core.js';
import { setupPage } from './setupkit.js';

// Prices sit in the .conf in copper; the page shows and sets whole gold.
function gold(p, card, key, label, min, max, step, hint) {
  const s = p.slider(card, null, label, min, max, step, v => F('{0} gold', v));
  s.range.addEventListener('input', () => p.set(key, String(Math.round(s.value * 10000))));
  p.loader(() => { s.value = Math.round(p.number(key, min * 10000) / 10000); });
  if (hint) card.add(p.small(hint, 258));
  return s;
}

const yards = v => F('{0} yd', v);
const minutes = v => v >= 60 && v % 60 === 0 ? F('{0} h', v / 60) : F('{0} min', v);

export function hearthSetup() {
  return setupPage({
    file: 'modules/mod_hearth_and_home.conf', title: T('Hearth & Home'), subtitle: T('mod-hearth-and-home  ·  modules\\mod_hearth_and_home.conf'),
    icon: 'server', masterKey: 'HearthAndHome.Enable', masterText: T('Camps, plots and houses on'),
    build(p) {
      // ---- camp
      p.tab(T('Camp'));
      const kit = p.card(T('The camp kit'), T('Bought once with the add-on (/camp or the minimap button): a tent and a cooking fire that can be packed up and pitched again anywhere for free.'), 'globe');
      gold(p, kit, 'HearthAndHome.Camp.Price', T('Price of the kit'), 0, 200, 1);
      p.slider(kit, 'HearthAndHome.Camp.PropPriceRate', T('Price of camp gear'), 0, 300, 5, v => v === 0 ? T('free') : F('{0} %', v),
        T('Percent of the listed price of each piece of gear. 0 makes it all free.'));
      p.slider(kit, 'HearthAndHome.Camp.MaxProps', T('Pieces per camp'), 10, 150, 5, null,
        T('Every piece uses an object number of the map that only a restart gives back, so keep this sensible.'));
      const place = p.card(T('Where camps may stand'), null, 'journey');
      p.slider(place, 'HearthAndHome.Camp.Radius', T('Building area'), 5, 60, 1, yards, T('Yards around the camp\'s centre where its owner may place things.'));
      p.slider(place, 'HearthAndHome.Camp.ViewDistance', T('Seen from'), 20, 250, 5, yards, T('At least the building area plus 5 yards.'));
      p.slider(place, 'HearthAndHome.Camp.MinDistance', T('Distance between camps'), 10, 300, 5, yards);
      p.slider(place, 'HearthAndHome.Camp.ServiceNpcDistance', T('Distance to service NPCs'), 0, 150, 5, v => v === 0 ? T('no check') : yards(v),
        T('No camp this close to quest givers, trainers, vendors, flight masters, innkeepers, bankers or auctioneers.'));
      p.slider(place, 'HearthAndHome.Camp.PitchCooldown', T('Time between two pitches'), 0, 600, 10, v => F('{0} s', v));
      const rest = p.card(T('Resting and travel'), null, 'accounts');
      p.toggle(rest, 'HearthAndHome.Camp.Rest', T('A camp fire rests the player like an inn'));
      p.slider(rest, 'HearthAndHome.Camp.RestDistance', T('Resting distance to the fire'), 3, 30, 1, yards);
      const travel = p.slider(rest, null, T('Trip to the own camp every'), 0, 240, 5, minutes);
      travel.range.addEventListener('input', () => p.set('HearthAndHome.Camp.TravelCooldown', String(travel.value * 60)));
      p.loader(() => { travel.value = Math.round(p.number('HearthAndHome.Camp.TravelCooldown', 1800) / 60); });

      // ---- plot and house
      p.tab(T('Plots and houses'));
      p.toggle(p.card(T('Plots'), T('Players buy plots in the open world and build on them: houses, garrison buildings, walls of decor and everything the Build tab offers.'), 'server'),
        'HearthAndHome.Home.Enable', T('Plots and houses on'));
      const prices = p.card(T('Prices'), T('Gold only by default. Materials on top can be set in the .conf (HearthAndHome.Plot.Materials, HearthAndHome.House.Materials).'), 'auction');
      gold(p, prices, 'HearthAndHome.Plot.Price', T('A plot'), 0, 2000, 5);
      gold(p, prices, 'HearthAndHome.Plot.ExpandPrice', T('First expansion'), 0, 1000, 5, T('Each further expansion costs one share more (50, 100, 150 gold … at the default).'));
      gold(p, prices, 'HearthAndHome.Retail.Price', T('A retail house'), 0, 1000, 5, T('The exterior on a plot; its front door leads into the house.'));
      const perYard = p.slider(prices, null, T('Buildings per yard of size'), 0, 10, 0.1, v => F('{0} gold', v.toFixed(1)));
      perYard.range.addEventListener('input', () => p.set('HearthAndHome.Building.PricePerYard', String(Math.round(perYard.value * 10000))));
      p.loader(() => { perYard.value = p.number('HearthAndHome.Building.PricePerYard', 20000) / 10000; });
      prices.add(p.small(T('A 30-yard house costs 60 gold at the default of 2 gold per yard.'), 258));
      const decor = p.slider(prices, null, T('Decor per yard of size'), 0, 100, 1, v => F('{0} silver', v));
      decor.range.addEventListener('input', () => p.set('HearthAndHome.Decor.PricePerYard', String(decor.value * 100)));
      p.loader(() => { decor.value = Math.round(p.number('HearthAndHome.Decor.PricePerYard', 2000) / 100); });
      const size = p.card(T('Size and room'), null, 'journey');
      p.slider(size, 'HearthAndHome.Plot.MaxPerAccount', T('Plots per account'), 1, 50, 1);
      p.slider(size, 'HearthAndHome.Plot.Radius', T('Size of a new plot'), 20, 80, 1, yards, T('Yards around its middle.'));
      p.slider(size, 'HearthAndHome.Plot.MaxRadius', T('Largest plot'), 0, 1000, 10, v => v === 0 ? T('as far as the land is free') : yards(v));
      p.slider(size, 'HearthAndHome.Plot.ExpandStep', T('Growth per expansion'), 5, 50, 1, yards);
      p.slider(size, 'HearthAndHome.Plot.MinDistance', T('Distance to other plots and camps'), 20, 300, 5, yards);
      p.slider(size, 'HearthAndHome.Plot.Gap', T('Free gap between plot edges'), 0, 100, 1, yards);
      p.slider(size, 'HearthAndHome.Plot.MaxHeightSpread', T('Allowed slope of a new plot'), 0, 30, 1, v => v === 0 ? T('no check') : yards(v),
        T('How far the ground may rise and fall across the inner half of a new plot.'));
      p.slider(size, 'HearthAndHome.Plot.ViewDistance', T('Seen from'), 40, 250, 5, yards);
      const pieces = p.card(T('Pieces and builders'), null, 'modules');
      p.slider(pieces, 'HearthAndHome.Plot.MaxProps', T('Pieces on a new plot'), 20, 500, 10, null, T('The house counts as one. Grows with the plot\'s area.'));
      p.slider(pieces, 'HearthAndHome.Plot.MaxPropsCap', T('Most pieces on any plot'), 0, 5000, 50, v => v === 0 ? T('no limit') : String(v));
      p.slider(pieces, 'HearthAndHome.Plot.MaxBuilders', T('Friends who may build along'), 0, 40, 1, v => v === 0 ? T('sharing off') : String(v));
      const home = p.slider(pieces, null, T('Trip home every'), 0, 120, 1, minutes);
      home.range.addEventListener('input', () => p.set('HearthAndHome.House.TravelCooldown', String(home.value * 60)));
      p.loader(() => { home.value = Math.round(p.number('HearthAndHome.House.TravelCooldown', 600) / 60); });

      // ---- retail house interior
      p.tab(T('House interior'));
      const inside = p.card(T('Retail houses'), T('A house is its own instance with rooms from retail room pieces, decorated with the house editor. The retail models load from Blizzard\'s CDN on each player\'s computer (CoA64.exe).'), 'server');
      p.toggle(inside, 'HearthAndHome.Interior.Enable', T('House interiors on'));
      p.slider(inside, 'HearthAndHome.Interior.MaxRooms', T('Rooms per house'), 1, 32, 1);
      gold(p, inside, 'HearthAndHome.Interior.RoomPrice', T('A new room'), 0, 500, 5);
      p.slider(inside, 'HearthAndHome.Interior.StarterQuantity', T('Free pieces of each decor'), 0, 20, 1, null, T('What the owner of a new house gets of every catalogue piece.'));
      p.slider(inside, 'HearthAndHome.Interior.MaxAnimatedDisplays', T('Animated decor at once'), 0, 40, 1);
      const perks = p.card(T('Comforts'), null, 'accounts');
      p.slider(perks, 'HearthAndHome.Interior.RepairDiscount', T('Repair discount at home'), 0, 25, 1, v => F('{0} %', v));
      p.slider(perks, 'HearthAndHome.Interior.HearthCooldownMinutes', T('House hearthstone every'), 1, 1440, 1, minutes);
      p.note(T('Phase bits, room templates and the editor\'s rate limit stay in the .conf: they only need changing when other content clashes with them.'));
    }
  });
}
