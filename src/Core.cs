using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net.Sockets;
using System.Numerics;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;

namespace CoAInstaller
{
    /// <summary>
    /// Product identity. Renaming the tool only needs changes here (plus the output
    /// file name in build.bat / build.sh).
    /// </summary>
    static class Product
    {
        public const string Name = "AFK Realm";                   // window titles, dialogs
        public const string ShortName = "AFK Realm";              // desktop shortcut, firewall rules
        public const string FileStem = "AFK-Realm";                // exe name, settings folder
        public static readonly string Version = VersionOf();       // from the assembly version; a release, "-preview" marks a pre-release
        public const string Tagline = "build, run and tweak your own server the lazy way";
        public const string BuildsFor = "Conquest of AzerothCore";
        public const string WindowTitle = Name;
        public const string EngineResource = "CoAInstaller.engine.ps1";
        public const string EngineFileName = FileStem + "-Engine.ps1";
        public const string GitHubRepo = "aspollon/AFK-Realm";        // releases are checked for newer versions

        static string VersionOf()
        {
            System.Version v = typeof(Product).Assembly.GetName().Version;
            return v == null || v.Major == 0 ? "1.3.80" : v.Major + "." + v.Minor + "." + v.Build;
        }
    }

    /// <summary>The system AFK Realm runs on: Windows, or Linux (the web version).</summary>
    static class Os
    {
        public static readonly bool Windows = Path.DirectorySeparatorChar == '\\';

        /// <summary>Lets the owner write a file that came read-only (a ZIP made on Windows, a copy from a CD-like
        /// source), so it can be overwritten, moved or deleted. Nothing happens to a missing file.</summary>
        public static void Writable(string path)
        {
            try
            {
                string dir = Path.GetDirectoryName(path);
                if (!Windows && !string.IsNullOrEmpty(dir) && Directory.Exists(dir))
                {
                    // a file is replaced and moved aside through its folder, so the folder needs the write bit too
                    var dmode = File.GetUnixFileMode(dir);
                    var want = UnixFileMode.UserWrite | UnixFileMode.UserExecute;
                    if ((dmode & want) != want) File.SetUnixFileMode(dir, dmode | want);
                }
                if (!File.Exists(path)) return;
                if (Windows)
                {
                    var a = File.GetAttributes(path);
                    if ((a & FileAttributes.ReadOnly) != 0) File.SetAttributes(path, a & ~FileAttributes.ReadOnly);
                }
                else
                {
                    var mode = File.GetUnixFileMode(path);
                    if ((mode & UnixFileMode.UserWrite) == 0) File.SetUnixFileMode(path, mode | UnixFileMode.UserWrite);
                }
            }
            catch { }
        }
        /// <summary>The file name of a program: worldserver.exe on Windows, worldserver elsewhere.</summary>
        public static string Exe(string name) { return Windows ? name + ".exe" : name; }

        [DllImport("libc", EntryPoint = "kill", SetLastError = true)] static extern int SysKill(int pid, int signal);
        [DllImport("libc", EntryPoint = "chmod", SetLastError = true)] static extern int SysChmod(string path, int mode);

        /// <summary>
        /// A path below a folder, given the way the game and Windows write it ("Data\enUS", "Interface/AddOns",
        /// "Data\Retail\Assets\EquipmentFitting\60-0.bin"): with the separators of this system, and on Linux - where
        /// names are case-sensitive - with the spelling of a folder or file that exists already ("data" for "Data"), so a
        /// game folder copied from Windows is found, and nothing is made twice under another case. Parts that do not
        /// exist yet keep the spelling given.
        /// </summary>
        public static string Resolve(string folder, string relative)
        {
            var parts = (relative ?? "").Split(new[] { '\\', '/' }, StringSplitOptions.RemoveEmptyEntries);
            string path = folder ?? "";
            foreach (var part in parts)
            {
                string next = Path.Combine(path, part);
                if (!Windows && !File.Exists(next) && !Directory.Exists(next) && Directory.Exists(path))
                {
                    try
                    {
                        var match = Directory.EnumerateFileSystemEntries(path).FirstOrDefault(e => string.Equals(Path.GetFileName(e), part, StringComparison.OrdinalIgnoreCase));
                        if (match != null) next = match;
                    }
                    catch { }
                }
                path = next;
            }
            return path;
        }

        /// <summary>Linux: sends a signal (2 = SIGINT, 15 = SIGTERM) to a process.</summary>
        public static bool Signal(int pid, int signal) { try { return SysKill(pid, signal) == 0; } catch { return false; } }
        /// <summary>Linux: lets only the owner read and write a file (it holds a password).</summary>
        public static void Private(string file) { if (!Windows) { try { SysChmod(file, 384); } catch { } } }   // 0600

        /// <summary>
        /// Linux: starts a program in a session of its own, without input or output (its logs are files): it keeps
        /// running when AFK Realm ends, and a Ctrl+C in the terminal AFK Realm was started from does not reach it.
        /// </summary>
        public static void StartDetached(string program, string arguments, string workingDirectory)
        {
            var psi = new ProcessStartInfo("setsid", "-f sh -c \"exec \\\"$0\\\" \\\"$@\\\" </dev/null >/dev/null 2>&1\" " + MySql.Arg(program) + " " + arguments)
            { UseShellExecute = false, CreateNoWindow = true, WorkingDirectory = workingDirectory };
            using (var p = Process.Start(psi)) p.WaitForExit(10000);
        }
    }

    /// <summary>All paths of one installation, derived from its root folder.</summary>
    class Install
    {
        public readonly string Root;
        public Install(string root) { Root = Path.GetFullPath(root.Trim().TrimEnd('\\', '/')); if (Root.Length == 0) Root = "/"; }
        public string ServerDir { get { return Path.Combine(Root, "Server"); } }
        /// <summary>Where the server programs are: the Server folder on Windows, Server/bin on Linux (as AzerothCore installs them there).</summary>
        public string BinDir { get { return Os.Windows ? ServerDir : Path.Combine(ServerDir, "bin"); } }
        public string ConfigDir { get { return Path.Combine(ServerDir, "configs"); } }
        public string DataDir { get { return Path.Combine(ServerDir, "Data"); } }
        public string DbDir { get { return Path.Combine(Root, "DB"); } }
        public string MySqlBin { get { return Path.Combine(DbDir, "mysql", "bin"); } }
        public string MyIni { get { return Path.Combine(DbDir, "my.ini"); } }
        public string LogDir { get { return Path.Combine(Root, "logs"); } }
        public string InstallLog { get { return Path.Combine(LogDir, "install.log"); } }
        public string SourceDir { get { return Path.Combine(Root, "Dependencies", "Source"); } }
        public string PythonExe { get { return Os.Windows ? Path.Combine(Root, "Dependencies", "Python", "python.exe") : "python3"; } }
        public string MpqCliExe { get { return Path.Combine(Root, "Dependencies", "Tools", Os.Exe("mpqcli")); } }
        public string DbcScript { get { return Path.Combine(SourceDir, "apps", "coa-dbc", "client_dbc.py"); } }
        /// <summary>True when this core needs the CoA client's own DBC set (extracted with client_dbc.py).</summary>
        public bool NeedsClientDbc { get { return File.Exists(DbcScript) || IsEsteria; } }
        public string WorldExe { get { return Path.Combine(BinDir, Os.Exe("worldserver")); } }
        public string AuthExe { get { return Path.Combine(BinDir, Os.Exe("authserver")); } }
        public string WorldConf { get { return Path.Combine(ConfigDir, "worldserver.conf"); } }
        public string AuthConf { get { return Path.Combine(ConfigDir, "authserver.conf"); } }
        public string CoaConf { get { return Path.Combine(ConfigDir, "modules", "coa.conf"); } }

