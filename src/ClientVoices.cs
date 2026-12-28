using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Net;
using System.Text;
using System.Web.Script.Serialization;

namespace CoAInstaller
{
    /// <summary>
    /// Voices for CoA64: quest voice-over (Living Voices) and chat read aloud (Companion Voice), both by Crono141.
    /// CoA64 loads Plugins\*.dll; aspollon/coa-living-voices builds their engine as Plugins\LivingVoices64.dll and
    /// carries the Companion Voice add-on with say/yell and CoA Custom races. The voice data comes from Crono141's
    /// releases. The settings of the Voices page go into the add-on as AFKDefaults.lua (applied once per change).
    /// </summary>
    static class ClientVoices
    {
        public const string PluginRepo = "aspollon/coa-living-voices";
        public const string CompanionRepo = "Crono141/CompanionVoice";
        public const string QuestRepo = "Crono141/LivingVoices";
        const string Marker = ".afk-voices-version";
        // The voices release whose AFK64.exe is in the game folder (the update notice compares it with the newest).
        const string ExeMarker = ".afk-exe-version";
        const string LumenveilDll = "Lumenveil64.dll";
        // Azeroth Remastered's Vulkan shaders, translated from the CoA Custom client the exe was built for. They replace the
        // package's VulkanShaders, which come from another client and break models on AFK64.exe.
        const string ShaderFolder = "VulkanShaders";
        // Azeroth Remastered's light, fog and water tables, and Living Azeroth's wind, grass and snow tables (Esteria's).
        static readonly string[] DataFolders = { "forever_data", "DBFilesClient" };
        const string VisualsFile = ClientVisuals.File;
        const string VisualsDefault = ClientVisuals.Default;

        public sealed class Options
        {
            public bool Quest = true, Companion = true;
            public bool Party = true, Whisper = true, Say = true, Yell = true, NpcSay = true, NpcYell = true;
            public bool CompanionsOnly = false, QuietInCombat = false;
            public bool Spoken = true;
            public int Volume = 100;
            public double Speed = 1.0;
            public int Stamp = 0;
        }

