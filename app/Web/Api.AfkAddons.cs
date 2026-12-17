using System;
using Microsoft.AspNetCore.Builder;

namespace CoAInstaller.Web
{
    /// <summary>Add-ons by AFK Realm (AfkAddons): offered to the players and used in the owner's own game, each by choice.</summary>
    static partial class Api
    {
        static void MapAfkAddons(WebApplication app)
        {
            Post(app, "/api/afkaddons/look", a =>
            {
                string client = ClientAddons.GameRoot((ClientAddons.ClientFolder ?? "").Trim());
                return new { addons = AfkAddons.Look(Inst, client), client };
            });

            Post(app, "/api/afkaddons/set", a =>
            {
                var inst = Inst;
                var e = AfkAddons.ById(a.Str("id"));
                if (e == null) throw new UserError(L.T("Unknown add-on."));
                bool offer = a.Bool("offer"), own = a.Bool("own");
                string client = ClientAddons.GameRoot((ClientAddons.ClientFolder ?? "").Trim());
                if (client != null && ClientAddons.ClientRunning(client))
                    throw new UserError(L.T("The game or its launcher is running from this folder. Please close it first."));
                return Jobs.Run(L.F("{0} ...", e.Name), (job, st) =>
                {
                    job.Message = AfkAddons.Set(inst, e, offer, own, client, s => st(s));
                }).Snapshot();
            });
        }
    }
}
