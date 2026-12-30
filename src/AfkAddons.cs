using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

namespace CoAInstaller
{
    /// <summary>
    /// Add-ons by AFK Realm: client-only extras (no server module, no rebuild). The owner chooses per add-on whether his
    /// players are offered it (an opt-in switch of the AFK Client, like the HD pack) and whether his own game uses it.
    /// Each is fetched from its repository at its newest version tag; without a tag it is not offered at all.
    /// </summary>
    static class AfkAddons
    {
        internal sealed class Entry
        {
            public string Id, Name, Repo, Description, Addon;
            /// <summary>Repository file -> game folder path (forward slashes).</summary>
            public KeyValuePair<string, string>[] Files;
            /// <summary>The players have a switch for it in the AFK Client; without one it is a plain add-on of the pack.</summary>
            public bool Switch;
            /// <summary>Files built into AFK Realm (resource name prefix) in place of a repository with tags.</summary>
            public string Embedded;
        }

        // The launcher's own list (client/Updater.cs HbSwitch) names the same game folder paths.
        internal static readonly Entry Hearthbound = new Entry
        {
            Id = "hearthbound-ui", Name = "Hearthbound UI", Repo = "aspollon/hearthbound-ui", Addon = "HearthboundUI", Switch = true,
            Description = L.N("A cozy interface in wood and brass, from the login screen to the game. Completely optional: none of the modules needs it and the server stays as it is. Players switch it on themselves in the AFK Client; without it everyone keeps the normal CoA interface."),
            Files = new[]
            {
                new KeyValuePair<string, string>("Data/patch-HB.MPQ", "Data/patch-HB.MPQ"),
                new KeyValuePair<string, string>("Data/patch-HBU.MPQ", "Data/patch-HBU.MPQ"),
                // the locale copy wins over CoA's own locale patches, which outrank every Data patch
                new KeyValuePair<string, string>("Data/patch-HBU.MPQ", "Data/enUS/patch-enUS-Z.MPQ"),
                // the Hearthbound loading screens with their per-map pools
                new KeyValuePair<string, string>("Data/patch-ZZZZZZZZZ-HBL.MPQ", "Data/patch-ZZZZZZZZZ-HBL.MPQ"),
                // the Living Inn on the character select: AFK64.exe reads both beside itself and has no inn without them
                new KeyValuePair<string, string>("Inn/InnCast.cfg", "InnCast.cfg"),
                new KeyValuePair<string, string>("Inn/InnWalk.cfg", "InnWalk.cfg"),
            }
        };

        internal static readonly Entry Satchel = new Entry
        {
            Id = "addon-satchel", Name = "Addon Satchel", Repo = "aspollon/AFK-Realm", Addon = "AddonSatchel", Embedded = "CoAInstaller.satchel.",
            Description = L.N("One bag on the minimap for the buttons of all add-ons. A click opens it, Alt-click keeps a button on the map, /satchel off puts everything back."),
            Files = new KeyValuePair<string, string>[0]
        };

        public static Entry[] All { get { return new[] { Hearthbound, Satchel }; } }

        public static Entry ById(string id) { return All.FirstOrDefault(e => e.Id.Equals(id ?? "", StringComparison.OrdinalIgnoreCase)); }

        /// <summary>Add-on folders that belong to an AFK add-on: never handed out as one of the owner's own add-ons.</summary>
        public static bool IsAddonFolder(string name)
        {
            return All.Any(e => e.Addon.Equals(name ?? "", StringComparison.OrdinalIgnoreCase));
        }

        /// <summary>A game folder path (forward slashes) that one of the add-ons brings: optional in the players' manifest.</summary>
        public static bool IsOptional(string path)
        {
            string p = (path ?? "").Replace('\\', '/').TrimStart('/');
            return All.Any(e => e.Switch && (e.Files.Any(f => f.Value.Equals(p, StringComparison.OrdinalIgnoreCase)) ||
                p.StartsWith("Interface/AddOns/" + e.Addon + "/", StringComparison.OrdinalIgnoreCase)));
        }

        // ------------------------------------------------------------------------------------ the owner's choice

        internal sealed class Choice { public List<string> Offer = new List<string>(); public List<string> Own = new List<string>(); }