        static string OptionsFile { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), Product.FileStem, "voices.json"); } }

        public static Options Load()
        {
            try { if (File.Exists(OptionsFile)) return new JavaScriptSerializer().Deserialize<Options>(File.ReadAllText(OptionsFile)) ?? new Options(); }
            catch { }
            return new Options();
        }

        public static void Save(Options o)
        {
            o.Volume = Math.Max(0, Math.Min(100, o.Volume));
            o.Speed = Math.Max(0.7, Math.Min(1.5, o.Speed));
            o.Stamp++;
            Directory.CreateDirectory(Path.GetDirectoryName(OptionsFile));
            File.WriteAllText(OptionsFile, new JavaScriptSerializer().Serialize(o), new UTF8Encoding(false));
        }

        static string AddOn(string client, string name) { return Path.Combine(client, "Interface", "AddOns", name); }
        static string PluginFile(string client) { return Path.Combine(client, "Plugins", "LivingVoices64.dll"); }

        /// <summary>The client's exe that loads Plugins\*.dll (the plugin loader), or null. AFK64.exe wins when it is
        /// there, so the launcher and the player pack use the client AFK ships even when an older CoA64.exe sits next to it.</summary>
        public static string PluginHost(string client)
        {
            if (client == null || !Directory.Exists(client)) return null;
            byte[] needle = Encoding.ASCII.GetBytes("CoaPlugin_OpenLua");
            string afk = Path.Combine(client, CoaClientExe.Afk);
            if (File.Exists(afk) && HasPluginLoader(afk, needle)) return afk;
            foreach (string exe in Directory.GetFiles(client, "*.exe"))
            {
                if (string.Equals(exe, afk, StringComparison.OrdinalIgnoreCase)) continue;
                if (HasPluginLoader(exe, needle)) return exe;
            }
            return null;
        }

        static bool HasPluginLoader(string exe, byte[] needle)
        {
            try
            {
                if (new FileInfo(exe).Length < 1024 * 1024) return false;
                return IndexOf(File.ReadAllBytes(exe), needle) >= 0;
            }
            catch { return false; }
        }

        static int IndexOf(byte[] hay, byte[] needle)
        {
            for (int i = 0; i + needle.Length <= hay.Length; i++)
            {
                if (hay[i] != needle[0]) continue;
                int k = 1;
                while (k < needle.Length && hay[i + k] == needle[k]) k++;
                if (k == needle.Length) return i;
            }
            return -1;
        }

        public sealed class State
        {
            public string Host, Plugin, Companion, Quest;
        }

        public static State Look(string client)
        {
            var s = new State();
            if (client == null) return s;
            s.Host = PluginHost(client);
            s.Plugin = ReadMarker(Path.GetDirectoryName(PluginFile(client)), File.Exists(PluginFile(client)));
            s.Companion = ReadMarker(AddOn(client, "CompanionVoice"), Directory.Exists(Path.Combine(AddOn(client, "CompanionVoice"), "engine")));
            s.Quest = ReadMarker(AddOn(client, "LivingVoices"), File.Exists(Path.Combine(AddOn(client, "LivingVoices"), "LivingVoices.MPQ")));
            return s;
        }

        static string ReadMarker(string dir, bool present)
        {
            if (!present) return null;
            try { string f = Path.Combine(dir, Marker); if (File.Exists(f)) return File.ReadAllText(f).Trim(); } catch { }
            return "?";
        }

        static void WriteMarker(string dir, string version)
        {
            Directory.CreateDirectory(dir);
            File.WriteAllText(Path.Combine(dir, Marker), version ?? "", new UTF8Encoding(false));
        }

        // ------------------------------------------------------------------------------------ install

        public static string Install(string client, Options o, Action<string, long, long> report)
        {
            var done = new List<string>();
            string downloads = Path.Combine(client, ".afk-voices-downloads");
            Directory.CreateDirectory(downloads);
            try
            {
                if (!o.Quest && !o.Companion)
                {
                    RemoveDir(AddOn(client, "LivingVoices"), done);
                    RemoveDir(AddOn(client, "CompanionVoice"), done);
                    if (File.Exists(PluginFile(client))) { File.Delete(PluginFile(client)); done.Add("Plugins\\LivingVoices64.dll " + L.T("removed")); }
                    return string.Join("\n", done);
                }

                // the engine plugin and the add-on fork: always, small
                var plugin = LatestRelease(PluginRepo, n => n.StartsWith("CoA64-Voices-", StringComparison.OrdinalIgnoreCase) && n.EndsWith(".zip", StringComparison.OrdinalIgnoreCase));
                string pluginZip = Fetch(plugin, plugin.Assets[0], downloads, report);
                // The game always runs the newest release exe (races, plugins, HD on any renderer, Lumenveil host);
                // every part of it stays idle when unused. Install it as AFK64.exe also next to an older CoA64.exe:
                // the launcher starts AFK64.exe whenever it is there. A player's Visuals.txt choice is kept.
                string host = PluginHost(client);
                if (host == null || !SameExe(client, pluginZip, CoaClientExe.Afk))
                    done.Add(InstallExe(client, pluginZip, CoaClientExe.Afk));
                else
                    using (var zip = ZipFile.OpenRead(pluginZip)) // the prefetch list travels independently of the exe
                        InstallRetailData(client, zip);
                WriteExeMarker(client, plugin.Tag);

                if (o.Companion)
                {
                    var cv = LatestRelease(CompanionRepo, n => n.StartsWith("CompanionVoice", StringComparison.OrdinalIgnoreCase) && n.EndsWith(".zip", StringComparison.OrdinalIgnoreCase)
                                                           && n.IndexOf("src", StringComparison.OrdinalIgnoreCase) < 0);
                    string target = AddOn(client, "CompanionVoice");
                    if (Look(client).Companion != cv.Tag)
                    {
                        string cvZip = Fetch(cv, cv.Assets[0], downloads, report);
                        report(L.T("Unpacking the Companion Voice engine and voices ..."), 0, 0);
                        ExtractAddOn(cvZip, "CompanionVoice", target, null);
                        WriteMarker(target, cv.Tag);
                        TryDelete(cvZip);
                        done.Add(L.F("Companion Voice {0}: speech engine and voices", cv.Tag));
                    }
                    // the fork's Lua over upstream's; upstream's voice list stays, it belongs to its voices folder
                    ExtractAddOn(pluginZip, "CompanionVoice", target, rel => rel != "Voices.lua" || !File.Exists(Path.Combine(target, "Voices.lua")));
                    WriteDefaults(target, o);
                    done.Add(L.T("Companion Voice add-on (party, whisper, say, yell) with the settings of this page"));
                }
                else RemoveDir(AddOn(client, "CompanionVoice"), done);

                if (o.Quest)
                {
                    var lv = LatestRelease(QuestRepo, n => n.EndsWith("-part1.zip", StringComparison.OrdinalIgnoreCase) || n.EndsWith("-part2.zip", StringComparison.OrdinalIgnoreCase));
                    string target = AddOn(client, "LivingVoices");
                    if (Look(client).Quest != lv.Tag)
                    {
                        foreach (var asset in lv.Assets.OrderBy(a => a.Name, StringComparer.OrdinalIgnoreCase))
                        {
                            string zip = Fetch(lv, asset, downloads, report);
                            report(L.F("Unpacking {0} ...", asset.Name), 0, 0);
                            ExtractAddOn(zip, "LivingVoices", target, null);
                            TryDelete(zip);
                        }
                        WriteMarker(target, lv.Tag);
                        done.Add(L.F("Living Voices {0}: quest voice-over", lv.Tag));
                    }
                }
                else RemoveDir(AddOn(client, "LivingVoices"), done);

                report(L.T("Installing the voice plugin ..."), 0, 0);
                using (var zip = ZipFile.OpenRead(pluginZip))
                {
                    var entry = zip.Entries.FirstOrDefault(e => e.FullName.Replace('\\', '/').EndsWith("Plugins/LivingVoices64.dll", StringComparison.OrdinalIgnoreCase));
                    if (entry == null) throw new InvalidOperationException(L.T("The voice plugin is missing from its release."));
                    Directory.CreateDirectory(Path.GetDirectoryName(PluginFile(client)));
                    string tmp = PluginFile(client) + ".new";
                    entry.ExtractToFile(tmp, true);
                    if (File.Exists(PluginFile(client))) File.Delete(PluginFile(client));
                    File.Move(tmp, PluginFile(client));
                }
                WriteMarker(Path.GetDirectoryName(PluginFile(client)), plugin.Tag);
                TryDelete(pluginZip);
                done.Add(L.F("Voice plugin {0} (Plugins\\LivingVoices64.dll)", plugin.Tag));
            }
            finally
            {
                try { if (!Directory.EnumerateFileSystemEntries(downloads).Any()) Directory.Delete(downloads); } catch { }
            }
            return string.Join("\n", done);
        }

        /// <summary>The game's AFK64.exe is byte for byte the release's client, and Lumenveil's engine and choice are in place.</summary>
        static bool SameExe(string client, string pluginZip, string targetName = CoaClientExe.Afk)
        {
            try
            {
                string game = Path.Combine(client, targetName);
                if (!File.Exists(game)) return false;
                if (!File.Exists(Path.Combine(client, LumenveilDll))) return false;
                if (!File.Exists(Path.Combine(client, VisualsFile))) return false;
                using (var zip = ZipFile.OpenRead(pluginZip))
                {
                    var exe = zip.Entries.FirstOrDefault(e => e.FullName.Replace('\\', '/').Equals("CoA64/CoA64.exe", StringComparison.OrdinalIgnoreCase));
                    if (exe == null) return true;
                    if (!SameShaders(client, zip)) return false;
                    if (!SameGraphicsData(client, zip)) return false;
                    if (exe.Length != new FileInfo(game).Length) return false;
                    using (var a = exe.Open())
                    using (var b = File.OpenRead(game))
                    {
                        var x = new byte[1 << 16]; var y = new byte[1 << 16];
                        while (true)
                        {
                            int n = ReadFull(a, x), m = ReadFull(b, y);
                            if (n != m) return false;
                            if (n == 0) return true;
                            for (int k = 0; k < n; k++) if (x[k] != y[k]) return false;
                        }
                    }
                }
            }
            catch { return true; }
        }

        /// <summary>The game folder's VulkanShaders\manifest.txt is the release's (true when the release has none).</summary>
        static bool SameShaders(string client, ZipArchive zip)
        {
            var manifest = zip.Entries.FirstOrDefault(e => e.FullName.Replace('\\', '/').Equals("CoA64/" + ShaderFolder + "/manifest.txt", StringComparison.OrdinalIgnoreCase));
            if (manifest == null) return true;
            string set = Path.Combine(client, ShaderFolder);
            string kept = ClientShaders.ReleaseManifest(client);
            string live = Path.Combine(set, "manifest.txt");
            if (!File.Exists(kept) || !File.Exists(live)) return false;
            byte[] release;
            using (var s = manifest.Open())
            using (var m = new MemoryStream())
            {
                s.CopyTo(m);
                release = m.ToArray();
            }
            if (!File.ReadAllBytes(kept).AsSpan().SequenceEqual(release)) return false;
            // The live list is the release's plus the game's own translations (ClientShaders appends); anything else,
            // such as the CoA Custom package's set copied over it, tears Azeroth Remastered's models.
            int body = release.Length;
            while (body > 0 && (release[body - 1] == '\n' || release[body - 1] == '\r')) body--;
            byte[] head = new byte[body];
            using (var f = File.OpenRead(live))
                if (ReadFull(f, head) != body) return false;
            if (!head.AsSpan().SequenceEqual(release.AsSpan(0, body))) return false;
            string prefix = "CoA64/" + ShaderFolder + "/";
            foreach (var e in zip.Entries)
            {
                string name = e.FullName.Replace('\\', '/');
                if (!name.StartsWith(prefix, StringComparison.OrdinalIgnoreCase) || e.Length == 0 || e == manifest) continue;
                string file = Path.Combine(set, name.Substring(prefix.Length).Replace('/', Path.DirectorySeparatorChar));
                if (!File.Exists(file) || new FileInfo(file).Length != e.Length) return false;
            }
            return true;
        }

        /// <summary>Puts the release's VulkanShaders in the game folder; the manifest last, so a broken copy is redone.</summary>
        static int InstallShaders(string client, ZipArchive zip)
        {
            string prefix = "CoA64/" + ShaderFolder + "/";
            var entries = zip.Entries.Where(e => e.FullName.Replace('\\', '/').StartsWith(prefix, StringComparison.OrdinalIgnoreCase) && e.Length > 0).ToList();
            if (entries.Count == 0) return 0;
            string root = Path.GetFullPath(Path.Combine(client, ShaderFolder));
            ZipArchiveEntry manifest = null;
            foreach (var e in entries)
            {
                string rel = e.FullName.Replace('\\', '/').Substring(prefix.Length);
                if (rel.Equals("manifest.txt", StringComparison.OrdinalIgnoreCase)) { manifest = e; continue; }
                string target = Path.GetFullPath(Path.Combine(root, rel.Replace('/', Path.DirectorySeparatorChar)));
                if (!target.StartsWith(root + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase)) continue;
                Directory.CreateDirectory(Path.GetDirectoryName(target));
                e.ExtractToFile(target, true);
            }
            if (manifest != null)
            {
                Directory.CreateDirectory(root);
                manifest.ExtractToFile(ClientShaders.ReleaseManifest(client), true);
                manifest.ExtractToFile(Path.Combine(root, "manifest.txt"), true);
                ClientShaders.Reset(client);
            }
            return entries.Count;
        }

        static IEnumerable<KeyValuePair<ZipArchiveEntry, string>> GraphicsDataEntries(ZipArchive zip)
        {
            foreach (var e in zip.Entries)
            {
                string name = e.FullName.Replace('\\', '/');
                if (e.Length == 0 || !name.StartsWith("CoA64/", StringComparison.OrdinalIgnoreCase)) continue;
                string rel = name.Substring(6);
                if (DataFolders.Any(f => rel.StartsWith(f + "/", StringComparison.OrdinalIgnoreCase)))
                    yield return new KeyValuePair<ZipArchiveEntry, string>(e, rel);
            }
        }

        /// <summary>Every graphics data file of the release is in the game folder at its size.</summary>
        static bool SameGraphicsData(string client, ZipArchive zip)
        {
            foreach (var kv in GraphicsDataEntries(zip))
            {
                string local = Path.Combine(client, kv.Value.Replace('/', Path.DirectorySeparatorChar));
                if (!File.Exists(local) || new FileInfo(local).Length != kv.Key.Length) return false;
            }
            return true;
        }

        /// <summary>Puts the release's forever_data\ and DBFilesClient\*.cdbc in the game folder.</summary>
        static int InstallGraphicsData(string client, ZipArchive zip)
        {
            string root = Path.GetFullPath(client);
            int n = 0;
            foreach (var kv in GraphicsDataEntries(zip))
            {
                string target = Path.GetFullPath(Path.Combine(root, kv.Value.Replace('/', Path.DirectorySeparatorChar)));
                if (!target.StartsWith(root.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase)) continue;
                Directory.CreateDirectory(Path.GetDirectoryName(target));
                try { CoaUninstall.Capture(target); } catch { }
                string tmp = target + ".new";
                kv.Key.ExtractToFile(tmp, true);
                if (File.Exists(target)) File.Delete(target);
                File.Move(tmp, target);
                n++;
            }
            return n;
        }

        /// <summary>The housing prefetch list and the full retail race map that travel with the exe.</summary>
        static int InstallRetailData(string client, ZipArchive zip)
        {
            var files = new[]
            {
                ("CoA64/RetailPrefetch.txt", "RetailPrefetch.txt"),
                ("CoA64/Data/Retail/RetailRaces.csv", Path.Combine("Data", "Retail", "RetailRaces.csv"))
            };
            int n = 0;
            foreach (var (entryName, relative) in files)
            {
                var e = zip.Entries.FirstOrDefault(x => x.FullName.Replace('\\', '/').Equals(entryName, StringComparison.OrdinalIgnoreCase));
                if (e == null) continue;
                string target = Path.Combine(client, relative);
                Directory.CreateDirectory(Path.GetDirectoryName(target));
                try { CoaUninstall.Capture(target); } catch { }
                string tmp = target + ".new";
                e.ExtractToFile(tmp, true);
                if (File.Exists(target)) File.Delete(target);
                File.Move(tmp, target);
                n++;
            }
            return n;
        }

        static int ReadFull(Stream s, byte[] buffer)
        {
            int n = 0, got;
            while (n < buffer.Length && (got = s.Read(buffer, n, buffer.Length - n)) > 0) n += got;
            return n;
        }

        /// <summary>Puts the newest release's AFK64.exe, Lumenveil64.dll and Visuals.txt in place when any of them is missing
        /// or the exe is another one (CoA setup, HD pack page, no voices needed).</summary>
        public static string EnsureNewestExe(string client, Action<string, long, long> report, string targetName = CoaClientExe.Afk)
        {
            string downloads = Path.Combine(client, ".afk-voices-downloads");
            Directory.CreateDirectory(downloads);
            try
            {
                var plugin = LatestRelease(PluginRepo, n => n.StartsWith("CoA64-Voices-", StringComparison.OrdinalIgnoreCase) && n.EndsWith(".zip", StringComparison.OrdinalIgnoreCase));
                string pluginZip = Fetch(plugin, plugin.Assets[0], downloads, report);
                try
                {
                    bool sameExe = SameExe(client, pluginZip, targetName);
                    string done = sameExe ? null : InstallExe(client, pluginZip, targetName);
                    if (sameExe)
                        using (var zip = ZipFile.OpenRead(pluginZip)) // the prefetch list travels independently of the exe
                            InstallRetailData(client, zip);
                    string voices = RefreshVoices(client, pluginZip);
                    if (voices != null) done = done == null ? voices : done + "\n" + voices;
                    if (targetName == CoaClientExe.Afk) WriteExeMarker(client, plugin.Tag);
                    string data = ClientAzerothRemastered.Ensure(client, ClientVisuals.Read(client) == ClientVisuals.AzerothRemastered, report);
                    if (data != null) done = done == null ? data : done + "\n" + data;
                    string shaders = ClientShaders.Ensure(client, report);
                    if (shaders != null) done = done == null ? shaders : done + "\n" + shaders;
                    return done;
                }
                finally { TryDelete(pluginZip); }
            }
            finally
            {
                try { if (!Directory.EnumerateFileSystemEntries(downloads).Any()) Directory.Delete(downloads); } catch { }
            }
        }

        /// <summary>The voice plugin and the Companion Voice add-on of the same release, when the game has them and they are
        /// other ones. Only the exe was renewed before: the players' pack then handed out the voices of the day they were
        /// installed (every NPC male, no Spoken Players voices), over newer ones in a player's game. The settings
        /// (AFKDefaults.lua) and upstream's voice list (Voices.lua) stay. Null when there was nothing to do.</summary>
        static string RefreshVoices(string client, string pluginZip)
        {
            string plugin = PluginFile(client), addon = AddOn(client, "CompanionVoice");
            bool companion = File.Exists(Path.Combine(addon, "CompanionVoice.toc"));
            if (!companion && !File.Exists(plugin)) return null;
            const string key = "Interface/AddOns/CompanionVoice/";
            int count = 0;
            using (var zip = ZipFile.OpenRead(pluginZip))
                foreach (var e in zip.Entries)
                {
                    string full = e.FullName.Replace('\\', '/');
                    string target = null;
                    if (full.EndsWith("Plugins/LivingVoices64.dll", StringComparison.OrdinalIgnoreCase)) target = plugin;
                    else if (companion && !full.EndsWith("/"))
                    {
                        int at = full.IndexOf(key, StringComparison.OrdinalIgnoreCase);
                        string rel = at < 0 ? "" : full.Substring(at + key.Length);
                        if (rel.Length == 0 || rel.Split('/').Any(p => p == "..")) continue;
                        target = Path.Combine(addon, rel.Replace('/', Path.DirectorySeparatorChar));
                        if ((rel.Equals("AFKDefaults.lua", StringComparison.OrdinalIgnoreCase) || rel.Equals("Voices.lua", StringComparison.OrdinalIgnoreCase)) && File.Exists(target)) continue;
                    }
                    if (target == null || SameBytes(e, target)) continue;
                    Directory.CreateDirectory(Path.GetDirectoryName(target));
                    string tmp = target + ".new";
                    e.ExtractToFile(tmp, true);
                    if (File.Exists(target)) File.Delete(target);
                    File.Move(tmp, target);
                    count++;
                }
            return count == 0 ? null : L.T("Voices: the plugin and the Companion Voice add-on of the newest release");
        }

        static bool SameBytes(ZipArchiveEntry e, string file)
        {
            if (!File.Exists(file) || new FileInfo(file).Length != e.Length) return false;
            using (var a = e.Open())
            using (var m = new MemoryStream())
            {
                a.CopyTo(m);
                return m.ToArray().SequenceEqual(File.ReadAllBytes(file));
            }
        }

        /// <summary>The release's AFK64.exe, XvidDecoder.dll, Lumenveil64.dll and Visuals.txt. An exe of the same name stays
        /// as .afk-backup; Visuals.txt keeps a choice the player already made. CoA Custom 2.0 names its own client
        /// CoACustomRace.exe, so the same build can also be written under that name.</summary>
        static string InstallExe(string client, string pluginZip, string targetName = CoaClientExe.Afk)
        {
            using (var zip = ZipFile.OpenRead(pluginZip))
            {
                var exe = zip.Entries.FirstOrDefault(e => e.FullName.Replace('\\', '/').Equals("CoA64/CoA64.exe", StringComparison.OrdinalIgnoreCase));
                if (exe == null)
                    throw new InvalidOperationException(L.T("This game folder has no CoA64 client that loads plugins (Plugins\\*.dll). Voices need that CoA64 build."));
                string built = null;
                var ver = zip.Entries.FirstOrDefault(e => e.FullName.Replace('\\', '/').Equals("CoA64/COA-CUSTOM-VERSION.txt", StringComparison.OrdinalIgnoreCase));
                if (ver != null) using (var r = new StreamReader(ver.Open())) built = r.ReadToEnd().Trim();
                foreach (var e in new[] { exe, zip.Entries.FirstOrDefault(x => x.FullName.Replace('\\', '/').Equals("CoA64/XvidDecoder.dll", StringComparison.OrdinalIgnoreCase)) })
                {
                    if (e == null) continue;
                    string name = e == exe ? targetName : e.Name;
                    string target = Path.Combine(client, name);
                    // CoA Custom's client_root has its own XvidDecoder.dll (a small proxy); keep it. The release's
                    // larger copy is only for a game folder that has none, and overwriting it made the CoA setup's
                    // final size check fail ("CoA package file is incomplete ... XvidDecoder.dll").
                    if (e != exe && File.Exists(target)) continue;
                    string backup = target + ".afk-backup";
                    try { if (File.Exists(target) && !File.Exists(backup)) File.Copy(target, backup); } catch { }
                    try { CoaUninstall.Capture(target); } catch { }
                    string tmp = target + ".new";
                    e.ExtractToFile(tmp, true);
                    if (File.Exists(target)) File.Delete(target);
                    File.Move(tmp, target);
                }

                // Lumenveil's engine and the standard choice travel with the AFK exe. Visuals.txt keeps a choice the
                // player already made; a fresh install gets Lumenveil (1).
                foreach (string extra in new[] { LumenveilDll, VisualsFile })
                {
                    var e = zip.Entries.FirstOrDefault(x => x.FullName.Replace('\\', '/').Equals("CoA64/" + extra, StringComparison.OrdinalIgnoreCase));
                    if (e == null) continue;
                    string target = Path.Combine(client, extra);
                    if (extra == VisualsFile && File.Exists(target)) continue;
                    string backup = target + ".afk-backup";
                    try { if (File.Exists(target) && !File.Exists(backup)) File.Copy(target, backup); } catch { }
                    try { CoaUninstall.Capture(target); } catch { }
                    string tmp = target + ".new";
                    e.ExtractToFile(tmp, true);
                    if (File.Exists(target)) File.Delete(target);
                    File.Move(tmp, target);
                }

                string visuals = Path.Combine(client, VisualsFile);
                if (!File.Exists(visuals)) File.WriteAllText(visuals, VisualsDefault);
                InstallShaders(client, zip);
                InstallGraphicsData(client, zip);
                InstallRetailData(client, zip);
                // The CoA Custom package's CoAVolFog.ini has Overlay=0; keep Ctrl+F7 and the other keys working.
                if (ClientVisuals.Read(client) == ClientVisuals.Lumenveil) ClientVisuals.EnableOverlay(client);
                string line = L.F("{0} that loads plugins (yours is kept as {0}.afk-backup)", targetName);
                string have = null;
                try { string pkg = Settings.CoaPackage; if (!string.IsNullOrEmpty(pkg)) have = CoaSetup.ReadVersion(Path.Combine(CoaSetup.PackageForPlayers() ?? pkg, "manifest.json")); } catch { }
                if (!string.IsNullOrEmpty(built) && !string.IsNullOrEmpty(have) && built != have)
                    line += "\n" + L.F("Note: this CoA64.exe was built for CoA Custom {0}, your package is {1}. If the game misbehaves, put {2}.afk-backup back and wait for a matching voices release.", built, have, targetName);
                return line;
            }
        }

        /// <summary>Only the settings file, when nothing has to be downloaded.</summary>
        public static bool WriteDefaultsOnly(string client, Options o)
        {
            string target = AddOn(client, "CompanionVoice");
            if (!File.Exists(Path.Combine(target, "CompanionVoice.toc"))) return false;
            WriteDefaults(target, o);
            return true;
        }

        static void WriteDefaults(string addon, Options o)
        {
            Func<bool, string> b = x => x ? "true" : "false";
            var ci = CultureInfo.InvariantCulture;
            var sb = new StringBuilder();
            sb.AppendLine("-- Written by AFK Realm (Voices page). A new stamp applies these settings once; changes made in game stay until the page changes again.");
            sb.AppendLine("CompanionVoiceAFK = {");
            sb.AppendLine("  stamp = " + o.Stamp.ToString(ci) + ",");
            sb.AppendLine("  settings = {");
            sb.AppendLine("    party = " + b(o.Party) + ", whisper = " + b(o.Whisper) + ", say = " + b(o.Say) + ", yell = " + b(o.Yell) + ",");
            sb.AppendLine("    npcSay = " + b(o.NpcSay) + ", npcYell = " + b(o.NpcYell) + ", companionsOnly = " + b(o.CompanionsOnly) + ", quietInCombat = " + b(o.QuietInCombat) + ",");
            sb.AppendLine("    volume = " + (o.Volume / 100.0).ToString("0.##", ci) + ", speed = " + o.Speed.ToString("0.##", ci) + ", spoken = " + b(o.Spoken) + ",");
            sb.AppendLine("  },");
            sb.AppendLine("}");
            File.WriteAllText(Path.Combine(addon, "AFKDefaults.lua"), sb.ToString(), new UTF8Encoding(false));
        }

        /// <summary>Every file below ".../Interface/AddOns/name/" in the ZIP, into target. keep(rel) false skips a file.</summary>
        static void ExtractAddOn(string zipFile, string name, string target, Func<string, bool> keep)
        {
            string key = "Interface/AddOns/" + name + "/";
            int count = 0;
            using (var zip = ZipFile.OpenRead(zipFile))
                foreach (var e in zip.Entries)
                {
                    string full = e.FullName.Replace('\\', '/');
                    int at = full.IndexOf(key, StringComparison.OrdinalIgnoreCase);
                    if (at < 0 || full.EndsWith("/")) continue;
                    string rel = full.Substring(at + key.Length);
                    if (rel.Length == 0 || rel.Split('/').Any(p => p == "..") || (keep != null && !keep(rel))) continue;
                    string dest = Path.Combine(target, rel.Replace('/', Path.DirectorySeparatorChar));
                    Directory.CreateDirectory(Path.GetDirectoryName(dest));
                    e.ExtractToFile(dest, true);
                    count++;
                }
            if (count == 0) throw new InvalidOperationException(L.F("{0} has no Interface\\AddOns\\{1} folder.", Path.GetFileName(zipFile), name));
        }

        static void RemoveDir(string dir, List<string> done)
        {
            if (!Directory.Exists(dir)) return;
            Directory.Delete(dir, true);
            done.Add("Interface\\AddOns\\" + Path.GetFileName(dir) + " " + L.T("removed"));
        }

        static void TryDelete(string f) { try { File.Delete(f); } catch { } }

        static void WriteExeMarker(string client, string tag)
        {
            try { File.WriteAllText(Path.Combine(client, ExeMarker), tag ?? ""); } catch { }
        }

        /// <summary>The newest voices release tag when the game folder's AFK64.exe comes from an older one (or one
        /// AFK Realm did not record), else null. Asks GitHub once; null without internet or without AFK64.exe.</summary>
        public static string NewerExe(string client)
        {
            if (string.IsNullOrEmpty(client) || !File.Exists(Path.Combine(client, CoaClientExe.Afk))) return null;
            var plugin = LatestRelease(PluginRepo, n => n.StartsWith("CoA64-Voices-", StringComparison.OrdinalIgnoreCase) && n.EndsWith(".zip", StringComparison.OrdinalIgnoreCase));
            string have = null;
            try { string f = Path.Combine(client, ExeMarker); if (File.Exists(f)) have = File.ReadAllText(f).Trim(); } catch { }
            return string.Equals(have, plugin.Tag, StringComparison.OrdinalIgnoreCase) ? null : plugin.Tag;
        }

        // ------------------------------------------------------------------------------------ for the players

        /// <summary>The files players get from the owner's game: AFK64.exe (or the plugin-capable exe when it is not
        /// installed yet), Lumenveil64.dll, Visuals.txt, forever_data and the *.cdbc tables, the voice plugin and both voice add-ons as installed (with the
        /// owner's AFKDefaults.lua). Paths relative to the game folder.</summary>
        public static List<KeyValuePair<string, string>> PlayerFiles(string client)
        {
            var list = new List<KeyValuePair<string, string>>();
            if (string.IsNullOrEmpty(client) || !Directory.Exists(client)) return list;
            string afk = Path.Combine(client, CoaClientExe.Afk);
            string host = File.Exists(afk) ? afk : PluginHost(client);
            if (host == null) return list;
            list.Add(new KeyValuePair<string, string>(Path.GetFileName(host), host));
            foreach (string extra in new[] { LumenveilDll, VisualsFile, ClientVisuals.LumenveilIni })
            {
                string file = Path.Combine(client, extra);
                if (File.Exists(file)) list.Add(new KeyValuePair<string, string>(extra, file));
            }
            // The race map and prefetch list of AFK64.exe: the CoA Custom package's copies stay out of the ZIP (ExeOwnedFile).
            // Without the map a player's Worgen and Dracthyr had no second form, at the creation and in game.
            if (host == afk)
                foreach (string name in new[] { "Data/Retail/RetailRaces.csv", "RetailPrefetch.txt" })
                {
                    string file = Path.Combine(client, name.Replace('/', Path.DirectorySeparatorChar));
                    if (File.Exists(file)) list.Add(new KeyValuePair<string, string>(name, file));
                }
            // AFK64.exe's own VulkanShaders (Azeroth Remastered) go before the CoA Custom package's, so the players get ours.
            string shaders = Path.Combine(client, ShaderFolder);
            if (host == afk && File.Exists(Path.Combine(shaders, "manifest.txt")))
            {
                string root = Path.GetFullPath(shaders).TrimEnd('\\', '/') + Path.DirectorySeparatorChar;
                foreach (string f in Directory.GetFiles(shaders, "*", SearchOption.AllDirectories))
                {
                    string rel = Path.GetFullPath(f).Substring(root.Length).Replace('\\', '/');
                    if (rel.StartsWith("hd-pending/", StringComparison.OrdinalIgnoreCase)) continue;
                    // The owner's translation stamp: each player's launcher translates for its own archives.
                    if (rel.Equals(".afk-translated", StringComparison.OrdinalIgnoreCase)) continue;
                    list.Add(new KeyValuePair<string, string>(ShaderFolder + "/" + rel, f));
                }
            }
            // Azeroth Remastered's forever_data and Living Azeroth's tables travel with AFK64.exe.
            if (host == afk)
            {
                string fd = Path.Combine(client, "forever_data");
                if (Directory.Exists(fd))
                    foreach (string f in Directory.GetFiles(fd, "*", SearchOption.AllDirectories))
                        list.Add(new KeyValuePair<string, string>("forever_data/" + Path.GetFullPath(f).Substring(Path.GetFullPath(fd).TrimEnd('\\', '/').Length + 1).Replace('\\', '/'), f));
                string dbc = Path.Combine(client, "DBFilesClient");
                if (Directory.Exists(dbc))
                    foreach (string f in Directory.GetFiles(dbc, "*.cdbc"))
                        list.Add(new KeyValuePair<string, string>("DBFilesClient/" + Path.GetFileName(f), f));
            }
            string plugin = PluginFile(client);
            if (File.Exists(plugin)) list.Add(new KeyValuePair<string, string>("Plugins/LivingVoices64.dll", plugin));
            foreach (string name in new[] { "CompanionVoice", "LivingVoices" })
            {
                string dir = AddOn(client, name);
                if (!Directory.Exists(dir)) continue;
                string prefix = Path.GetFullPath(dir).TrimEnd('\\', '/') + Path.DirectorySeparatorChar;
                foreach (string f in Directory.GetFiles(dir, "*", SearchOption.AllDirectories))
                {
                    if (Path.GetFileName(f).Equals(Marker, StringComparison.OrdinalIgnoreCase)) continue;
                    list.Add(new KeyValuePair<string, string>("Interface/AddOns/" + name + "/" + Path.GetFullPath(f).Substring(prefix.Length).Replace('\\', '/'), f));
                }
            }
            return list;
        }

        /// <summary>Adds PlayerFiles to a ZIP being written. Returns the exe's name (or null when the game has none).</summary>
        public static string AddToZip(ZipArchive zip, string client, Action<string, int, int> progress, ISet<string> taken = null)
        {
            var files = PlayerFiles(client);
            if (files.Count == 0) return null;
            int done = 0;
            foreach (var f in files)
            {
                if (progress != null) progress(L.F("Packing the voices ({0}/{1}) ...", done + 1, files.Count), done, files.Count);
                done++;
                if (taken != null && !taken.Add(f.Key)) continue;
                bool packed = f.Key.EndsWith(".MPQ", StringComparison.OrdinalIgnoreCase) || f.Key.EndsWith(".mp3", StringComparison.OrdinalIgnoreCase);
                zip.CreateEntryFromFile(f.Value, f.Key, packed ? CompressionLevel.NoCompression : CompressionLevel.Optimal);
            }
            return files[0].Key;
        }

        /// <summary>
        /// Rewrites a finished client pack into a complete one: its own entries first (module add-ons and the AFK client
        /// patch win), then the voices with the owner's CoA64.exe, then the CoA Custom package's client part when a
        /// package folder is given. Streams, so a ZIP of several GB never sits in memory as ZipArchiveMode.Update would.
        /// Returns false (and leaves the ZIP alone) when there is nothing to add.
        /// </summary>
        public static bool AppendToZipFile(string zipFile, string client, Action<string, int, int> progress, string package = null,
            ISet<string> withheld = null)
        {
            bool voices = PlayerFiles(client).Count > 0;
            var hd = ClientHd.PlayerFiles(client);
            if (!voices && package == null && hd.Count == 0) return false;
            string temp = zipFile + ".full";
            if (File.Exists(temp)) File.Delete(temp);
            try
            {
                using (var source = ZipFile.OpenRead(zipFile))
                using (var target = ZipFile.Open(temp, ZipArchiveMode.Create))
                {
                    var taken = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                    foreach (var e in source.Entries)
                    {
                        string name = e.FullName.Replace('\\', '/');
                        if (name.EndsWith("/") || !taken.Add(name)) continue;
                        bool stored = name.EndsWith(".MPQ", StringComparison.OrdinalIgnoreCase) || name.EndsWith(".exe", StringComparison.OrdinalIgnoreCase);
                        var copy = target.CreateEntry(name, stored ? CompressionLevel.NoCompression : CompressionLevel.Optimal);
                        copy.LastWriteTime = e.LastWriteTime;
                        using (var from = e.Open())
                        using (var to = copy.Open())
                            from.CopyTo(to);
                    }
                    if (voices) AddToZip(target, client, progress, taken);
                    // the HD pack and LuxVelum: the players' launcher fetches them only when a player switches them on
                    int n = 0;
                    foreach (var f in hd)
                    {
                        if (progress != null) progress(L.F("Packing the HD pack ({0}/{1}) ...", ++n, hd.Count), n, hd.Count);
                        if (!taken.Add(f.Key)) continue;
                        bool stored = f.Key.EndsWith(".MPQ", StringComparison.OrdinalIgnoreCase) || f.Key.EndsWith(".mp3", StringComparison.OrdinalIgnoreCase);
                        target.CreateEntryFromFile(f.Value, f.Key, stored ? CompressionLevel.NoCompression : CompressionLevel.Optimal);
                    }
                    if (package != null) CoaSetup.AddPackageClientToZip(target, package, client, taken, progress, withheld);
                }
                File.Delete(zipFile);
                File.Move(temp, zipFile);
            }
            catch
            {
                try { if (File.Exists(temp)) File.Delete(temp); } catch { }
                throw;
            }
            return true;
        }

        // ------------------------------------------------------------------------------------ GitHub releases

        // sahnetee's Spoken Players voicepack: SAPI voices (one per people and sex), installed by its own setup. Companion
        // Voice speaks with them when they are there; we only fetch and start the setup, never ship the voices.
        public const string SpokenSetupUrl = "https://spokenplayers.sahnet.ee/download/SpokenPlayersVoicepack-Setup.exe";
        public const string SpokenPage = "https://spokenplayers.sahnet.ee";

        /// <summary>How many Spoken Players voices Windows has (0: the voicepack is not installed).</summary>
        public static int SpokenVoices()
        {
            if (Environment.OSVersion.Platform != PlatformID.Win32NT) return 0;
            try
            {
                using (var hk = Microsoft.Win32.RegistryKey.OpenBaseKey(Microsoft.Win32.RegistryHive.LocalMachine, Microsoft.Win32.RegistryView.Registry64))
                using (var k = hk.OpenSubKey(@"SOFTWARE\Microsoft\Speech\Voices\Tokens"))
                    return k == null ? 0 : k.GetSubKeyNames().Count(n => n.StartsWith("SpokenPlayers_", StringComparison.OrdinalIgnoreCase));
            }
            catch { return 0; }
        }

        /// <summary>Downloads the voicepack's setup and starts it (it asks for administrator rights and lets the player
        /// pick the races). Returns once the setup has closed.</summary>
        public static string InstallSpoken(Action<string, long, long> report)
        {
            string dir = Path.Combine(Path.GetTempPath(), Product.FileStem);
            Directory.CreateDirectory(dir);
            string setup = Path.Combine(dir, "SpokenPlayersVoicepack-Setup.exe");
            var rel = new Release { Tag = "Spoken Players" };
            var asset = new Asset { Name = Path.GetFileName(setup), Url = SpokenSetupUrl, Size = 0 };
            if (File.Exists(setup)) File.Delete(setup);
            Fetch(rel, asset, dir, report);
            report(L.T("The Spoken Players setup is open: choose your game and races there."), 0, 0);
            var psi = new System.Diagnostics.ProcessStartInfo(setup) { UseShellExecute = true, Verb = "runas" };
            using (var p = System.Diagnostics.Process.Start(psi)) { if (p != null) p.WaitForExit(); }
            int n = SpokenVoices();
            return n > 0 ? L.F("Spoken Players voicepack: {0} voices installed.", n) : L.T("The Spoken Players voicepack was not installed.");
        }

        internal sealed class Asset { public string Name, Url; public long Size; }
        internal sealed class Release { public string Tag; public List<Asset> Assets = new List<Asset>(); }

        static HttpWebRequest Request(string url, int timeout)
        {
            try { ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072; } catch { }
            var req = (HttpWebRequest)WebRequest.Create(url);
            req.UserAgent = Product.FileStem;
            string token = Settings.GitHubTokenActive;
            if (!string.IsNullOrEmpty(token) && url.StartsWith("https://api.github.com/", StringComparison.Ordinal)) req.Headers["Authorization"] = "token " + token;
            req.Timeout = timeout;
            req.ReadWriteTimeout = Math.Max(timeout, 60000);
            return req;
        }

        static string ReadText(string url)
        {
            using (var resp = (HttpWebResponse)Request(url, 30000).GetResponse())
            using (var reader = new StreamReader(resp.GetResponseStream(), Encoding.UTF8))
                return reader.ReadToEnd();
        }

        internal static Release LatestRelease(string repo, Func<string, bool> wanted)
        {
            string json;
            string url = "https://api.github.com/repos/" + repo + "/releases/latest";
            try { json = ReadText(url); }
            catch (WebException ex) when (Settings.GitHubTokenActive != null && ex.Response is HttpWebResponse r &&
                (r.StatusCode == HttpStatusCode.Unauthorized || r.StatusCode == HttpStatusCode.Forbidden || r.StatusCode == HttpStatusCode.BadRequest))
            {
                // an outdated or mistyped GitHub token (the modules page): the release is public, so once more without it
                Settings.RefuseGitHubToken(Settings.GitHubTokenActive);
                json = ReadText(url);
            }
            var rel = new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.DeserializeObject(json) as Dictionary<string, object>;
            object v;
            var found = new Release { Tag = rel != null && rel.TryGetValue("tag_name", out v) ? Convert.ToString(v) : "" };
            if (rel != null && rel.TryGetValue("assets", out v) && v is object[])
                foreach (var raw in (object[])v)
                {
                    var a = raw as Dictionary<string, object>;
                    if (a == null) continue;
                    string name = a.TryGetValue("name", out v) ? Convert.ToString(v) : "";
                    if (!wanted(name)) continue;
                    long size; long.TryParse(a.TryGetValue("size", out v) ? Convert.ToString(v) : "0", out size);
                    found.Assets.Add(new Asset { Name = name, Size = size, Url = a.TryGetValue("browser_download_url", out v) ? Convert.ToString(v) : "" });
                }
            if (found.Assets.Count == 0) throw new InvalidOperationException(L.F("The newest release of {0} has no file to install.", repo));
            return found;
        }

        /// <summary>A release file into downloads, resumed where an earlier attempt stopped.</summary>
        internal static string Fetch(Release rel, Asset asset, string downloads, Action<string, long, long> report)
        {
            string target = Path.Combine(downloads, asset.Name);
            if (File.Exists(target) && new FileInfo(target).Length == asset.Size) return target;
            string part = target + ".part";
            for (int attempt = 0; ; attempt++)
            {
                long have = File.Exists(part) ? new FileInfo(part).Length : 0;
                if (asset.Size > 0 && have > asset.Size) { File.Delete(part); have = 0; }
                try
                {
                    if (asset.Size == 0 || have < asset.Size)
                    {
                        var req = Request(asset.Url, 30000);
                        if (have > 0) req.AddRange(have);
                        using (var resp = (HttpWebResponse)req.GetResponse())
                        {
                            if (have > 0 && resp.StatusCode == HttpStatusCode.OK) have = 0;
                            using (var src = resp.GetResponseStream())
                            using (var dst = new FileStream(part, have > 0 ? FileMode.Append : FileMode.Create, FileAccess.Write))
                            {
                                var buffer = new byte[256 * 1024];
                                long done = have;
                                int n;
                                while ((n = src.Read(buffer, 0, buffer.Length)) > 0)
                                {
                                    dst.Write(buffer, 0, n);
                                    done += n;
                                    report(L.F("Downloading {0} ({1}) ...", asset.Name, rel.Tag), done, asset.Size);
                                }
                            }
                        }
                    }
                    if (asset.Size > 0 && new FileInfo(part).Length != asset.Size) throw new IOException(L.F("{0} arrived incomplete.", asset.Name));
                    if (File.Exists(target)) File.Delete(target);
                    File.Move(part, target);
                    return target;
                }
                catch (Exception) when (attempt < 2) { }
            }
        }
    }
}