        /// <summary>The kind of server: "coa" (Conquest of Azeroth), "azerothcore" (the stock AzerothCore, no modules) or
        /// "esteria" (EsteriaWoW).</summary>
        public const string KindCoa = "coa", KindAzerothCore = "azerothcore", KindEsteria = "esteria";
        public static string KindOf(string text)
        {
            string k = (text ?? "").Trim().ToLowerInvariant();
            return k == KindAzerothCore || k == KindEsteria ? k : KindCoa;
        }
        public string KindFile { get { return Path.Combine(Root, "Dependencies", "server-kind.txt"); } }
        /// <summary>Chosen when the server was set up; a server without the file is a CoA server (made before there was a choice).</summary>
        public string Kind
        {
            get
            {
                try { if (File.Exists(KindFile)) return KindOf(File.ReadAllText(KindFile)); }
                catch { }
                return KindCoa;
            }
        }
        public bool IsCoa { get { return Kind == KindCoa; } }
        public bool IsEsteria { get { return Kind == KindEsteria; } }
        /// <summary>Records the kind before the first engine run (the engine reads the same file).</summary>
        public void SetKind(string kind)
        {
            Directory.CreateDirectory(Path.GetDirectoryName(KindFile));
            File.WriteAllText(KindFile, KindOf(kind));
        }

        public bool IsInstalled
        {
            get { return File.Exists(WorldExe) && File.Exists(AuthExe) && File.Exists(Path.Combine(MySqlBin, Os.Exe("mysqld"))) && File.Exists(WorldConf); }
        }
        /// <summary>False when the CoA core would refuse the DBC tables (only the stock extractor's set is there).</summary>
        public bool HasClientDbc
        {
            get
            {
                if (!NeedsClientDbc) return true;
                string dbc = Path.Combine(DataDir, "dbc");
                if (!Directory.Exists(dbc)) return false;
                // EsteriaWoW has the stock set of tables (about 250, its own content inside them); CoA has more than 300.
                if (IsEsteria) return File.Exists(Path.Combine(dbc, "ChrRaces.dbc")) && Directory.EnumerateFiles(dbc, "*.dbc").Count() >= 240;
                return Directory.EnumerateFiles(dbc, "*.dbc").Count() >= 300;
            }
        }
        public bool HasMapData
        {
            get { return Directory.Exists(Path.Combine(DataDir, "maps")) && Directory.EnumerateFiles(Path.Combine(DataDir, "maps")).Any(); }
        }
    }

    /// <summary>Reads and writes "Key = Value" lines of AzerothCore .conf files.</summary>
    static class Conf
    {
        public static string Get(string file, string key)
        {
            if (!File.Exists(file)) return null;
            // A config edited by hand can contain an old and a new line. The server reads the
            // lines in order, so the last one wins; do the same instead of keeping the first.
            var matches = Regex.Matches(File.ReadAllText(file), @"(?m)^[ \t]*" + Regex.Escape(key) + @"[ \t]*=[ \t]*(.*?)[ \t\r]*$");
            if (matches.Count == 0) return null;
            return matches[matches.Count - 1].Groups[1].Value.Trim().Trim('"');
        }
        public static void Set(string file, string key, string rawValue)
        {
            string text = File.ReadAllText(file);
            string line = key + " = " + rawValue;
            var rx = new Regex(@"(?m)^[ \t]*" + Regex.Escape(key) + @"[ \t]*=[^\r\n]*");
            // Replace every copy: a stale duplicate above the edited line must not keep winning.
            if (rx.IsMatch(text)) text = rx.Replace(text, line.Replace("$", "$$"));
            else text = text.TrimEnd('\r', '\n') + "\r\n" + line + "\r\n";
            File.WriteAllText(file, text, new UTF8Encoding(false));
        }
        public static int GetInt(string file, string key, int fallback)
        {
            int v; return int.TryParse(Get(file, key), out v) ? v : fallback;
        }
    }

    /// <summary>Connection data taken from worldserver.conf ("host;port;user;password;database").</summary>
    class DbLogin
    {
        public string Host, User, Password; public int Port;
        public static DbLogin FromConfig(Install inst)
        {
            string v = Conf.Get(inst.WorldConf, "LoginDatabaseInfo");
            if (v == null) throw new InvalidOperationException(L.T("LoginDatabaseInfo was not found in worldserver.conf."));
            var p = v.Split(';');
            if (p.Length < 5) throw new InvalidOperationException(L.T("LoginDatabaseInfo in worldserver.conf is incomplete."));
            return new DbLogin { Host = p[0], Port = int.Parse(p[1]), User = p[2], Password = p[3] };
        }
        /// <summary>The setup script gives root the same password as the acore user.</summary>
        public DbLogin AsRoot() { return new DbLogin { Host = Host, Port = Port, User = "root", Password = Password }; }
    }

    /// <summary>One result set of a query: column names and rows; a null value is the database's NULL.</summary>
    class SqlTable
    {
        public string Statement = "";
        public readonly List<string> Columns = new List<string>();
        public readonly List<string[]> Rows = new List<string[]>();
        public int Total;                  // rows the statement returned; more than Rows.Count when the list was cut
    }

    /// <summary>Runs mysql.exe / mysqladmin.exe of the portable database with a temporary option file.</summary>
    static class MySql
    {
        static string WriteOptions(DbLogin login)
        {
            string f = Path.Combine(Path.GetTempPath(), "afk-realm-" + Guid.NewGuid().ToString("N") + ".cnf");
            File.WriteAllText(f, "[client]\r\nuser=" + login.User + "\r\npassword=\"" + login.Password + "\"\r\nhost=" + login.Host +
                "\r\nport=" + login.Port + "\r\nprotocol=tcp\r\ndefault-character-set=utf8mb4\r\n", new UTF8Encoding(false));
            Os.Private(f);
            return f;
        }
        /// <summary>Executes SQL, returns tab-separated result lines. Throws with the MySQL message on failure.</summary>
        public static List<string> Query(Install inst, DbLogin login, string sql)
        {
            string opt = WriteOptions(login);
            try
            {
                var psi = new ProcessStartInfo(Path.Combine(inst.MySqlBin, Os.Exe("mysql")),
                    "--defaults-extra-file=\"" + opt + "\" --batch --skip-column-names")
                {
                    UseShellExecute = false, CreateNoWindow = true,
                    RedirectStandardInput = true, RedirectStandardOutput = true, RedirectStandardError = true,
                    StandardOutputEncoding = Encoding.UTF8, StandardErrorEncoding = Encoding.UTF8
                };
                using (var p = Process.Start(psi))
                {
                    var input = new StreamWriter(p.StandardInput.BaseStream, new UTF8Encoding(false));
                    input.Write(sql); input.Close();
                    var errTask = p.StandardError.ReadToEndAsync();
                    string output = p.StandardOutput.ReadToEnd();
                    p.WaitForExit();
                    string err = errTask.Result;
                    if (p.ExitCode != 0)
                    {
                        string message = string.Join(" ", err.Split('\n').Where(l => !l.Contains("Using a password")).Select(l => l.Trim())).Trim();
                        throw new InvalidOperationException(message.Length > 0 ? message : L.F("The database did not answer (mysql.exe ended with code {0}).", p.ExitCode));
                    }
                    return output.Split('\n').Select(l => l.TrimEnd('\r')).Where(l => l.Length > 0).ToList();
                }
            }
            finally { try { File.Delete(opt); } catch { } }
        }
        /// <summary>
        /// Executes SQL and returns every result set with its column names; NULL is a null string.
        /// mysql.exe writes XML for this, the only output that tells NULL from the text "NULL".
        /// At most <paramref name="maxRows"/> rows are kept per result set.
        /// </summary>
        public static List<SqlTable> Tables(Install inst, DbLogin login, string sql, int maxRows)
        {
            string opt = WriteOptions(login);
            try
            {
                var psi = new ProcessStartInfo(Path.Combine(inst.MySqlBin, Os.Exe("mysql")),
                    "--defaults-extra-file=\"" + opt + "\" --xml --binary-as-hex")
                {
                    UseShellExecute = false, CreateNoWindow = true,
                    RedirectStandardInput = true, RedirectStandardOutput = true, RedirectStandardError = true,
                    StandardErrorEncoding = Encoding.UTF8
                };
                using (var p = Process.Start(psi))
                {
                    var input = new StreamWriter(p.StandardInput.BaseStream, new UTF8Encoding(false));
                    input.Write(sql); input.Close();
                    var errTask = p.StandardError.ReadToEndAsync();
                    var raw = new MemoryStream();
                    p.StandardOutput.BaseStream.CopyTo(raw);
                    p.WaitForExit();
                    string err = errTask.Result;
                    // What ran before the error stays valid: a script may have changed something already.
                    var tables = ParseXml(raw.ToArray(), maxRows);
                    if (p.ExitCode != 0)
                    {
                        string message = string.Join(" ", err.Split('\n').Where(l => !l.Contains("Using a password")).Select(l => l.Trim())).Trim();
                        throw new InvalidOperationException(message.Length > 0 ? message : L.F("The database did not answer (mysql.exe ended with code {0}).", p.ExitCode));
                    }
                    return tables;
                }
            }
            finally { try { File.Delete(opt); } catch { } }
        }

