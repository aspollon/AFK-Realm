using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;

namespace CoAInstaller
{
    /// <summary>
    /// Seamless Sea's client files (mod-seamless-sea): the sea maps, the world map and minimap at sea and the ship data,
    /// about 850 MB of Patch-ZZZ...Seamless*.MPQ. They are built once from a CoA client with the module's tools and
    /// published as files of its newest GitHub release; AFK Realm puts them into the owner's game while the module is
    /// installed, and the player ZIP and AFK Client carry them on from there (RegistrationPortal.PatchFiles).
    /// </summary>
    static class SeamlessClient
    {
        const string Module = "mod-seamless-sea";
        const string Repo = "aspollon/mod-seamless-sea";
        const string Record = "seamless-release.txt";
        static readonly Regex Archive = new Regex(@"^Patch-Z{31,32}Seamless[A-Za-z]*\.MPQ$", RegexOptions.IgnoreCase);

        public static bool IsArchive(string name) { return Archive.IsMatch(name ?? ""); }

        static bool Installed(Install inst)
        {
            try { return Directory.Exists(Path.Combine(ModuleCatalog.ModulesDir(inst), Module)); }
            catch { return false; }
        }

        /// <summary>The release's files into the game's Data folder, or out again when the module is gone. One line, or "".</summary>
        public static string Ensure(Install inst, string client, Action<string, long, long> report)
        {
            if (string.IsNullOrWhiteSpace(client)) return "";
            string data = Path.Combine(client, "Data");
            if (!Directory.Exists(data)) return "";
            if (report == null) report = (t, a, b) => { };
            if (!Installed(inst)) return Remove(data);

            ClientVoices.Release rel;
            try { rel = ClientVoices.LatestRelease(Repo, IsArchive); }
            catch (Exception e)
            {
                return Directory.GetFiles(data).Any(f => IsArchive(Path.GetFileName(f))) ? ""
                    : L.F("Seamless Sea's client files could not be fetched ({0}); the open sea is missing in your game until they are.", e.Message);
            }
            string record = Path.Combine(data, Record);
            string had = File.Exists(record) ? File.ReadAllText(record).Trim() : "";
            var wanted = new HashSet<string>(rel.Assets.Select(a => a.Name), StringComparer.OrdinalIgnoreCase);
            bool current = had == rel.Tag && rel.Assets.All(a =>
            {
                var f = new FileInfo(Path.Combine(data, a.Name));
                return f.Exists && f.Length == a.Size;
            });
            if (current) return "";

            string downloads = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "AFK Realm", "seamless", rel.Tag);
            Directory.CreateDirectory(downloads);
            int copied = 0;
            foreach (var asset in rel.Assets)
            {
                string target = Path.Combine(data, asset.Name);
                var f = new FileInfo(target);
                if (f.Exists && f.Length == asset.Size && had == rel.Tag) continue;
                string file = ClientVoices.Fetch(rel, asset, downloads, report);
                File.Copy(file, target, true);
                copied++;
            }
            // archives of an older release that the new one no longer has
            foreach (string old in Directory.GetFiles(data).Where(f => IsArchive(Path.GetFileName(f)) && !wanted.Contains(Path.GetFileName(f))))
                try { File.Delete(old); } catch { }
            File.WriteAllText(record, rel.Tag);
            foreach (string dir in Directory.GetDirectories(Path.GetDirectoryName(downloads)).Where(d => !Path.GetFileName(d).Equals(rel.Tag, StringComparison.OrdinalIgnoreCase)))
                try { Directory.Delete(dir, true); } catch { }
            return L.F("Seamless Sea {0}: {1} client files in your game", rel.Tag, copied);
        }

        static string Remove(string data)
        {
            int n = 0;
            foreach (string f in Directory.GetFiles(data).Where(f => IsArchive(Path.GetFileName(f))))
                try { File.Delete(f); n++; } catch { }
            try { File.Delete(Path.Combine(data, Record)); } catch { }
            return n > 0 ? L.F("Seamless Sea's client files removed ({0})", n) : "";
        }
    }
}
