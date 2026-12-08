using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

namespace CoAInstaller
{
    /// <summary>
    /// Small, vetted database changes for the database editor's "Quick tweaks" tab. Before a tweak first changes a
    /// row, the statement that puts the row back is kept in afk_modules.tweak_undo, so "Reset" restores the original
    /// exactly. Active tweaks are applied again before every worldserver start, so a core update cannot undo them for good.
    /// </summary>
    static class QuickTweaks
    {
        public class Tweak
        {
            public string Id, Name, About, Input;      // Input: null (on/off), "text" or "number"
            public string Default; public int Min, Max;
            public Func<Install, string, string> Apply;    // value -> SQL that records the undo rows, then changes them
        }

        const string Undo = "afk_modules.tweak_undo", State = "afk_modules.tweaks";

        static int RealmId(Install inst) { return Conf.GetInt(inst.WorldConf, "RealmID", 1); }

        // Keeps the first original of every row: INSERT IGNORE, keyed by tweak and row.
        static string Keep(string id, string key, string selectRevert)
        {
            return "INSERT IGNORE INTO " + Undo + " (tweak, k, stmt) " + selectRevert.Replace("@T", MySql.Quote(id)).Replace("@K", key) + ";\n";
        }

        public static readonly Tweak[] All =
        {
            new Tweak
            {
                Id = "server-prefix", Name = "One [SERVER] in announcements",
                About = "Announcements (.announce, AFK's restart warnings) show [SERVER] twice: the core adds its own [SERVER] and the game client adds another. This removes the core's one.",
                Apply = (inst, v) =>
                    Keep("server-prefix", "CAST(entry AS CHAR)", "SELECT @T, @K, CONCAT('UPDATE acore_world.acore_string SET content_default = ', QUOTE(content_default), " +
                        "', locale_deDE = ', QUOTE(locale_deDE), ', locale_frFR = ', QUOTE(locale_frFR), ', locale_esES = ', QUOTE(locale_esES), " +
                        "', locale_esMX = ', QUOTE(locale_esMX), ', locale_ruRU = ', QUOTE(locale_ruRU), ', locale_zhCN = ', QUOTE(locale_zhCN), " +
                        "', locale_zhTW = ', QUOTE(locale_zhTW), ', locale_koKR = ', QUOTE(locale_koKR), ' WHERE entry = 3;') FROM acore_world.acore_string WHERE entry = 3") +
                    "UPDATE acore_world.acore_string SET content_default = '{}', locale_deDE = IF(locale_deDE IS NULL, NULL, '{}'), locale_frFR = IF(locale_frFR IS NULL, NULL, '{}'), " +
                    "locale_esES = IF(locale_esES IS NULL, NULL, '{}'), locale_esMX = IF(locale_esMX IS NULL, NULL, '{}'), locale_ruRU = IF(locale_ruRU IS NULL, NULL, '{}'), " +
                    "locale_zhCN = IF(locale_zhCN IS NULL, NULL, '{}'), locale_zhTW = IF(locale_zhTW IS NULL, NULL, '{}'), locale_koKR = IF(locale_koKR IS NULL, NULL, '{}') WHERE entry = 3;\n"
            },
            new Tweak
            {
                Id = "motd", Name = "Greeting after login", Input = "text", Default = "",
                About = "The message players see in the chat right after logging in (the message of the day). Leave the box empty for no greeting; a line break is written as @.",
                Apply = (inst, v) =>
                {
                    string realm = RealmId(inst).ToString(CultureInfo.InvariantCulture);
                    // No row of this realm yet: putting back means removing ours.
                    return "INSERT IGNORE INTO " + Undo + " (tweak, k, stmt) SELECT 'motd', '" + realm + "', COALESCE((SELECT CONCAT('REPLACE INTO acore_auth.motd (realmid, text) VALUES (" + realm +
                        ", ', QUOTE(text), ');') FROM acore_auth.motd WHERE realmid = " + realm + "), 'DELETE FROM acore_auth.motd WHERE realmid = " + realm + ";');\n" +
                        "REPLACE INTO acore_auth.motd (realmid, text) VALUES (" + realm + ", " + MySql.Quote(v ?? "") + ");\n";
                }
            },
            new Tweak
            {
                Id = "stacks", Name = "Bigger stacks", Input = "number", Default = "100", Min = 20, Max = 1000,
                About = "Potions, elixirs, food, drink, bandages and other consumables, reagents and trade goods (cloth, herbs, ore, leather and so on) stack up to this number. Items that do not stack stay as they are. Players see the new size once their game cache is cleared (the AFK Client does that after an update).",
                Apply = (inst, v) =>
                {
                    int n = int.Parse(v, CultureInfo.InvariantCulture);
                    string rows = "FROM acore_world.item_template WHERE class IN (0, 5, 7) AND stackable > 1 AND stackable < " + n;
                    return "INSERT IGNORE INTO " + Undo + " (tweak, k, stmt) SELECT 'stacks', CAST(entry AS CHAR), CONCAT('UPDATE acore_world.item_template SET stackable = ', stackable, ' WHERE entry = ', entry, ';') " + rows + ";\n" +
                        "UPDATE acore_world.item_template SET stackable = " + n + " WHERE class IN (0, 5, 7) AND stackable > 1 AND stackable < " + n + ";\n";
                }
            }
        };