        /// <summary>The result sets of "mysql --xml": one document per statement, written one after the other.</summary>
        internal static List<SqlTable> ParseXml(byte[] raw, int maxRows)
        {
            var list = new List<SqlTable>();
            if (raw.Length == 0) return list;
            var settings = new System.Xml.XmlReaderSettings { ConformanceLevel = System.Xml.ConformanceLevel.Fragment, CheckCharacters = false, DtdProcessing = System.Xml.DtdProcessing.Ignore };
            // Each result starts with its own <?xml ...?> line, which is only allowed once: they are taken out.
            string text = new UTF8Encoding(false).GetString(raw);
            text = System.Text.RegularExpressions.Regex.Replace(text, @"<\?xml[^>]*\?>", "");
            using (var reader = System.Xml.XmlReader.Create(new StringReader(text), settings))
            {
                SqlTable table = null; string[] row = null; var names = new List<string>(); var values = new List<string>();
                while (reader.Read())
                {
                    if (reader.NodeType == System.Xml.XmlNodeType.Element && reader.Name == "resultset")
                    {
                        table = new SqlTable { Statement = reader.GetAttribute("statement") ?? "" };
                        list.Add(table);
                    }
                    else if (reader.NodeType == System.Xml.XmlNodeType.Element && reader.Name == "row" && table != null)
                    {
                        names.Clear(); values.Clear();
                        if (reader.IsEmptyElement) continue;
                        while (reader.Read() && !(reader.NodeType == System.Xml.XmlNodeType.EndElement && reader.Name == "row"))
                        {
                            if (reader.NodeType != System.Xml.XmlNodeType.Element || reader.Name != "field") continue;
                            names.Add(reader.GetAttribute("name") ?? "");
                            bool nil = reader.GetAttribute("xsi:nil") == "true";
                            if (reader.IsEmptyElement) { values.Add(nil ? null : ""); continue; }
                            var sb = new StringBuilder();
                            while (reader.Read() && !(reader.NodeType == System.Xml.XmlNodeType.EndElement && reader.Name == "field"))
                                if (reader.NodeType == System.Xml.XmlNodeType.Text || reader.NodeType == System.Xml.XmlNodeType.CDATA ||
                                    reader.NodeType == System.Xml.XmlNodeType.Whitespace || reader.NodeType == System.Xml.XmlNodeType.SignificantWhitespace)
                                    sb.Append(reader.Value);
                            values.Add(sb.ToString());
                        }
                        if (table.Columns.Count == 0) table.Columns.AddRange(names);
                        ++table.Total;
                        if (table.Rows.Count < maxRows) { row = values.ToArray(); table.Rows.Add(row); }
                    }
                }
            }
            return list;
        }

        public static bool Shutdown(Install inst, DbLogin root)
        {
            string opt = WriteOptions(root);
            try
            {
                var psi = new ProcessStartInfo(Path.Combine(inst.MySqlBin, Os.Exe("mysqladmin")), "--defaults-extra-file=\"" + opt + "\" shutdown")
                { UseShellExecute = false, CreateNoWindow = true, RedirectStandardError = true, RedirectStandardOutput = true };
                using (var p = Process.Start(psi)) { p.WaitForExit(60000); return p.HasExited && p.ExitCode == 0; }
            }
            finally { try { File.Delete(opt); } catch { } }
        }
        /// <summary>Runs an SQL file against one database (mysql.exe reads the file itself, so it may be large).</summary>
        public static void RunFile(Install inst, DbLogin login, string database, string file)
        {
            string opt = WriteOptions(login);
            try
            {
                var psi = new ProcessStartInfo(Path.Combine(inst.MySqlBin, Os.Exe("mysql")),
                    "--defaults-extra-file=\"" + opt + "\" --database=" + database)
                { UseShellExecute = false, CreateNoWindow = true, RedirectStandardInput = true, RedirectStandardOutput = true, RedirectStandardError = true };
                using (var p = Process.Start(psi))
                {
                    var errTask = p.StandardError.ReadToEndAsync();
                    var outTask = p.StandardOutput.ReadToEndAsync();
                    using (var src = File.OpenRead(file))
                    {
                        // A UTF-8 BOM makes mysql.exe treat the first "--" comment as SQL text;
                        // some module files (mod-custom-races) are saved with one. Strip it.
                        var head = new byte[3];
                        int n = src.Read(head, 0, head.Length);
                        if (!(n == 3 && head[0] == 0xEF && head[1] == 0xBB && head[2] == 0xBF))
                            p.StandardInput.BaseStream.Write(head, 0, n);
                        src.CopyTo(p.StandardInput.BaseStream);
                    }
                    p.StandardInput.Close();
                    p.WaitForExit();
                    if (p.ExitCode != 0) throw new InvalidOperationException(errTask.Result.Trim());
                }
            }
            finally { try { File.Delete(opt); } catch { } }
        }

        /// <summary>Writes a complete dump (structure and data) of one database to a file.</summary>
        public static void Dump(Install inst, DbLogin login, string database, string file)
        {
            string opt = WriteOptions(login);
            try
            {
                var psi = new ProcessStartInfo(Path.Combine(inst.MySqlBin, Os.Exe("mysqldump")),
                    "--defaults-extra-file=\"" + opt + "\" --single-transaction --skip-comments --hex-blob --no-tablespaces --skip-add-locks --skip-triggers --set-gtid-purged=OFF --default-character-set=utf8mb4 " + database)
                { UseShellExecute = false, CreateNoWindow = true, RedirectStandardOutput = true, RedirectStandardError = true };
                using (var p = Process.Start(psi))
                {
                    var errTask = p.StandardError.ReadToEndAsync();
                    using (var dst = File.Create(file)) p.StandardOutput.BaseStream.CopyTo(dst);
                    p.WaitForExit();
                    if (p.ExitCode != 0) throw new InvalidOperationException(errTask.Result.Trim());
                }
            }
            finally { try { File.Delete(opt); } catch { } }
        }

        /// <summary>One argument for a Windows command line, quoted the way the C runtime reads it back.</summary>
        internal static string Arg(string s)
        {
            var sb = new StringBuilder("\""); int slashes = 0;
            foreach (char c in s)
            {
                if (c == '\\') { ++slashes; continue; }
                if (c == '"') { sb.Append('\\', slashes * 2 + 1); sb.Append('"'); }
                else { sb.Append('\\', slashes); sb.Append(c); }
                slashes = 0;
            }
            sb.Append('\\', slashes * 2); sb.Append('"');
            return sb.ToString();
        }