        static string ChoiceFile(Install inst) { return Path.Combine(inst.Root, "Dependencies", "afk-addons.txt"); }

        /// <summary>Lines "offer=id" and "own=id".</summary>
        public static Choice Load(Install inst)
        {
            var c = new Choice();
            try
            {
                if (!File.Exists(ChoiceFile(inst))) return c;
                foreach (string raw in File.ReadAllLines(ChoiceFile(inst)))
                {
                    var m = Regex.Match(raw.Trim(), @"^(offer|own)=([\w.\-]+)$", RegexOptions.IgnoreCase);
                    if (!m.Success || ById(m.Groups[2].Value) == null) continue;
                    (m.Groups[1].Value.ToLowerInvariant() == "offer" ? c.Offer : c.Own).Add(m.Groups[2].Value.ToLowerInvariant());
                }
            }
            catch { }
            return c;
        }

        static void Save(Install inst, Choice c)
        {
            Directory.CreateDirectory(Path.GetDirectoryName(ChoiceFile(inst)));
            var lines = c.Offer.Distinct().Select(i => "offer=" + i).Concat(c.Own.Distinct().Select(i => "own=" + i));
            File.WriteAllLines(ChoiceFile(inst), lines, new UTF8Encoding(false));
        }

        public static bool Offered(Install inst, Entry e) { return Load(inst).Offer.Contains(e.Id); }

        // ------------------------------------------------------------------------------------ versions

        static readonly Dictionary<string, KeyValuePair<DateTime, string>> tagCache = new Dictionary<string, KeyValuePair<DateTime, string>>();

        /// <summary>The newest "vX.Y.Z" tag of the repository; null while there is none (or GitHub cannot be reached).</summary>
        public static string LatestTag(Entry e)
        {
            if (e.Embedded != null) return "v" + Product.Version;
            lock (tagCache)
            {
                KeyValuePair<DateTime, string> hit;
                if (tagCache.TryGetValue(e.Id, out hit) && DateTime.UtcNow - hit.Key < TimeSpan.FromMinutes(30)) return hit.Value;
            }
            string tag = null;
            try
            {
                var list = new JavaScriptSerializer().DeserializeObject(Get("https://api.github.com/repos/" + e.Repo + "/tags?per_page=100")) as object[];
                tag = (list ?? new object[0]).OfType<Dictionary<string, object>>()
                    .Select(d => d.ContainsKey("name") ? Convert.ToString(d["name"]) : "")
                    .Where(n => Regex.IsMatch(n, @"^v\d+\.\d+\.\d+$"))
                    .OrderByDescending(n => new Version(n.Substring(1))).FirstOrDefault();
            }
            catch { return CachedTag(e); }
            lock (tagCache) tagCache[e.Id] = new KeyValuePair<DateTime, string>(DateTime.UtcNow, tag);
            return tag;
        }

        static string CacheRoot(Entry e) { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "AFK Realm", "afk-addons", e.Id); }

        /// <summary>The newest version already downloaded: used offline.</summary>
        static string CachedTag(Entry e)
        {
            try
            {
                return Directory.Exists(CacheRoot(e)) ? Directory.GetDirectories(CacheRoot(e)).Select(Path.GetFileName)
                    .Where(n => Regex.IsMatch(n, @"^v\d+\.\d+\.\d+$") && File.Exists(Path.Combine(CacheRoot(e), n, ".complete")))
                    .OrderByDescending(n => new Version(n.Substring(1))).FirstOrDefault() : null;
            }
            catch { return null; }
        }