        // mysql --batch writes newline, tab, NUL and backslash as \n, \t, \0, \\.
        static string Unescape(string s)
        {
            var b = new System.Text.StringBuilder(s.Length);
            for (int i = 0; i < s.Length; i++)
            {
                if (s[i] != '\\' || i + 1 == s.Length) { b.Append(s[i]); continue; }
                char c = s[++i];
                b.Append(c == 'n' ? '\n' : c == 't' ? '\t' : c == '0' ? '\0' : c);
            }
            return b.ToString();
        }

        static List<string> Run(Install inst, string sql) { return MySql.Query(inst, DbLogin.FromConfig(inst), sql); }

        static void EnsureTables(Install inst)
        {
            Run(inst, "CREATE DATABASE IF NOT EXISTS afk_modules;\n" +
                "CREATE TABLE IF NOT EXISTS " + State + " (id VARCHAR(64) NOT NULL PRIMARY KEY, value TEXT NULL, changed DATETIME NOT NULL);\n" +
                "CREATE TABLE IF NOT EXISTS " + Undo + " (tweak VARCHAR(64) NOT NULL, k VARCHAR(64) NOT NULL, stmt MEDIUMTEXT NOT NULL, PRIMARY KEY (tweak, k));\n");
        }

        /// <summary>Active tweaks and their values; an empty dictionary when none was ever used.</summary>
        public static Dictionary<string, string> Active(Install inst)
        {
            var found = new Dictionary<string, string>();
            var exists = Run(inst, "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'afk_modules' AND table_name = 'tweaks';");
            if (exists.Count == 0 || exists[0] == "0") return found;
            foreach (var line in Run(inst, "SELECT id, COALESCE(value, '') FROM " + State + ";"))
            {
                var p = line.Split('\t');
                found[p[0]] = p.Length > 1 ? Unescape(p[1]) : "";
            }
            return found;
        }

        public static string Check(Tweak t, string value)
        {
            if (t.Input != "number") return null;
            int n;
            if (!int.TryParse((value ?? "").Trim(), NumberStyles.Integer, CultureInfo.InvariantCulture, out n) || n < t.Min || n > t.Max)
                return L.F("Enter a number from {0} to {1}.", t.Min, t.Max);
            return null;
        }

        /// <summary>Turns a tweak on, or changes its value: puts the rows back first, so a smaller number works too.</summary>
        public static void Set(Install inst, Tweak t, string value)
        {
            if (t.Input == "number") value = int.Parse(value.Trim(), CultureInfo.InvariantCulture).ToString(CultureInfo.InvariantCulture);
            if (t.Input == null) value = "";
            EnsureTables(inst);
            Run(inst, "START TRANSACTION;\n" + RevertSql(inst, t.Id) + t.Apply(inst, value) +
                "REPLACE INTO " + State + " (id, value, changed) VALUES (" + MySql.Quote(t.Id) + ", " + MySql.Quote(value ?? "") + ", NOW());\nCOMMIT;\n");
        }

        public static void Reset(Install inst, Tweak t)
        {
            EnsureTables(inst);
            Run(inst, "START TRANSACTION;\n" + RevertSql(inst, t.Id) + "DELETE FROM " + State + " WHERE id = " + MySql.Quote(t.Id) + ";\nCOMMIT;\n");
        }

        // The kept statements, run in one go, then forgotten.
        static string RevertSql(Install inst, string id)
        {
            var stmts = Run(inst, "SELECT stmt FROM " + Undo + " WHERE tweak = " + MySql.Quote(id) + ";").Select(Unescape).ToList();
            return string.Join("\n", stmts) + (stmts.Count > 0 ? "\n" : "") + "DELETE FROM " + Undo + " WHERE tweak = " + MySql.Quote(id) + ";\n";
        }

        /// <summary>Before a worldserver start: applies the active tweaks again (rows a core update put back or added).</summary>
        public static void Reapply(Install inst)
        {
            var active = Active(inst);
            if (active.Count == 0) return;
            string sql = "";
            foreach (var t in All) if (active.ContainsKey(t.Id) && Check(t, active[t.Id]) == null) sql += t.Apply(inst, active[t.Id]);
            if (sql.Length > 0) Run(inst, "START TRANSACTION;\n" + sql + "COMMIT;\n");
        }
    }
}