        /// <summary>
        /// Writes tables of one database (structure and rows) to a stream; tables null means all of them. A "USE" line
        /// goes first, so several databases can follow one another in one file and the file knows where it belongs.
        /// </summary>
        public static void DumpTables(Install inst, DbLogin login, string database, ICollection<string> tables, Stream dst)
        {
            string opt = WriteOptions(login);
            try
            {
                var psi = new ProcessStartInfo(Path.Combine(inst.MySqlBin, Os.Exe("mysqldump")),
                    "--defaults-extra-file=\"" + opt + "\" --single-transaction --skip-comments --hex-blob --no-tablespaces --skip-add-locks --skip-triggers --set-gtid-purged=OFF --default-character-set=utf8mb4 " +
                    Arg(database) + (tables == null ? "" : " " + string.Join(" ", tables.Select(Arg))))
                { UseShellExecute = false, CreateNoWindow = true, RedirectStandardOutput = true, RedirectStandardError = true };
                using (var p = Process.Start(psi))
                {
                    var errTask = p.StandardError.ReadToEndAsync();
                    var head = new UTF8Encoding(false).GetBytes("\n-- Database: " + database + "\nUSE `" + database.Replace("`", "``") + "`;\n\n");
                    dst.Write(head, 0, head.Length);
                    p.StandardOutput.BaseStream.CopyTo(dst);
                    p.WaitForExit();
                    if (p.ExitCode != 0) throw new InvalidOperationException(errTask.Result.Trim());
                }
            }
            finally { try { File.Delete(opt); } catch { } }
        }

        public static string Quote(string s) { return "'" + s.Replace("\\", "\\\\").Replace("'", "''") + "'"; }
    }

    /// <summary>SRP6 verifier exactly as AzerothCore's authserver computes it (N, g = 7, SHA1, little-endian).</summary>
    static class Srp6
    {
        static readonly BigInteger N = ParseHexBigEndian("894B645E89E1535BBDAD5B8B290650530801B18EBFBF5E8FAB3C82872A3E9BB7");
        static readonly BigInteger G = new BigInteger(7);

        static BigInteger ParseHexBigEndian(string hex)
        {
            var be = Enumerable.Range(0, hex.Length / 2).Select(i => Convert.ToByte(hex.Substring(i * 2, 2), 16)).ToArray();
            return FromLittleEndian(Enumerable.Reverse(be).ToArray());
        }
        static BigInteger FromLittleEndian(byte[] le)
        {
            var b = new byte[le.Length + 1]; Array.Copy(le, b, le.Length); // trailing 0 keeps it positive
            return new BigInteger(b);
        }
        static byte[] ToLittleEndian32(BigInteger v)
        {
            var raw = v.ToByteArray(); var r = new byte[32];
            Array.Copy(raw, r, Math.Min(32, raw.Length));
            return r;
        }
        public static byte[] Verifier(string user, string pass, byte[] salt)
        {
            using (var sha = SHA1.Create())
            {
                byte[] inner = sha.ComputeHash(Encoding.UTF8.GetBytes(user.ToUpperInvariant() + ":" + pass.ToUpperInvariant()));
                byte[] x = sha.ComputeHash(salt.Concat(inner).ToArray());
                return ToLittleEndian32(BigInteger.ModPow(G, FromLittleEndian(x), N));
            }
        }
        public static byte[] NewSalt()
        {
            var s = new byte[32];
            using (var rng = RandomNumberGenerator.Create()) rng.GetBytes(s);
            return s;
        }
        public static string Hex(byte[] b) { return BitConverter.ToString(b).Replace("-", ""); }
    }

    static class Net
    {
        public static bool PortOpen(int port)
        {
            try
            {
                using (var c = new TcpClient())
                {
                    var ar = c.BeginConnect("127.0.0.1", port, null, null);
                    bool ok = ar.AsyncWaitHandle.WaitOne(400) && c.Connected;
                    if (ok) c.EndConnect(ar);
                    return ok;
                }
            }
            catch { return false; }
        }
    }

    /// <summary>Starts, stops and reports the three server processes of one installation.</summary>
    class ServerControl
    {
        readonly Install inst;
        public ServerControl(Install i) { inst = i; }

        public int DbPort { get { return Conf.GetInt(inst.MyIni, "port", 3307); } }
        public int AuthPort { get { return Conf.GetInt(inst.AuthConf, "RealmServerPort", 3724); } }
        public int WorldPort { get { return Conf.GetInt(inst.WorldConf, "WorldServerPort", 8085); } }

        public Process Find(string exeName, string folder)
        {
            foreach (var p in Process.GetProcessesByName(Path.GetFileNameWithoutExtension(exeName)))
            {
                try
                {
                    string path = p.MainModule.FileName;
                    if (path.StartsWith(folder, StringComparison.OrdinalIgnoreCase)) return p;
                }
                catch { }
            }
            return null;
        }
        public Process Db { get { return Find(Os.Exe("mysqld"), Path.Combine(inst.DbDir, "mysql")); } }
        public Process Auth { get { return Find(Os.Exe("authserver"), inst.ServerDir); } }
        public Process World { get { return Find(Os.Exe("worldserver"), inst.ServerDir); } }

        public void StartDatabase(Action<string> status)
        {
            if (Db != null) return;
            if (Net.PortOpen(DbPort))
                throw new InvalidOperationException(L.F("Port {0} is already in use. Is another database (for example another repack) still running? Stop it first.", DbPort));
            status(L.T("Starting the database ..."));
            NoBinaryLog();
            if (!Os.Windows)
            {
                // DB/mysqld.sh (written by the engine) gives the database the libraries it needs.
                Os.StartDetached(Path.Combine(inst.DbDir, "mysqld.sh"), "--defaults-file=" + MySql.Arg(inst.MyIni), inst.DbDir);
                WaitPort(DbPort, 90, L.T("The database did not start. Details are in logs\\mysql-error.log."));
                return;
            }
            var psi = new ProcessStartInfo(Path.Combine(inst.MySqlBin, "mysqld.exe"), "--defaults-file=\"" + inst.MyIni + "\"")
            { UseShellExecute = false, CreateNoWindow = true, WorkingDirectory = inst.DbDir };
            Process.Start(psi);
            WaitPort(DbPort, 90, L.T("The database did not start. Details are in logs\\mysql-error.log."));
        }
        /// <summary>my.ini written before 1.3.69 lacks skip-log-bin; MySQL 8 then keeps a binary log nobody reads, and a
        /// large World Journey UPDATE spilling its binlog cache into a full /tmp stopped mysqld. The old log files go too.</summary>
        void NoBinaryLog()
        {
            try
            {
                if (!File.Exists(inst.MyIni)) return;
                var lines = File.ReadAllLines(inst.MyIni).ToList();
                if (lines.Any(l => { string t = l.Trim().ToLowerInvariant(); return t.StartsWith("skip-log-bin") || t.StartsWith("disable-log-bin") || t.StartsWith("log-bin") || t.StartsWith("log_bin"); }))
                    return;
                int at = lines.FindIndex(l => l.Trim().Equals("[mysqld]", StringComparison.OrdinalIgnoreCase));
                if (at < 0) return;
                lines.Insert(at + 1, "skip-log-bin");
                File.WriteAllLines(inst.MyIni, lines);
                string data = Path.Combine(inst.DbDir, "data");
                if (Directory.Exists(data))
                    foreach (string f in Directory.GetFiles(data, "binlog.*"))
                        try { File.Delete(f); } catch { }
            }
            catch (Exception ex) { Console.WriteLine("  my.ini -> " + ex.Message); }
        }