        /// <summary>The add-on's files of its newest version, downloaded once per version. Null when it has no version yet.</summary>
        public static string Ensure(Entry e, Action<string> status)
        {
            string tag = LatestTag(e);
            if (tag == null) return null;
            string dir = Path.Combine(CacheRoot(e), tag);
            if (File.Exists(Path.Combine(dir, ".complete"))) return dir;
            if (e.Embedded != null) return Unpack(e, dir, tag);
            status(L.F("Downloading {0} {1} ...", e.Name, tag));
            string zip = dir + ".zip";
            Directory.CreateDirectory(CacheRoot(e));
            try
            {
                Download("https://codeload.github.com/" + e.Repo + "/zip/refs/tags/" + tag, zip);
                if (Directory.Exists(dir)) Directory.Delete(dir, true);
                Directory.CreateDirectory(dir);
                using (var archive = ZipFile.OpenRead(zip))
                    foreach (var entry in archive.Entries)
                    {
                        // GitHub puts everything under "<repo>-<version>/"
                        int slash = entry.FullName.IndexOf('/');
                        string rel = slash < 0 ? "" : entry.FullName.Substring(slash + 1);
                        if (rel.Length == 0 || rel.EndsWith("/") || rel.Contains("..")) continue;
                        string target = Path.Combine(dir, rel.Replace('/', Path.DirectorySeparatorChar));
                        Directory.CreateDirectory(Path.GetDirectoryName(target));
                        entry.ExtractToFile(target, true);
                    }
                File.WriteAllText(Path.Combine(dir, ".complete"), tag);
                foreach (string old in Directory.GetDirectories(CacheRoot(e)).Where(d => !Path.GetFileName(d).Equals(tag, StringComparison.OrdinalIgnoreCase)))
                    try { Directory.Delete(old, true); } catch { }
                return dir;
            }
            finally { try { File.Delete(zip); } catch { } }
        }

        /// <summary>Writes a built-in add-on to the cache, laid out like a repository's.</summary>
        static string Unpack(Entry e, string dir, string tag)
        {
            string addon = Path.Combine(dir, "AddOns", e.Addon);
            Directory.CreateDirectory(addon);
            var assembly = typeof(AfkAddons).Assembly;
            foreach (string name in assembly.GetManifestResourceNames().Where(n => n.StartsWith(e.Embedded, StringComparison.Ordinal)))
                using (var input = assembly.GetManifestResourceStream(name))
                using (var output = File.Create(Path.Combine(addon, name.Substring(e.Embedded.Length)))) input.CopyTo(output);
            File.WriteAllText(Path.Combine(dir, ".complete"), tag);
            foreach (string old in Directory.GetDirectories(CacheRoot(e)).Where(d => !Path.GetFileName(d).Equals(tag, StringComparison.OrdinalIgnoreCase)))
                try { Directory.Delete(old, true); } catch { }
            return dir;
        }

        /// <summary>Repository file -> game folder path, the add-on's folder included.</summary>
        static IEnumerable<KeyValuePair<string, string>> FilesOf(Entry e, string dir)
        {
            foreach (var f in e.Files) yield return f;
            string addon = Path.Combine(dir, "AddOns", e.Addon);
            if (!Directory.Exists(addon)) yield break;
            foreach (string file in Directory.GetFiles(addon, "*", SearchOption.AllDirectories))
            {
                string rel = file.Substring(addon.Length).TrimStart(Path.DirectorySeparatorChar).Replace(Path.DirectorySeparatorChar, '/');
                yield return new KeyValuePair<string, string>("AddOns/" + e.Addon + "/" + rel, "Interface/AddOns/" + e.Addon + "/" + rel);
            }
        }

        // ------------------------------------------------------------------------------------ the owner's game and the players' pack

        /// <summary>Sets the owner's choice and applies it to his own game. One line for the page.</summary>
        public static string Set(Install inst, Entry e, bool offer, bool own, string client, Action<string> status)
        {
            var c = Load(inst);
            c.Offer.Remove(e.Id); c.Own.Remove(e.Id);
            if (offer) c.Offer.Add(e.Id);
            if (own) c.Own.Add(e.Id);
            string dir = offer || own ? Ensure(e, status) : null;
            if ((offer || own) && dir == null) throw new InvalidOperationException(L.F("{0} has no released version yet.", e.Name));
            Save(inst, c);
            string done = "";
            if (client != null)
            {
                if (own) { int n = InstallInto(client, e, dir); done = L.F("{0} is in your game ({1} files).", e.Name, n); }
                else if (RemoveFrom(client, e) > 0) done = L.F("{0} is removed from your game.", e.Name);
                if (done.Length > 0) ClearCache(client);
            }
            string players = offer && !e.Switch ? L.T("Your players get it with the next player pack (Client build).") : offer ? L.T("Your players find it as a switch in the AFK Client after the next player pack (Client build).")
                : L.T("It is not offered to your players.");
            return (done.Length > 0 ? done + " " : "") + players;
        }

