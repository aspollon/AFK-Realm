// The setup page of mod-personal-journey: quests written for one character, their rewards, and the journal.
import { T, F } from './core.js';
import { setupPage } from './setupkit.js';

const yards = v => F('{0} yd', v);
const percent = v => F('{0} %', v);
const off = fmt => v => v === 0 ? T('off') : fmt(v);

export function personalSetup() {
  return setupPage({
    file: 'modules/mod_personal_journey.conf', title: T('Personal Journey'), subtitle: T('mod-personal-journey  ·  modules\\mod_personal_journey.conf'),
    icon: 'journey', masterKey: 'PersonalJourney.Enable', masterText: T('Personal Journey on'),
    build(p) {
      // ---- quests
      p.tab(T('Quests'));
      const how = p.card(T('A journey of your own'), T('A player turns it on for his character with .journey on, or with the button beside the minimap. Quest givers nearby then offer tasks written for this character by the language model of the Ollama chat: one long story with reasons, across zones and continents. The language model is set up on the Ollama chat page; a free Google AI Studio key works best.'), 'journey');
      p.toggle(how, 'PersonalJourney.HideStandardQuests', T('No standard quests while on the journey'),
        T('The bots keep theirs; quests already in the log stay.'));
      p.toggle(how, 'PersonalJourney.PlainWording', T('Plain stock quests when the language model fails'),
        T('Off: no quest is offered until the language model writes a proper one; the module asks again by itself.'));
      const story = p.card(T('The story'), T('One saga that never ends: the language model plans the next few acts ahead and writes more as they run low, knowing what happened and what the hero chose. Every act is a handful of tasks - main ones, small local errands between them, and a climax - and every few acts a saga closes and the next grows out of it.'), 'journey');
      p.toggle(story, 'PersonalJourney.Saga.Plan', T('The saga'), T('Off: looser stories that begin and end on their own (below).'));
      p.slider(story, 'PersonalJourney.Saga.Acts', T('Acts in one saga'), 2, 12, 1, String);
      p.slider(story, 'PersonalJourney.Saga.ActTasks', T('Tasks in one act'), 2, 15, 1, String);
      p.toggle(story, 'PersonalJourney.Saga.Choices', T('A choice after every act'), T('Two ways on, as in a roleplaying game; the story follows the choice and the world remembers it.'));
      p.slider(story, 'PersonalJourney.Saga.ChoiceReputation', T('Standing a choice wins'), 0, 1000, 50, v => String(Math.trunc(v)), T('With the faction that likes the choice; the other loses half.'));
      p.slider(story, 'PersonalJourney.Saga', T('Tasks that begin a story'), 0, 100, 5, percent,
        T('At 100 the journey is one long tale: every task gives its reason and ties into what came before.'));
      p.slider(story, 'PersonalJourney.Travel.Chance', T('Journeys to another land'), 0, 50, 1, percent,
        T('Word for someone in another zone or on another continent, by boat, zeppelin or flight; that person gives the next task.'));
      p.slider(story, 'PersonalJourney.Travel.After', T('Tasks in one zone before moving on'), 0, 20, 1, off(String));
      const kinds = p.card(T('Kinds of task'), null, 'modules');
      p.slider(kinds, 'PersonalJourney.BountyMinLevel', T('Bounties from level'), 1, 60, 1);
      p.slider(kinds, 'PersonalJourney.DungeonMinLevel', T('Dungeons from level'), 0, 60, 1, off(String));
      p.toggle(kinds, 'PersonalJourney.Battlegrounds', T('Battleground tasks (from level 10)'));
      const reach = p.card(T('Distances'), null, 'globe');
      p.slider(reach, 'PersonalJourney.Range.Hunt', T('Creatures to slay or gather from'), 300, 5000, 100, yards);
      p.slider(reach, 'PersonalJourney.Range.Bounty', T('A strong foe for a bounty'), 300, 5000, 100, yards);
      p.slider(reach, 'PersonalJourney.Range.Visit', T('The person a message goes to'), 300, 6000, 100, yards);
      p.slider(reach, 'PersonalJourney.Range.Explore', T('A place to scout'), 300, 6000, 100, yards);
      p.slider(reach, 'PersonalJourney.GiverRange', T('How close a quest giver must stand'), 10, 100, 5, yards);
      const time = p.card(T('Timing'), null, 'settings');
      p.slider(time, 'PersonalJourney.OfferLifetime', T('An offered task waits'), 60, 3600, 60, v => F('{0} min', v / 60));
      p.slider(time, 'PersonalJourney.DeclineCooldown', T('Pause after abandoning a task'), 0, 600, 10, v => F('{0} s', v));

      // ---- events
      p.tab(T('World events'));
      const ev = p.card(T('The world stirs'), T('Now and then something happens where a journeying hero is, fitting the zone and the saga: a raid on the village, a champion abroad, a captive to free, a lost traveller, a feast, for the highest levels a world boss. Everyone near takes part: the task lands in their quest log, marked on the map. Only while the hero holds a task and the next one is written, so the story is never held up; never in the capitals.'), 'globe');
      p.toggle(ev, 'PersonalJourney.Events.Enable', T('World events'));
      p.slider(ev, 'PersonalJourney.Events.Chance', T('Chance per minute'), 0, 30, 1, percent);
      p.slider(ev, 'PersonalJourney.Events.HeroCooldown', T('Pause around one hero'), 300, 14400, 300, v => F('{0} min', Math.trunc(v / 60)));
      p.slider(ev, 'PersonalJourney.Events.ZoneCooldown', T('Pause in one zone'), 300, 14400, 300, v => F('{0} min', Math.trunc(v / 60)));
      p.slider(ev, 'PersonalJourney.Events.Minutes', T('An event lasts at most'), 5, 120, 5, v => F('{0} min', v));
      p.slider(ev, 'PersonalJourney.Events.MaxFoes', T('Foes in a raid, at most'), 6, 60, 1, String, T('All waves together; a raid grows with the people there to meet it.'));
      p.slider(ev, 'PersonalJourney.Events.PeaceSeconds', T('A place won back stays peaceful'), 0, 14400, 300, v => v === 0 ? T('off') : F('{0} min', Math.trunc(v / 60)));
      p.slider(ev, 'PersonalJourney.Events.Revenge', T('Foes strike back after a choice'), 0, 100, 5, percent, T('Part of the saga\'s choices whose foes then raid the hero\'s village.'));
      p.slider(ev, 'PersonalJourney.Events.WorldBoss', T('World bosses'), 0, 100, 5, percent, T('Part of the events of heroes from level 55 that may be a world boss.'));

      // ---- rewards
      p.tab(T('Rewards'));
      const pay = p.card(T('Coin and gear'), T('Every task pays coin and experience; an item only now and then, chosen from what creatures drop and suited to the hero\'s class. A task without an item pays twice the coin.'), 'auction');
      p.slider(pay, 'PersonalJourney.CopperPerLevel', T('Coin per character level'), 0, 500, 5, v => F('{0} copper', v));
      p.text(pay, 'PersonalJourney.Reward.ItemChance', T('Chance of an item, by kind'),
        T('Percent, in the order: message, slay, gather, bounty, scout, dungeon, battleground. Default 35,50,50,90,40,100,70.'));
      p.text(pay, 'PersonalJourney.Reward.Choices', T('One, two, three or four to choose'),
        T('The odds of each count when a task pays in an item. Default 35,30,25,10.'));
      const heir = p.card(T('Heirlooms'), T('Every so many tasks a chapter closes and the quest giver hands over an heirloom of their family (from level 60 or prestige).'), 'gamemaster');
      p.slider(heir, 'PersonalJourney.HeirloomEvery', T('An heirloom every'), 0, 50, 1, off(v => F('{0} tasks', v)));
      p.slider(heir, 'PersonalJourney.HeirloomBountyChance', T('Bounties that close a chapter'), 0, 50, 1, percent);
      const rep = p.card(T('Reputation'), null, 'races');
      p.toggle(rep, 'PersonalJourney.Reputation', T('Tasks raise standing with the quest giver\'s faction'),
        T('As the game\'s own quests do: 150 for a message or a place to scout, 250 for a hunt or gathering, 350 for a bounty or a dungeon.'));

      // ---- journal
      p.tab(T('Journal'));
      const book = p.card(T('The Adventurer\'s Journal'), T('Every character carries the journal, given at login like a hearthstone. What happens on the road is noted; with the journal open the player writes the next entry - a diary page in his own voice or a chapter of a novel about him. Commands: .journal diary, .journal novel.'), 'journey');
      p.toggle(book, 'PersonalJourney.Journal.Enable', T('Journal on'));
      p.slider(book, 'PersonalJourney.Journal.MaxTokens', T('Longest answer for one entry'), 500, 6000, 100, null);
      const model = p.card(T('Language model'), null, 'accounts');
      p.slider(model, 'PersonalJourney.Writer.MaxTokens', T('Longest answer for one quest'), 500, 6000, 100, null,
        T('Models that think before they answer spend part of it on thinking, so leave room.'));
      p.note(T('Changes take effect after a server restart. The reserved quest ids and the journal item stay in the .conf.'));
    }
  });
}