        // CoA's template enables HWID bans without a secret, and the authserver then refuses to start.
        void HwidOffWithoutSecret()
        {
            try
            {
                if (Conf.Get(inst.AuthConf, "HWID.Enabled") != "1") return;
                if ((Conf.Get(inst.AuthConf, "HWID.Secret") ?? "").Length >= 32) return;
                Conf.Set(inst.AuthConf, "HWID.Enabled", "0");
                if (Conf.Get(inst.WorldConf, "HWID.Enabled") == "1") Conf.Set(inst.WorldConf, "HWID.Enabled", "0");
            }
            catch (Exception ex) { Console.WriteLine("  HWID -> " + ex.Message); }
        }

        public void StartAuth(Action<string> status)
        {
            if (Auth != null) return;
            if (World == null) ResetRealmFlags();
            status(L.T("Starting the authserver ..."));
            HwidOffWithoutSecret();
            var p = StartConsole(inst.AuthExe, inst.AuthConf);
            WaitReady(p, AuthPort, 120, "authserver", Path.Combine(inst.ServerDir, "Auth.log"));
        }
        /// <summary>
        /// Starts the worldserver and returns once it is loading. Loading takes minutes; the caller
        /// watches it with <see cref="WatchWorld"/> instead of blocking the window meanwhile.
        /// </summary>
        public Process StartWorld(Action<string> status)
        {
            var running = World;
            if (running != null) return running;
            status(L.T("Starting the worldserver ..."));
            // CoA's core asks for this table when the custom-race master switch is on. Repair it here too, so an
            // existing installation starts after an app update without having to reinstall the whole CoA package.
            // Also make sure every CoA Custom race is on: there are no race switches any more.
            try { CoaSetup.EnsurePackageRaces(inst); } catch { }
            try { CoaSetup.EnsureRaceDisplayTable(inst); } catch { }
            try { CoaSetup.EnsureRacials(inst); } catch (Exception ex) { Console.WriteLine("  racials -> " + ex.Message); }
            try { QuickTweaks.Reapply(inst); } catch (Exception ex) { Console.WriteLine("  Quick tweaks -> " + ex.Message); }
            // the worldserver applies pending core updates first: their fixed spawn guids must be free
            try { SpawnGuidGuard.Clear(inst); } catch (Exception ex) { Console.WriteLine("  spawn guids -> " + ex.Message); }
            var p = StartConsole(inst.WorldExe, inst.WorldConf);
            // Configuration and database problems end the process within seconds.
            for (int i = 0; i < 30; i++)
            {
                if (Net.PortOpen(WorldPort)) return p;
                if (p != null && p.WaitForExit(500)) throw WorldStopped();
            }
            return p;
        }
        Exception WorldStopped()
        {
            return new InvalidOperationException(L.T("The worldserver stopped while starting. The end of its log:") + "\n\n" + LogTail(Path.Combine(inst.ServerDir, "Server.log"), 8) + ErrorsTail());
        }
        /// <summary>The reason the server gives for a stop of its own (a database error, an assertion) goes to Errors.log,
        /// not to Server.log: its last lines, when it was written during this start.</summary>
        string ErrorsTail()
        {
            try
            {
                var file = new FileInfo(Path.Combine(inst.ServerDir, "Errors.log"));
                if (!file.Exists || file.Length == 0 || file.LastWriteTime < DateTime.Now.AddMinutes(-15)) return "";
                string tail = LogTail(file.FullName, 6);
                return tail.Trim().Length == 0 ? "" : "\n\n" + L.T("Errors.log (the reason for the stop):") + "\n\n" + tail;
            }
            catch { return ""; }
        }
        /// <summary>Waits in the background until the worldserver accepts players (true) or closes first (false, with the reason).</summary>
        public void WatchWorld(Process p, Action<bool, string> finished)
        {
            new Thread(() =>
            {
                try
                {
                    while (true)
                    {
                        if (Net.PortOpen(WorldPort)) { finished(true, null); return; }
                        if (p == null || p.WaitForExit(2000)) { finished(false, WorldStopped().Message); return; }
                    }
                }
                catch (Exception ex) { finished(false, ex.Message); }
            }) { IsBackground = true, Name = "world-watch" }.Start();
        }

        /// <summary>
        /// A worldserver marks its realm "not ready" while it loads and clears the mark once it runs.
        /// After a crash during loading the mark stays, and the authserver then refuses to start
        /// ("No valid realms"). With no worldserver running, the mark is always stale.
        /// </summary>
        void ResetRealmFlags()
        {
            try { MySql.Query(inst, DbLogin.FromConfig(inst), "UPDATE acore_auth.realmlist SET flag = flag & ~1;"); } catch { }
        }

        Process StartConsole(string exe, string conf)
        {
            if (!Os.Windows)
            {
                // Linux: in the background, in a session of its own. The worldserver would stop at the end of its
                // (empty) input, so its console is off; commands go through AdminLink like everywhere else.
                if (exe == inst.WorldExe && Conf.Get(conf, "Console.Enable") != "0") Conf.Set(conf, "Console.Enable", "0");
                var before = Find(Os.Exe(Path.GetFileNameWithoutExtension(exe)), inst.ServerDir);
                Os.StartDetached(exe, "--config " + MySql.Arg(conf), inst.ServerDir);
                for (int i = 0; i < 50; i++)
                {
                    var started = Find(Os.Exe(Path.GetFileNameWithoutExtension(exe)), inst.ServerDir);
                    if (started != null && (before == null || started.Id != before.Id)) return started;
                    Thread.Sleep(100);
                }
                return null;
            }
            // Each server gets a console of its own, which stays hidden unless the user asks for the
            // windows: the log is shown in AFK Realm (LogView) and commands go through AdminLink.
            // The console itself is still needed - the worldserver stops when it has none to read
            // from, and Ctrl+C for a clean shutdown is sent to it. Started directly (no cmd.exe),
            // so Ctrl+C reaches the server itself.
            var psi = new ProcessStartInfo(exe, "--config \"" + conf + "\"")
            { UseShellExecute = true, WorkingDirectory = inst.ServerDir, WindowStyle = Settings.ShowServerWindows ? ProcessWindowStyle.Normal : ProcessWindowStyle.Hidden };
            return Process.Start(psi);
        }

