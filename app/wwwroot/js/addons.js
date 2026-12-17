// "Add-ons by AFK Realm": client-only extras. The owner offers each to his players (a switch in the AFK Client) and
// chooses whether his own game uses it; no server rebuild.
import { h, T, F, meta, post, replace } from './core.js';
import { card, toggle, alert, runProgress } from './ui.js';

export function afkAddonsCard() {
  const list = h('div');
  const el = card(F('Add-ons by {0}', meta.product), T('Extras for the game client only. They change nothing on the server and none of the modules needs them.'), 'client', list);
  el.classList.add('stripe');
  async function load() {
    let r;
    try { r = await post('/api/afkaddons/look', {}); } catch (e) { replace(list, h('div.small.muted', {}, e.message)); return; }
    if (!r.addons || !r.addons.length) { el.style.display = 'none'; return; }
    el.style.display = '';
    replace(list, r.addons.map(a => {
      const offer = toggle(T('Offer it to my players'), !!a.offer, () => apply());
      const own = toggle(T('Use it in my own game'), !!a.own, () => apply());
      if (!r.client) own.disabled = true;
      async function apply() {
        const j = await runProgress(() => post('/api/afkaddons/set', { id: a.id, offer: offer.checked, own: own.checked }), a.name);
        if (j && j.ok && j.message) await alert(j.message);
        load();
      }
      return h('div', { style: { margin: '6px 0 14px' } },
        h('div', {}, h('b', {}, a.name), ' ', h('span.small.muted', {}, a.version || T('no released version yet')), ' ',
          h('a.small', { href: a.url, target: '_blank', rel: 'noopener' }, a.repo)),
        h('div.small', { style: { margin: '2px 0 6px', maxWidth: '860px' } }, a.description),
        h('div', {}, offer), h('div', {}, own),
        r.client ? null : h('div.small.muted', {}, T('Choose your game folder under Client build to use it in your own game.')));
    }));
  }
  load();
  return el;
}