        static int InstallInto(string client, Entry e, string dir)
        {
            RemoveFrom(client, e);
            int n = 0;
            foreach (var f in FilesOf(e, dir))
            {
                string source = Path.Combine(dir, f.Key.Replace('/', Path.DirectorySeparatorChar));
                if (!File.Exists(source)) continue;
                string target = Path.Combine(client, f.Value.Replace('/', Path.DirectorySeparatorChar));
                Directory.CreateDirectory(Path.GetDirectoryName(target));
                File.Copy(source, target, true);
                n++;
            }
            return n;
        }

        static int RemoveFrom(string client, Entry e)
        {
            int n = 0;
            foreach (var f in e.Files)
            {
                string target = Path.Combine(client, f.Value.Replace('/', Path.DirectorySeparatorChar));
                foreach (string t in new[] { target, target + ".off" })
                    if (File.Exists(t)) { File.Delete(t); n++; }
            }
            string addon = Path.Combine(client, "Interface", "AddOns", e.Addon);
            if (Directory.Exists(addon)) { n += Directory.GetFiles(addon, "*", SearchOption.AllDirectories).Length; Directory.Delete(addon, true); }
            return n;
        }

        // A new interface needs the game's cached data gone, as after every client package.
        static void ClearCache(string client)
        {
            try { string cache = Path.Combine(client, "Cache"); if (Directory.Exists(cache)) Directory.Delete(cache, true); } catch { }
        }

        /// <summary>Puts the offered add-ons into the players' client pack; the launcher lists them as optional.</summary>
        public static void AddToPack(Install inst, ZipArchive zip, Action<string, int, int> progress)
        {
            foreach (var e in All.Where(x => Offered(inst, x)))
            {
                string dir;
                try { dir = Ensure(e, s => progress(s, 0, 0)); }
                catch (Exception ex) { progress(L.F("{0} could not be fetched ({1}); it is left out of the pack.", e.Name, ex.Message), 0, 0); continue; }
                if (dir == null) continue;
                foreach (var f in FilesOf(e, dir))
                {
                    string source = Path.Combine(dir, f.Key.Replace('/', Path.DirectorySeparatorChar));
                    if (!File.Exists(source)) continue;
                    zip.GetEntry(f.Value)?.Delete();
                    zip.CreateEntryFromFile(source, f.Value, CompressionLevel.Optimal);
                }
            }
        }

        /// <summary>For the page: every add-on with its version and the owner's choice.</summary>
        public static object Look(Install inst, string client)
        {
            var c = Load(inst);
            return All.Select(e =>
            {
                string tag = LatestTag(e);
                bool inGame = client != null && File.Exists(Path.Combine(client, "Interface", "AddOns", e.Addon, e.Addon + ".toc"));
                return new
                {
                    id = e.Id, name = e.Name, repo = e.Repo, url = "https://github.com/" + e.Repo, description = L.T(e.Description),
                    version = tag, released = tag != null, offer = c.Offer.Contains(e.Id), own = c.Own.Contains(e.Id), inGame
                };
            }).Where(x => x.released || x.offer || x.own).ToArray();
        }

        // ------------------------------------------------------------------------------------ HTTP

        static HttpWebRequest Request(string url)
        {
            try { ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072; } catch { }
            var req = (HttpWebRequest)WebRequest.Create(url);
            req.UserAgent = Product.FileStem;
            req.Timeout = 30000; req.ReadWriteTimeout = 120000;
            string token = Settings.GitHubTokenActive;
            if (!string.IsNullOrEmpty(token) && url.StartsWith("https://api.github.com/", StringComparison.Ordinal)) req.Headers["Authorization"] = "Bearer " + token;
            return req;
        }

        static string Get(string url)
        {
            using (var resp = (HttpWebResponse)Request(url).GetResponse())
            using (var rd = new StreamReader(resp.GetResponseStream(), Encoding.UTF8)) return rd.ReadToEnd();
        }

        static void Download(string url, string target)
        {
            using (var resp = (HttpWebResponse)Request(url).GetResponse())
            using (var input = resp.GetResponseStream())
            using (var output = File.Create(target)) input.CopyTo(output);
        }
    }
}