        /// <summary>Waits until the server listens on its port; fails right away if it closes, showing the end of its log.</summary>
        void WaitReady(Process p, int port, int seconds, string name, string log)
        {
            for (int i = 0; i < seconds * 2; i++)
            {
                if (Net.PortOpen(port)) return;
                if (p != null && p.WaitForExit(500))
                    throw new InvalidOperationException(L.F("The {0} stopped while starting. The end of its log:", name) + "\n\n" + LogTail(log, 8));
            }
            if (p == null || !p.HasExited) return; // still loading; the log shows the progress
            throw new InvalidOperationException(L.F("The {0} did not start. See {1}", name, log));
        }
        void WaitPort(int port, int seconds, string error)
        {
            for (int i = 0; i < seconds * 2; i++) { if (Net.PortOpen(port)) return; Thread.Sleep(500); }
            throw new InvalidOperationException(error);
        }
        static string LogTail(string file, int lines)
        {
            try
            {
                string[] all;
                using (var fs = new FileStream(file, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
                using (var r = new StreamReader(fs, Encoding.UTF8)) all = r.ReadToEnd().Split('\n');
                var useful = all.Select(l => l.TrimEnd('\r')).Where(l => l.Trim().Length > 0 && !l.StartsWith("Closing down DatabasePool")
                    && !l.StartsWith("Asynchronous connections on DatabasePool") && !l.StartsWith("All connections on DatabasePool")).ToList();
                return string.Join("\n", useful.Skip(Math.Max(0, useful.Count - lines)));
            }
            catch { return L.F("({0} could not be read)", file); }
        }

        // ---- Random bot reset -------------------------------------------------------------
        // mod-playerbots deletes all random bots (accounts, characters, guilds, arena teams, mail)
        // when the worldserver starts with these options on, then shuts the worldserver down.
        static readonly string[] BotResetKeys = { "AiPlayerbot.DeleteRandomBotAccounts", "AiPlayerbot.DeleteRandomBotGuilds", "AiPlayerbot.DeleteRandomBotArenaTeams" };
        string BotsConf { get { return Path.Combine(inst.ConfigDir, "modules", "playerbots.conf"); } }
        string BotResetMarker { get { return BotsConf + ".bot-reset"; } }

        /// <summary>
        /// Puts the options back if a reset was interrupted (window closed, PC restarted), so a
        /// normal start never deletes the bots by accident.
        /// </summary>
        public bool RestoreAfterBotReset()
        {
            if (!File.Exists(BotResetMarker)) return false;
            foreach (var line in File.ReadAllLines(BotResetMarker))
            {
                int eq = line.IndexOf('=');
                if (eq <= 0) continue;
                string key = line.Substring(0, eq), value = line.Substring(eq + 1);
                if (value.Length == 0) Conf.Set(BotsConf, key, "0"); else Conf.Set(BotsConf, key, value);
            }
            File.Delete(BotResetMarker);
            return true;
        }

        public void ResetRandomBots(Action<string> status)
        {
            if (!File.Exists(BotsConf)) throw new InvalidOperationException(L.T("playerbots.conf was not found. Run \"Repair setup\" first."));
            RestoreAfterBotReset();
            StopAll(status, false);
            StartDatabase(status);

            // Remember the current values first; they are put back whatever happens.
            var remembered = new StringBuilder();
            foreach (var key in BotResetKeys)
            {
                var m = Regex.Match(File.ReadAllText(BotsConf), @"(?m)^[ \t]*" + Regex.Escape(key) + @"[ \t]*=[ \t]*([^\r\n]*?)[ \t]*$");
                remembered.Append(key).Append('=').Append(m.Success ? m.Groups[1].Value : "").Append("\r\n");
            }
            File.WriteAllText(BotResetMarker, remembered.ToString());
            try
            {
                foreach (var key in BotResetKeys) Conf.Set(BotsConf, key, "1");
                status(L.T("Deleting all random bots, their guilds and arena teams. The server log shows the progress ..."));
                var p = StartConsole(inst.WorldExe, inst.WorldConf);
                if (p == null) throw new InvalidOperationException(L.T("The worldserver could not be started."));
                string log = Path.Combine(inst.ServerDir, "Playerbots.log");
                Func<bool> confirmed = () =>
                {
                    string text = "";
                    try { using (var fs = new FileStream(log, FileMode.Open, FileAccess.Read, FileShare.ReadWrite)) using (var r = new StreamReader(fs)) text = r.ReadToEnd(); } catch { }
                    return text.IndexOf("Random bot accounts and data deleted", StringComparison.OrdinalIgnoreCase) >= 0;
                };
                var until = DateTime.Now.AddMinutes(60);
                while (!p.WaitForExit(2000))
                {
                    if (Net.PortOpen(WorldPort))
                    {
                        // After deleting, the worldserver asks itself to stop - but a fast PC has it finish
                        // loading and open its port first. That is not a normal start: the bots are gone.
                        bool deleted = confirmed();
                        StopConsoleProcess(p, 180);
                        if (deleted) break;
                        throw new InvalidOperationException(L.T("The worldserver started normally instead of deleting the bots. Nothing was deleted."));
                    }
                    if (DateTime.Now > until)
                        throw new InvalidOperationException(L.T("Deleting the bots takes longer than an hour. Check the server log; the reset settings have been switched off again."));
                }
                if (!confirmed())
                    throw new InvalidOperationException(L.T("The worldserver closed without confirming the deletion. The end of its log:") + "\n\n" + LogTail(Path.Combine(inst.ServerDir, "Server.log"), 8));
            }
            finally { RestoreAfterBotReset(); }
            status(L.T("All random bots were deleted."));
        }

        [DllImport("kernel32.dll", SetLastError = true)] static extern bool AttachConsole(uint pid);
        [DllImport("kernel32.dll", SetLastError = true)] static extern bool FreeConsole();
        [DllImport("kernel32.dll")] static extern bool SetConsoleCtrlHandler(IntPtr handler, bool add);
        [DllImport("kernel32.dll")] static extern bool GenerateConsoleCtrlEvent(uint ctrlEvent, uint group);

        /// <summary>Sends Ctrl+C to a console process: AzerothCore then saves all players and shuts down cleanly.</summary>
        static bool SendCtrlC(Process p)
        {
            // Linux: SIGINT, on which AzerothCore saves the players and shuts down cleanly as on Ctrl+C.
            if (!Os.Windows) return Os.Signal(p.Id, 2);
            lock (typeof(ServerControl))
            {
                FreeConsole();
                if (!AttachConsole((uint)p.Id)) return false;
                SetConsoleCtrlHandler(IntPtr.Zero, true);
                bool ok = GenerateConsoleCtrlEvent(0, 0);
                Thread.Sleep(300);
                FreeConsole();
                SetConsoleCtrlHandler(IntPtr.Zero, false);
                return ok;
            }
        }
        static bool StopConsoleProcess(Process p, int seconds)
        {
            if (p == null) return true;
            if (!SendCtrlC(p)) return false;
            return p.WaitForExit(seconds * 1000);
        }
        public void StopAll(Action<string> status, bool includeDatabase)
        {
            var w = World;
            if (w != null)
            {
                status(L.T("Worldserver is saving and shutting down ..."));
                if (!StopConsoleProcess(w, 180))
                {
                    // Second way: ask it through the game master connection.
                    bool asked = false;
                    try { AdminLink.Run(inst, "server shutdown 1"); asked = true; } catch { }
                    if (!asked || !w.WaitForExit(180000))
                        throw new InvalidOperationException(L.T("The worldserver did not respond. Type \"server shutdown 1\" in the console of the game master tools, then try again."));
                }
            }
            var a = Auth;
            if (a != null)
            {
                status(L.T("Stopping the authserver ..."));
                if (!StopConsoleProcess(a, 20)) { try { a.Kill(); } catch { } }
            }
            if (includeDatabase && Db != null)
            {
                status(L.T("Stopping the database safely ..."));
                if (!MySql.Shutdown(inst, DbLogin.FromConfig(inst).AsRoot()))
                    throw new InvalidOperationException(L.T("The database could not be stopped cleanly."));
                for (int i = 0; i < 120 && Db != null; i++) Thread.Sleep(500);
            }
        }
    }

    /// <summary>Accounts and realm address, written directly into acore_auth.</summary>
    static class Accounts
    {
        public static string Validate(string user, string pass, string pass2)
        {
            if (!Regex.IsMatch(user ?? "", "^[A-Za-z0-9]{3,16}$")) return L.T("The account name must be 3 to 16 characters long and may only contain letters and digits.");
            if ((pass ?? "").Length < 4 || pass.Length > 16) return L.T("The password must be 4 to 16 characters long.");
            if (pass.Any(ch => ch > 127)) return L.T("Please use only plain ASCII characters in the password.");
            if (pass != pass2) return L.T("The two passwords do not match.");
            return null;
        }
        public static void Create(Install inst, string user, string pass, int gmLevel)
        {
            var login = DbLogin.FromConfig(inst);
            string name = user.ToUpperInvariant();
            if (MySql.Query(inst, login, "SELECT COUNT(*) FROM acore_auth.account WHERE username=" + MySql.Quote(name) + ";")[0] != "0")
                throw new InvalidOperationException(L.F("The account \"{0}\" already exists.", name));
            byte[] salt = Srp6.NewSalt();
            byte[] verifier = Srp6.Verifier(name, pass, salt);
            string sql = "INSERT INTO acore_auth.account (username, salt, verifier, email, reg_mail, expansion) VALUES (" +
                MySql.Quote(name) + ", X'" + Srp6.Hex(salt) + "', X'" + Srp6.Hex(verifier) + "', '', '', 2);\n";
            if (gmLevel > 0)
                sql += "INSERT INTO acore_auth.account_access (id, gmlevel, RealmID, comment) VALUES (LAST_INSERT_ID(), " + gmLevel + ", -1, '" + Product.Name + "');\n";
            MySql.Query(inst, login, sql);
        }
        public class Info
        {
            public int Id, Level, CharacterCount; public string Name, LastLogin, Characters; public bool Online;
        }

        /// <summary>Accounts of real players: everything except the Playerbots accounts (AiPlayerbot.RandomBotAccountPrefix).</summary>
        public static List<Info> ListPlayers(Install inst)
        {
            string prefix = Conf.Get(Path.Combine(inst.ConfigDir, "modules", "playerbots.conf"), "AiPlayerbot.RandomBotAccountPrefix");
            if (string.IsNullOrEmpty(prefix)) prefix = "rndbot";
            string like = prefix.ToUpperInvariant().Replace("\\", "\\\\").Replace("%", "\\%").Replace("_", "\\_") + "%";
            string sql =
                "SELECT a.id, a.username, " +
                "IFNULL((SELECT MAX(x.gmlevel) FROM acore_auth.account_access x WHERE x.id = a.id), 0), " +
                "IFNULL(DATE_FORMAT(a.last_login, '%Y-%m-%d %H:%i'), ''), a.online, " +
                "(SELECT COUNT(*) FROM acore_characters.characters c WHERE c.account = a.id), " +
                "IFNULL((SELECT GROUP_CONCAT(c.name ORDER BY c.level DESC, c.name SEPARATOR ', ') FROM acore_characters.characters c WHERE c.account = a.id), '') " +
                "FROM acore_auth.account a WHERE UPPER(a.username) NOT LIKE " + MySql.Quote(like) +
                " AND a.username <> " + MySql.Quote(AdminLink.AccountName) + " ORDER BY a.username;";
            var list = new List<Info>();
            foreach (var row in MySql.Query(inst, DbLogin.FromConfig(inst), sql))
            {
                var f = row.Split('\t');
                if (f.Length < 7) continue;
                list.Add(new Info { Id = int.Parse(f[0]), Name = f[1], Level = int.Parse(f[2]), LastLogin = f[3] == "NULL" ? "" : f[3],
                    Online = f[4] != "0", CharacterCount = int.Parse(f[5]), Characters = f[6] == "NULL" ? "" : f[6] });
            }
            return list;
        }

        /// <summary>
        /// Deletes an account like the core's own "account delete" does. Its characters are marked as
        /// deleted (as the game does when a player deletes one); the worldserver then removes them with all
        /// their data - including the tables of CoA and its modules - at its next start.
        /// </summary>
        public static void Delete(Install inst, int id)
        {
            string a = id.ToString(CultureInfo.InvariantCulture);
            MySql.Query(inst, DbLogin.FromConfig(inst),
                "START TRANSACTION;\n" +
                "DELETE FROM acore_characters.character_banned WHERE guid IN (SELECT guid FROM acore_characters.characters WHERE account = " + a + ");\n" +
                "UPDATE acore_characters.characters SET deleteInfos_Name = name, deleteInfos_Account = account, deleteDate = 1, name = '', account = 0 WHERE account = " + a + ";\n" +
                "DELETE FROM acore_characters.account_data WHERE accountId = " + a + ";\n" +
                "DELETE FROM acore_characters.account_tutorial WHERE accountId = " + a + ";\n" +
                "DELETE FROM acore_auth.account_access WHERE id = " + a + ";\n" +
                "DELETE FROM acore_auth.realmcharacters WHERE acctid = " + a + ";\n" +
                "DELETE FROM acore_auth.account_banned WHERE id = " + a + ";\n" +
                "DELETE FROM acore_auth.account_muted WHERE guid = " + a + ";\n" +
                "DELETE FROM acore_auth.account WHERE id = " + a + ";\n" +
                "COMMIT;");
        }

        public static void SetPassword(Install inst, int id, string user, string pass)
        {
            string name = user.ToUpperInvariant();
            byte[] salt = Srp6.NewSalt();
            byte[] verifier = Srp6.Verifier(name, pass, salt);
            MySql.Query(inst, DbLogin.FromConfig(inst), "UPDATE acore_auth.account SET salt = X'" + Srp6.Hex(salt) + "', verifier = X'" + Srp6.Hex(verifier) +
                "' WHERE id = " + id.ToString(CultureInfo.InvariantCulture) + ";");
        }

        public static void SetLevel(Install inst, int id, int gmLevel)
        {
            string a = id.ToString(CultureInfo.InvariantCulture);
            string sql = "DELETE FROM acore_auth.account_access WHERE id = " + a + ";\n";
            if (gmLevel > 0) sql += "INSERT INTO acore_auth.account_access (id, gmlevel, RealmID, comment) VALUES (" + a + ", " + gmLevel + ", -1, '" + Product.Name + "');\n";
            MySql.Query(inst, DbLogin.FromConfig(inst), sql);
        }

        /// <summary>With CharDelete.KeepDays = 0 the worldserver never purges deleted characters.</summary>
        public static bool PurgesDeletedCharacters(Install inst) { return Conf.GetInt(inst.WorldConf, "CharDelete.KeepDays", 30) != 0; }

        public static string RealmNameRules { get { return L.T("Up to 32 characters: English letters, digits, spaces, hyphen, apostrophe and dot. It has to start with a letter or digit."); } }
        /// <summary>Why a realm name cannot be used, or null. The game client also uses the name as a folder name for its settings.</summary>
        public static string CheckRealmName(string name)
        {
            if (string.IsNullOrEmpty(name)) return L.T("Please enter a server name.");
            if (name.Length > 32) return L.T("The server name can have 32 characters at most.");
            if (!System.Text.RegularExpressions.Regex.IsMatch(name, "^[A-Za-z0-9][A-Za-z0-9 '.\\-]*$")) return L.T("Please use only English letters, digits, spaces, hyphen, apostrophe and dot, starting with a letter or digit.");
            return null;
        }
        public static string GetRealmName(Install inst)
        {
            var r = MySql.Query(inst, DbLogin.FromConfig(inst), "SELECT name FROM acore_auth.realmlist ORDER BY id LIMIT 1;");
            return r.Count > 0 ? r[0] : "";
        }
        public static void SetRealmName(Install inst, string name)
        {
            MySql.Query(inst, DbLogin.FromConfig(inst), "UPDATE acore_auth.realmlist SET name=" + MySql.Quote(name) + " ORDER BY id LIMIT 1;");
        }

        public static string GetRealmAddress(Install inst)
        {
            var r = MySql.Query(inst, DbLogin.FromConfig(inst), "SELECT address FROM acore_auth.realmlist ORDER BY id LIMIT 1;");
            return r.Count > 0 ? r[0] : "127.0.0.1";
        }
        /// <summary>Other players get <paramref name="address"/>; this PC keeps connecting through 127.0.0.1.</summary>
        public static void SetRealmAddress(Install inst, string address)
        {
            MySql.Query(inst, DbLogin.FromConfig(inst),
                "UPDATE acore_auth.realmlist SET address=" + MySql.Quote(address) + ", localAddress='127.0.0.1', localSubnetMask='255.255.255.0';");
            bool remote = !(address == "127.0.0.1" || address.Equals("localhost", StringComparison.OrdinalIgnoreCase));
            if (File.Exists(inst.CoaConf)) Conf.Set(inst.CoaConf, "CoA.AllowRemoteClients", remote ? "1" : "0");
            foreach (var f in new[] { inst.AuthConf, inst.WorldConf })
                if (Conf.Get(f, "BindIP") != null) Conf.Set(f, "BindIP", "\"0.0.0.0\"");
            if (remote && Os.Windows) AddFirewallRules(inst);
        }
        public static void AddFirewallRules(Install inst)
        {
            foreach (var exe in new[] { inst.AuthExe, inst.WorldExe })
            {
                string name = Product.ShortName + " - " + Path.GetFileNameWithoutExtension(exe);
                Run("netsh", "advfirewall firewall delete rule name=\"" + name + "\"");
                Run("netsh", "advfirewall firewall add rule name=\"" + name + "\" dir=in action=allow program=\"" + exe + "\" enable=yes profile=any");
            }
        }
        static void Run(string exe, string args)
        {
            var psi = new ProcessStartInfo(exe, args) { UseShellExecute = false, CreateNoWindow = true, RedirectStandardOutput = true, RedirectStandardError = true };
            using (var p = Process.Start(psi)) { p.StandardOutput.ReadToEnd(); p.WaitForExit(30000); }
        }
    }

    static class Settings
    {
        static string File_ { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), Product.FileStem, "last-install.txt"); } }
        public static string LastInstall
        {
            get { try { return File.Exists(File_) ? File.ReadAllText(File_).Trim() : null; } catch { return null; } }
            set { try { Directory.CreateDirectory(Path.GetDirectoryName(File_)); File.WriteAllText(File_, value ?? ""); } catch { } if (!string.IsNullOrEmpty(value)) Remember(value, null); }
        }

