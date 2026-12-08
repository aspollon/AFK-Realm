using System;
using System.Linq;
using Microsoft.AspNetCore.Builder;

namespace CoAInstaller.Web
{
    /// <summary>The database editor's "Quick tweaks" tab: list, set and reset the vetted changes of <see cref="QuickTweaks"/>.</summary>
    static partial class Api
    {
        static object TweakList(Install inst)
        {
            var active = QuickTweaks.Active(inst);
            return new
            {
                tweaks = QuickTweaks.All.Select(t => new
                {
                    id = t.Id, name = L.T(t.Name), about = L.T(t.About), input = t.Input, min = t.Min, max = t.Max,
                    on = active.ContainsKey(t.Id), value = active.ContainsKey(t.Id) ? active[t.Id] : t.Default
                }).ToArray(),
                worldRunning = Ctl.World != null
            };
        }

        static QuickTweaks.Tweak TweakOf(Args a)
        {
            var t = QuickTweaks.All.FirstOrDefault(x => x.Id == a.Str("id"));
            if (t == null) throw new UserError(L.T("This tweak does not exist (any more)."));
            return t;
        }

        static void MapTweaks(WebApplication app)
        {
            Get(app, "/api/tweaks", c =>
            {
                if (Ctl.Db == null) throw new UserError(L.T("The database is not running. Start the server first."));
                try { return TweakList(Inst); }
                catch (Exception ex) { throw new UserError(L.T("The databases could not be read:") + " " + ex.Message); }
            });

            Post(app, "/api/tweaks/set", a =>
            {
                var inst = Inst; var t = TweakOf(a); string value = a.Str("value") ?? "";
                string wrong = QuickTweaks.Check(t, value);
                if (wrong != null) throw new UserError(wrong);
                lock (dbLock)
                {
                    try { QuickTweaks.Set(inst, t, value); }
                    catch (Exception ex) { throw new UserError(L.T("The database refused the change; nothing was written.") + "\n\n" + ex.Message); }
                }
                return TweakList(inst);
            });

            Post(app, "/api/tweaks/reset", a =>
            {
                var inst = Inst; var t = TweakOf(a);
                lock (dbLock)
                {
                    try { QuickTweaks.Reset(inst, t); }
                    catch (Exception ex) { throw new UserError(L.T("The database refused the change; nothing was written.") + "\n\n" + ex.Message); }
                }
                return TweakList(inst);
            });
        }
    }
}
