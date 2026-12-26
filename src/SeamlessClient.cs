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
        // The ship tables laid over the client's own (MergeTables): read before AFK Realm's patch-ZZZZZZZZ, after CoA's.
        const string MergedName = "patch-ZZZZZZZY-SeamlessTables.MPQ";
        const string MergedStamp = "seamless-merged.txt";

        public static bool IsArchive(string name) { return Archive.IsMatch(name ?? "") || MergedName.Equals(name, StringComparison.OrdinalIgnoreCase); }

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
            var wanted = new HashSet<string>(rel.Assets.Select(a => a.Name), StringComparer.OrdinalIgnoreCase) { MergedName };
            bool current = had == rel.Tag && rel.Assets.All(a =>
            {
                var f = new FileInfo(Path.Combine(data, a.Name));
                return f.Exists && f.Length == a.Size;
            });
            if (current) return MergeTables(client, data, rel.Tag, Downloads(rel.Tag));

            string downloads = Downloads(rel.Tag);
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
            string merged = MergeTables(client, data, rel.Tag, downloads);
            return L.F("Seamless Sea {0}: {1} client files in your game", rel.Tag, copied) + (merged.Length > 0 ? "\n" + merged : "");
        }

        static string Downloads(string tag) { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "AFK Realm", "seamless", tag); }

        // Tables whose ship rows are added to the client's own; per table the fields that hold texts.
        static readonly Dictionary<string, int[]> Merged = new Dictionary<string, int[]>(StringComparer.OrdinalIgnoreCase)
        {
            { "CreatureDisplayInfo", new[] { 6, 7, 8, 9 } },
            { "CreatureModelData", new[] { 2 } },
            { "Item", new int[0] },
            { "SpellVisual", new int[0] },
            { "Spell", Locales(136).Concat(Locales(153)).Concat(Locales(170)).Concat(Locales(187)).ToArray() },
            { "Achievement", Locales(4).Concat(Locales(21)).Concat(Locales(43)).ToArray() },
            { "Achievement_Category", Locales(2) },
            { "CharTitles", Locales(2).Concat(Locales(19)).ToArray() },
        };

        static int[] Locales(int first) { return Enumerable.Range(first, 16).ToArray(); }

        /// <summary>
        /// The ship archive carries whole tables (CreatureDisplayInfo, Spell, Item ...) cut from the CoA client it was built
        /// from. Read after everything else, they hid what a later CoA Custom added (2.0.8's Dreamtalon had no display and
        /// crashed the character creation) and AFK Realm's own patch. Those tables are hidden in the ship archive; the
        /// client's current table plus the ship rows it lacks go into MergedName, which AFK Realm's patch then builds on.
        /// Built again whenever the client's archives change. One line, or "".
        /// </summary>
        static string MergeTables(string client, string data, string tag, string downloads)
        {
            string target = Path.Combine(data, MergedName);
            var mine = Directory.GetFiles(data).Where(f => Archive.IsMatch(Path.GetFileName(f)))
                .OrderBy(f => Path.GetFileName(f), StringComparer.OrdinalIgnoreCase).ToList();
            // the ship rows from the downloaded copies: the tables are hidden in the game's
            var sources = mine.Select(f => { string d = Path.Combine(downloads, Path.GetFileName(f)); return File.Exists(d) ? d : f; }).ToList();
            var others = ClientPatch.ClientArchives(client).Where(f => !IsArchive(Path.GetFileName(f))).ToList();
            Func<string> stampNow = () => tag + "\n" + string.Join("\n", others.Concat(mine).Select(f => { var i = new FileInfo(f); return i.Name + "|" + i.Length + "|" + i.LastWriteTimeUtc.Ticks; }));
            string stamp = stampNow();
            string stampFile = Path.Combine(data, MergedStamp);
            if (File.Exists(target) && File.Exists(stampFile) && File.ReadAllText(stampFile) == stamp) return "";
            var files = new SortedDictionary<string, byte[]>(StringComparer.OrdinalIgnoreCase);
            int added = 0;
            using (var theirs = new RacePacker.Archives(others))
            {
                var ours = sources.Select(f => { try { return new MpqArchive(f); } catch { return null; } }).Where(a => a != null).ToList();
                try
                {
                    foreach (var table in Merged)
                    {
                        string name = "DBFilesClient\\" + table.Key + ".dbc";
                        var ship = ours.LastOrDefault(a => a.Contains(name));
                        byte[] baseBytes = theirs.Read(name);
                        // a table hidden in the game's archive with no downloaded copy left: keep the tables built before
                        if (ship == null && File.Exists(target) && sources.Any(f => f.StartsWith(data, StringComparison.OrdinalIgnoreCase))) return "";
                        if (ship == null || baseBytes == null) continue;
                        var b = DbcTable.Parse(baseBytes, table.Key);
                        var s = DbcTable.Parse(ship.Read(name), table.Key);
                        if (b.Fields != s.Fields || b.RecordSize != s.RecordSize) continue;
                        var have = new HashSet<uint>(b.Records.Select(r => b.Field(r, 0)));
                        int before = b.Records.Count;
                        foreach (var row in s.Records.Where(r => !have.Contains(s.Field(r, 0))))
                        {
                            var copy = (byte[])row.Clone();
                            foreach (int f in table.Value.Where(x => x < s.Fields))
                            {
                                string text = Text(s, s.Field(row, f));
                                b.SetField(copy, f, text.Length == 0 ? 0 : b.AddString(text));
                            }
                            b.Records.Add(copy);
                        }
                        added += b.Records.Count - before;
                        files[name] = b.ToBytes();
                    }
                }
                finally { foreach (var a in ours) a.Dispose(); }
            }
            if (files.Count == 0)
            {
                try { File.Delete(target); File.Delete(stampFile); } catch { }
                return "";
            }
            MpqArchive.Write(target + ".tmp", files);
            File.Copy(target + ".tmp", target, true);
            File.Delete(target + ".tmp");
            foreach (string f in mine) MpqArchive.Hide(f, files.Keys.ToList());
            File.WriteAllText(stampFile, stampNow());
            return L.F("Seamless Sea: its ship tables laid over the client's current ones ({0} rows added)", added);
        }

        static string Text(DbcTable t, uint at)
        {
            var bytes = t.Strings;
            if (at == 0 || at >= bytes.Length) return "";
            int end = (int)at;
            while (end < bytes.Length && bytes[end] != 0) end++;
            return System.Text.Encoding.UTF8.GetString(bytes, (int)at, end - (int)at);
        }

        static string Remove(string data)
        {
            int n = 0;
            foreach (string f in Directory.GetFiles(data).Where(f => IsArchive(Path.GetFileName(f))))
                try { File.Delete(f); n++; } catch { }
            try { File.Delete(Path.Combine(data, Record)); File.Delete(Path.Combine(data, MergedStamp)); } catch { }
            return n > 0 ? L.F("Seamless Sea's client files removed ({0})", n) : "";
        }
    }
}