        static string TokenFile { get { return Path.Combine(Path.GetDirectoryName(File_), "github-token.txt"); } }

        /// <summary>Decrypts a stored token, or reads one put there by hand as plain text. Anything that still
        /// contains control characters is not a token (for example an encrypted file from another Windows user).</summary>
        static string TokenText(byte[] bytes)
        {
            string t;
            try { t = Encoding.UTF8.GetString(ProtectedData.Unprotect(bytes, null, DataProtectionScope.CurrentUser)); }
            catch { t = Encoding.UTF8.GetString(bytes); }
            t = (t ?? "").Trim();
            if (t.Length == 0 || t.Any(ch => char.IsControl(ch) || char.IsWhiteSpace(ch))) return null;
            return t;
        }

        /// <summary>A GitHub token of the user's own (optional). Without one GitHub answers 60 requests an hour, with one
        /// 5000; the module list and the update check use it. Kept encrypted for the Windows user account (a file put
        /// there by hand as plain text is read too). Null when none is set.</summary>
        public static string GitHubToken
        {
            get
            {
                try
                {
                    if (!File.Exists(TokenFile)) return null;
                    return TokenText(File.ReadAllBytes(TokenFile));
                }
                catch { return null; }
            }
            set
            {
                try
                {
                    Directory.CreateDirectory(Path.GetDirectoryName(TokenFile));
                    if (string.IsNullOrEmpty(value)) { File.Delete(TokenFile); return; }
                    File.WriteAllBytes(TokenFile, ProtectedData.Protect(Encoding.UTF8.GetBytes(value), null, DataProtectionScope.CurrentUser));
                }
                catch { }
            }
        }

        static string CoaPackageFile { get { return Path.Combine(Path.GetDirectoryName(File_), "coa-package.txt"); } }

        /// <summary>The CoA Custom package folder chosen last time.</summary>
        public static string CoaPackage
        {
            get { try { return File.Exists(CoaPackageFile) ? File.ReadAllText(CoaPackageFile).Trim() : null; } catch { return null; } }
            set { try { Directory.CreateDirectory(Path.GetDirectoryName(CoaPackageFile)); File.WriteAllText(CoaPackageFile, value ?? ""); } catch { } }
        }

        static string CoaServerFile { get { return Path.Combine(Path.GetDirectoryName(File_), "coa-server.txt"); } }

        /// <summary>The server folder chosen in the CoA Custom setup last time.</summary>
        public static string CoaServer
        {
            get { try { return File.Exists(CoaServerFile) ? File.ReadAllText(CoaServerFile).Trim() : null; } catch { return null; } }
            set { try { Directory.CreateDirectory(Path.GetDirectoryName(CoaServerFile)); File.WriteAllText(CoaServerFile, value ?? ""); } catch { } }
        }

        static string CoaTokenFile { get { return Path.Combine(Path.GetDirectoryName(File_), "coa-github-token.txt"); } }

        /// <summary>A separate GitHub key for the private CoA Custom release, kept apart from the user's
        /// module-catalog token.</summary>
        public static string CoaGitHubToken
        {
            get
            {
                try
                {
                    if (!File.Exists(CoaTokenFile)) return null;
                    return TokenText(File.ReadAllBytes(CoaTokenFile));
                }
                catch { return null; }
            }
            set
            {
                try
                {
                    Directory.CreateDirectory(Path.GetDirectoryName(CoaTokenFile));
                    if (string.IsNullOrEmpty(value)) { File.Delete(CoaTokenFile); return; }
                    File.WriteAllBytes(CoaTokenFile, ProtectedData.Protect(Encoding.UTF8.GetBytes(value), null, DataProtectionScope.CurrentUser));
                }
                catch { }
            }
        }

        static string refusedToken;

        /// <summary>The token to send with GitHub requests: the stored one, or null while GitHub has refused it in this
        /// session (an outdated token must not cost the user the anonymous requests that still work).</summary>
        public static string GitHubTokenActive { get { var t = GitHubToken; return t != null && t != refusedToken ? t : null; } }

        /// <summary>Remembers that GitHub answered 401 for this token, so it is not sent again in this session.</summary>
        public static void RefuseGitHubToken(string token) { refusedToken = token; }

        /// <summary>A server AFK Realm knows: its folder and the name its realm had when last seen.</summary>
        public class KnownServer { public string Root, Name; }

        static string KnownFile { get { return Path.Combine(Path.GetDirectoryName(File_), "servers.txt"); } }

        /// <summary>Every server opened in AFK Realm, in the order they were first opened.</summary>
        public static List<KnownServer> KnownServers
        {
            get
            {
                var list = new List<KnownServer>();
                try
                {
                    if (File.Exists(KnownFile))
                        foreach (var line in File.ReadAllLines(KnownFile))
                        {
                            var f = line.Split('\t');
                            if (f[0].Trim().Length > 0 && !list.Any(k => k.Root.Equals(f[0].Trim(), StringComparison.OrdinalIgnoreCase)))
                                list.Add(new KnownServer { Root = f[0].Trim(), Name = f.Length > 1 ? f[1].Trim() : "" });
                        }
                }
                catch { }
                return list;
            }
        }

        static void Save(List<KnownServer> list)
        {
            try
            {
                Directory.CreateDirectory(Path.GetDirectoryName(KnownFile));
                File.WriteAllLines(KnownFile, list.Select(k => k.Root + "\t" + (k.Name ?? "")), new System.Text.UTF8Encoding(false));
            }
            catch { }
        }

        /// <summary>Adds a server to the list, or gives it its realm's name (null: keeps the name it has).</summary>
        public static void Remember(string root, string name)
        {
            var list = KnownServers;
            var k = list.FirstOrDefault(x => x.Root.Equals(root, StringComparison.OrdinalIgnoreCase));
            if (k == null) list.Add(k = new KnownServer { Root = root, Name = "" });
            if (name != null) k.Name = name;
            Save(list);
        }

        public static void Forget(string root)
        {
            Save(KnownServers.Where(x => !x.Root.Equals(root, StringComparison.OrdinalIgnoreCase)).ToList());
        }
        static string WindowsFile { get { return Path.Combine(Path.GetDirectoryName(File_), "show-server-windows.txt"); } }
        /// <summary>Whether authserver and worldserver open their own console windows (off: their logs are shown in AFK Realm only).</summary>
        public static bool ShowServerWindows
        {
            get { try { return File.Exists(WindowsFile); } catch { return false; } }
            set { try { Directory.CreateDirectory(Path.GetDirectoryName(WindowsFile)); if (value) File.WriteAllText(WindowsFile, "1"); else File.Delete(WindowsFile); } catch { } }
        }
    }
}
