using System.Net.Http;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;

using CoAInstaller;

namespace AfkClient;

internal static class ManifestClient
{
    static readonly HttpClient Http = new() { Timeout = TimeSpan.FromMinutes(5) };

    public static async Task<Manifest> FetchAsync(string manifestUrl, CancellationToken cancel)
    {
        if (!Uri.TryCreate(manifestUrl, UriKind.Absolute, out var uri) ||
            (uri.Scheme != Uri.UriSchemeHttp && uri.Scheme != Uri.UriSchemeHttps))
            throw new InvalidOperationException("The launcher has no valid manifest address. Ask the server owner for a new player package.");
        using var response = await Http.GetAsync(uri, HttpCompletionOption.ResponseHeadersRead, cancel);
        response.EnsureSuccessStatusCode();
        string json = await response.Content.ReadAsStringAsync(cancel);
        var manifest = JsonSerializer.Deserialize<Manifest>(json, Json.Options)
            ?? throw new InvalidOperationException("The server sent an empty manifest.");
        manifest.Files ??= new List<ManifestFile>();
        manifest.Optional ??= new List<ManifestFile>();
        return manifest;
    }
}

internal static class Updater
{
    static readonly HttpClient Http = new() { Timeout = TimeSpan.FromMinutes(10) };
    static readonly Regex RealmLine = new(@"^\s*set\s+realmlist\s", RegexOptions.IgnoreCase);
    static readonly Regex ConfigRealm = new(@"^\s*SET\s+realmList\s", RegexOptions.IgnoreCase);
    static readonly Regex ConfigName = new(@"^\s*SET\s+realmName\s", RegexOptions.IgnoreCase);

    public static async Task<UpdateResult> ApplyAsync(string gameFolder, LauncherConfig config, Manifest manifest,
        IReadOnlyCollection<string> previousManaged, bool force, IProgress<UpdateProgress> progress, CancellationToken cancel,
        LocalState state = null, Func<string, bool> keepOwn = null)
    {
        if (string.IsNullOrWhiteSpace(gameFolder) || !Game.IsClientFolder(gameFolder))
            throw new InvalidOperationException("Choose the Conquest of Azeroth game folder (the one with the Data folder).");
        Directory.CreateDirectory(gameFolder);
        string root = Path.GetFullPath(gameFolder).TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar;
        var result = new UpdateResult();
        var all = manifest.Files.Concat(manifest.Optional ?? new List<ManifestFile>()).ToList();
        int done = 0, total = all.Count;
        // Repair puts every file back to the server's version, the player's own ones too.
        if (force) state?.Kept.Clear();
        foreach (var file in all)
        {
            cancel.ThrowIfCancellationRequested();
            string target = SafeTarget(root, file.Path);
            // Visuals.txt selects the effect (0 stock, 1 Lumenveil, 2 LuxVelum). A player's choice is kept; the standard
            // file is only written when it is missing, exactly like the installer's AFK64.exe step does.
            if (file.Path.Replace('\\', '/').Equals("Visuals.txt", StringComparison.OrdinalIgnoreCase) && File.Exists(target))
            {
                result.Skipped++;
                progress.Report(new UpdateProgress("Checking the game files ...", Percent(done++, total), file.Path));
                continue;
            }
            if (HdSwitches.Optional(file.Path))
            {
                if (state == null || !HdSwitches.Wanted(file.Path, state))
                {
                    // switched off: not downloaded, and an installed copy stays parked aside
                    if (File.Exists(target)) File.Move(target, target + HdSwitches.Off, true);
                    result.Skipped++;
                    progress.Report(new UpdateProgress("Checking the game files ...", Percent(done++, total), file.Path));
                    continue;
                }
                if (!File.Exists(target) && File.Exists(target + HdSwitches.Off)) File.Move(target + HdSwitches.Off, target);
            }
            // The local shader list is the server's plus this PC's own translations (ClientShaders): same base, no download.
            bool shaderList = Norm(file.Path).Equals(ShaderManifest, StringComparison.OrdinalIgnoreCase);
            bool current = !force && File.Exists(target) && (shaderList && state != null &&
                string.Equals(state.ShaderManifest, file.Sha256, StringComparison.OrdinalIgnoreCase) ||
                new FileInfo(target).Length == file.Size &&
                string.Equals(await CachedHashAsync(target, state, cancel), file.Sha256, StringComparison.OrdinalIgnoreCase));
            if (current)
            {
                if (shaderList && state != null) state.ShaderManifest = file.Sha256;
                state?.Kept.Remove(Norm(file.Path));
                result.Skipped++;
                progress.Report(new UpdateProgress("Checking the game files ...", Percent(done++, total), file.Path));
                continue;
            }
            if (!force && File.Exists(target) && Keepable(file.Path) && state != null && KeepOwn(file, state, keepOwn))
            {
                result.Kept++;
                progress.Report(new UpdateProgress("Checking the game files ...", Percent(done++, total), file.Path));
                continue;
            }

            string uri = ResolveUrl(config.PortalUrl, file.Url);
            string temp = target + ".afk-download";
            try
            {
                Directory.CreateDirectory(Path.GetDirectoryName(target)!);
                progress.Report(new UpdateProgress("Downloading " + file.Path, Percent(done, total), ""));
                await DownloadAsync(uri, temp, cancel);
                string hash = await HashAsync(temp, cancel);
                if (!string.Equals(hash, file.Sha256, StringComparison.OrdinalIgnoreCase))
                    throw new InvalidOperationException("The downloaded file is incomplete: " + file.Path);
                if (File.Exists(target) && IsProtectedFile(target))
                {
                    try { File.Copy(target, target + ".afk-backup", true); } catch { }
                }
                File.Move(temp, target, true);
                Remember(state, target, file.Sha256);
                if (shaderList)
                {
                    if (state != null) state.ShaderManifest = file.Sha256;
                    ClientShaders.Reset(gameFolder);
                }
                result.Downloaded++;
                result.Bytes += new FileInfo(target).Length;
                result.Changed = true;
                progress.Report(new UpdateProgress("Updating " + file.Path, Percent(done++, total), ""));
            }
            finally
            {
                try { if (File.Exists(temp)) File.Delete(temp); } catch { }
            }
        }

        var newFiles = new HashSet<string>(all.Select(f => f.Path), StringComparer.OrdinalIgnoreCase);
        foreach (string old in (previousManaged ?? Array.Empty<string>()).Distinct(StringComparer.OrdinalIgnoreCase))
        {
            cancel.ThrowIfCancellationRequested();
            if (newFiles.Contains(old) || old.StartsWith("/") || old.StartsWith("\\") || old.Contains(":") || old.Contains("..")) continue;
            // Never remove the game's own exe or a root DLL; only the files AFK puts under Interface and Data are ours.
            if (!(old.StartsWith("Interface/", StringComparison.OrdinalIgnoreCase) ||
                  old.StartsWith("Data/", StringComparison.OrdinalIgnoreCase))) continue;
            try
            {
                string stale = SafeTarget(root, old);
                if (File.Exists(stale)) { File.Delete(stale); result.Removed++; }
                string dir = Path.GetDirectoryName(stale);
                while (!string.IsNullOrEmpty(dir) && dir.Length > root.Length && Directory.Exists(dir) && !Directory.EnumerateFileSystemEntries(dir).Any())
                {
                    Directory.Delete(dir);
                    dir = Path.GetDirectoryName(dir);
                }
            }
            catch { }
        }

        // The game's Cache keeps old item, creature and quest values: it goes with new game data, a new client
        // package or a server update, which changes those values without changing any file here.
        bool serverChanged = state != null && !string.IsNullOrEmpty(manifest.ServerRevision) &&
            !string.Equals(state.ServerRevision, manifest.ServerRevision, StringComparison.OrdinalIgnoreCase);
        bool newPackage = state != null && !string.IsNullOrEmpty(state.LastManifest) &&
            !string.Equals(state.LastManifest, manifest.Version, StringComparison.Ordinal);
        if (result.Downloaded > 0 || result.Removed > 0 || serverChanged || newPackage)
        {
            string cache = Path.Combine(gameFolder, "Cache");
            try
            {
                if (Directory.Exists(cache)) { Directory.Delete(cache, true); result.CacheCleared = true; }
            }
            catch { }
            // A cache that could not go (a file still locked) is tried again on the next start.
            if (state != null && !Directory.Exists(cache)) state.ServerRevision = manifest.ServerRevision ?? "";
        }
        else if (state != null && string.IsNullOrEmpty(state.ServerRevision)) state.ServerRevision = manifest.ServerRevision ?? "";

        if (state != null) HdSwitches.Apply(gameFolder, state);
        // The CoA package's CoAVolFog.ini has Overlay=0; on a Lumenveil client that switches the in-game settings
        // window and Ctrl+F7 (and the other keys) off. Keep the choice's keys working after an update.
        if (Visuals.Read(gameFolder) == Visuals.Lumenveil) Visuals.EnableOverlay(gameFolder);
        result.Shaders = await TranslateShadersAsync(gameFolder, progress);
        progress.Report(new UpdateProgress("Writing the realm address ...", 100, ""));
        WriteRealm(gameFolder, manifest.RealmAddress, manifest.Realm);
        return result;
    }

    const string ShaderManifest = "VulkanShaders/manifest.txt";

    // Azeroth Remastered (Vulkan) draws a shader only through a module made from this PC's own archives; the server's
    // set misses the ones its game folder lacks. Null when nothing was to do, else one line for the player.
    static Task<string> TranslateShadersAsync(string gameFolder, IProgress<UpdateProgress> progress)
    {
        bool remastered = Visuals.Read(gameFolder) == Visuals.AzerothRemastered;
        if (!ClientShaders.Missing(gameFolder) && (!remastered || ClientAzerothRemastered.Installed(gameFolder))) return Task.FromResult<string>(null);
        Action<string, long, long> report = (text, done, total) =>
            progress.Report(new UpdateProgress(text, total > 0 ? Percent((int)(done / 1024), (int)(total / 1024)) : 100, ""));
        return Task.Run(() =>
        {
            // Mado's data first: its shader set is what the translation adds to.
            string data = ClientAzerothRemastered.Ensure(gameFolder, remastered, report);
            string shaders = ClientShaders.Ensure(gameFolder, report);
            return data == null ? shaders : shaders == null ? data : data + " " + shaders;
        });
    }

    static int Percent(int done, int total) => total <= 0 ? 100 : Math.Clamp((int)(done * 100L / total), 0, 100);

    static string Norm(string path) => (path ?? "").Replace('\\', '/');

    /// <summary>
    /// Files a player may keep in their own version: settings and DLLs in the game folder itself (dxvk.conf, d3d9.dll and
    /// dxgi.dll of another DXVK build, a Lumenveil ini). The game's exe and everything under Data and Interface are always
    /// the server's.
    /// </summary>
    static bool Keepable(string path)
    {
        string norm = Norm(path);
        if (norm.Contains('/') || HdSwitches.Optional(norm)) return false;
        string ext = Path.GetExtension(norm);
        return ext.Equals(".dll", StringComparison.OrdinalIgnoreCase) || ext.Equals(".conf", StringComparison.OrdinalIgnoreCase) ||
               ext.Equals(".ini", StringComparison.OrdinalIgnoreCase);
    }

    /// <summary>
    /// A keepable file that differs from the server's: kept without asking while the server's version is the one the player
    /// already answered for; otherwise the player is asked (no question asked: the server's version wins).
    /// </summary>
    static bool KeepOwn(ManifestFile file, LocalState state, Func<string, bool> keepOwn)
    {
        string key = Norm(file.Path);
        if (state.Kept.TryGetValue(key, out var answered) && string.Equals(answered, file.Sha256, StringComparison.OrdinalIgnoreCase))
            return true;
        if (keepOwn == null || !keepOwn(file.Path))
        {
            state.Kept.Remove(key);
            return false;
        }
        state.Kept[key] = file.Sha256;
        return true;
    }

    static bool IsProtectedFile(string path)
    {
        string ext = Path.GetExtension(path);
        return ext.Equals(".exe", StringComparison.OrdinalIgnoreCase) || ext.Equals(".dll", StringComparison.OrdinalIgnoreCase);
    }

    static string SafeTarget(string root, string relative)
    {
        if (string.IsNullOrWhiteSpace(relative) || relative.StartsWith("/") || relative.StartsWith("\\") ||
            relative.Contains(":") || relative.Contains(".."))
            throw new InvalidOperationException("The manifest contains an unsafe path: " + relative);
        string full = Path.GetFullPath(Path.Combine(root, relative.Replace('/', Path.DirectorySeparatorChar)));
        if (!full.StartsWith(root, StringComparison.OrdinalIgnoreCase))
            throw new InvalidOperationException("The manifest contains a path outside the game folder: " + relative);
        return full;
    }

    static string ResolveUrl(string portalUrl, string fileUrl)
    {
        if (Uri.TryCreate(fileUrl, UriKind.Absolute, out var absolute) &&
            (absolute.Scheme == Uri.UriSchemeHttp || absolute.Scheme == Uri.UriSchemeHttps))
            return absolute.ToString();
        if (!Uri.TryCreate((portalUrl ?? "").TrimEnd('/') + "/", UriKind.Absolute, out var baseUri) ||
            (baseUri.Scheme != Uri.UriSchemeHttp && baseUri.Scheme != Uri.UriSchemeHttps))
            throw new InvalidOperationException("The launcher has no valid portal address.");
        return new Uri(baseUri, fileUrl.TrimStart('/')).ToString();
    }

    static async Task DownloadAsync(string url, string target, CancellationToken cancel)
    {
        using var response = await Http.GetAsync(url, HttpCompletionOption.ResponseHeadersRead, cancel);
        response.EnsureSuccessStatusCode();
        await using var input = await response.Content.ReadAsStreamAsync(cancel);
        await using var output = new FileStream(target, FileMode.Create, FileAccess.Write, FileShare.None, 131072, true);
        await input.CopyToAsync(output, 131072, cancel);
    }

    static string Stamp(string path)
    {
        var info = new FileInfo(path);
        return info.Length + "|" + info.LastWriteTimeUtc.Ticks;
    }

    /// <summary>The file's SHA-256, from the state's record when size and write time are unchanged.</summary>
    static async Task<string> CachedHashAsync(string path, LocalState state, CancellationToken cancel)
    {
        string stamp = Stamp(path);
        if (state != null && state.Checked.TryGetValue(path, out var known) && known.StartsWith(stamp + "|", StringComparison.Ordinal))
            return known.Substring(stamp.Length + 1);
        string hash = await HashAsync(path, cancel);
        Remember(state, path, hash);
        return hash;
    }

    static void Remember(LocalState state, string path, string hash)
    {
        if (state == null) return;
        try { state.Checked[path] = Stamp(path) + "|" + hash; } catch { }
    }

    static async Task<string> HashAsync(string path, CancellationToken cancel)
    {
        await using var stream = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.Read, 131072, true);
        using var sha = SHA256.Create();
        byte[] hash = await sha.ComputeHashAsync(stream, cancel);
        return Convert.ToHexString(hash);
    }

    static void WriteRealm(string gameFolder, string address, string realm)
    {
        address = (address ?? "").Trim();
        if (address.Length == 0) throw new InvalidOperationException("The server did not send a realm address.");
        string data = Path.Combine(gameFolder, "Data");
        var lists = new List<string>();
        if (Directory.Exists(data))
        {
            foreach (string dir in Directory.GetDirectories(data))
                if (Regex.IsMatch(Path.GetFileName(dir), "^[a-z]{2}[A-Z]{2}$"))
                    lists.Add(Path.Combine(dir, "realmlist.wtf"));
            foreach (string file in Directory.GetFiles(data, "realmlist.wtf", SearchOption.AllDirectories))
                lists.Add(file);
        }
        if (lists.Count == 0)
        {
            Directory.CreateDirectory(Path.Combine(data, "enUS"));
            lists.Add(Path.Combine(data, "enUS", "realmlist.wtf"));
        }
        foreach (string file in lists.Distinct(StringComparer.OrdinalIgnoreCase))
            WriteRealmlist(file, address);

        string wtf = Path.Combine(gameFolder, "WTF");
        Directory.CreateDirectory(wtf);
        string config = Path.Combine(wtf, "Config.wtf");
        WriteConfig(config, address, realm);
    }

    static void WriteRealmlist(string file, string address)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(file)!);
        string old = File.Exists(file) ? File.ReadAllText(file) : "";
        var lines = old.Replace("\r\n", "\n").Split('\n').Where(l => l.Trim().Length > 0).ToList();
        string want = "set realmlist " + address;
        bool found = false;
        for (int i = 0; i < lines.Count; i++)
        {
            if (!RealmLine.IsMatch(lines[i])) continue;
            if (found) { lines.RemoveAt(i--); continue; }
            lines[i] = want;
            found = true;
        }
        if (!found) lines.Insert(0, want);
        File.WriteAllText(file, string.Join("\r\n", lines) + "\r\n", new UTF8Encoding(false));
    }

    static void WriteConfig(string file, string address, string realm)
    {
        string old = File.Exists(file) ? File.ReadAllText(file) : "";
        var lines = old.Replace("\r\n", "\n").Split('\n').ToList();
        if (lines.Count > 0 && lines[^1].Length == 0) lines.RemoveAt(lines.Count - 1);
        string want = "SET realmList \"" + address + "\"";
        bool found = false;
        for (int i = 0; i < lines.Count; i++)
        {
            if (!ConfigRealm.IsMatch(lines[i])) continue;
            if (found) { lines.RemoveAt(i--); continue; }
            lines[i] = want;
            found = true;
        }
        if (!found) lines.Add(want);
        if (!string.IsNullOrWhiteSpace(realm))
        {
            string name = "SET realmName \"" + realm.Replace("\"", "") + "\"";
            bool hasName = false;
            for (int i = 0; i < lines.Count; i++)
            {
                if (!ConfigName.IsMatch(lines[i])) continue;
                if (hasName) { lines.RemoveAt(i--); continue; }
                lines[i] = name;
                hasName = true;
            }
            if (!hasName) lines.Add(name);
        }
        File.WriteAllText(file, string.Join("\r\n", lines) + "\r\n", new UTF8Encoding(false));
    }
}

/// <summary>
/// The optional parts the server may ship: the HD pack's archives, LuxVelum (AFK Realm's HD pack page) and the Add-ons by
/// AFK Realm (Hearthbound UI). Each player opts in; until then they are not downloaded, and switching one off parks its files
/// as ".off". All need a restart of the game.
/// </summary>
internal static class HdSwitches
{
    public const string Off = ".off";
    static readonly Regex HdArchive = new(@"^Data/patch-(ZX[A-Z0-9-]*|AAP|AAS)\.MPQ$", RegexOptions.IgnoreCase);
    static readonly string[] LuxFiles = { "LuxVelum64.dll", "LuxVelum.ini", "fogdata.bin", "waterdata.bin" };
    // Hearthbound UI, as AFK Realm's AfkAddons ships it: its two archives, the locale copy and its add-on folder
    static readonly string[] HbFiles = { "Data/patch-HB.MPQ", "Data/patch-HBU.MPQ", "Data/enUS/patch-enUS-Z.MPQ", "Data/patch-ZZZZZZZZZ-HBL.MPQ",
        "InnCast.cfg", "InnWalk.cfg" }; // the Living Inn
    const string HbAddon = "Interface/AddOns/HearthboundUI/";

    static string Norm(string path) => (path ?? "").Replace('\\', '/');
    static bool IsHd(string path) => HdArchive.IsMatch(Norm(path));
    static bool IsLux(string path) => LuxFiles.Any(f => string.Equals(Norm(path), f, StringComparison.OrdinalIgnoreCase));
    public static bool IsHb(string path) => HbFiles.Any(f => string.Equals(Norm(path), f, StringComparison.OrdinalIgnoreCase)) ||
        Norm(path).StartsWith(HbAddon, StringComparison.OrdinalIgnoreCase);

    public static bool Optional(string path) => IsHd(path) || IsLux(path) || IsHb(path);
    public static bool Wanted(string path, LocalState state) => IsHb(path) ? state.HbOn : IsHd(path) ? state.HdOn : state.LuxOn;

    /// <summary>Parks or restores the files of every switch in the game folder.</summary>
    public static void Apply(string gameFolder, LocalState state)
    {
        var files = new List<string>();
        string data = Path.Combine(gameFolder, "Data");
        if (Directory.Exists(data)) files.AddRange(Directory.GetFiles(data, "patch-*.MPQ*").Select(f => "Data/" + Path.GetFileName(f)));
        files.AddRange(LuxFiles.Concat(HbFiles).SelectMany(f => new[] { f, f + Off }).Where(f => File.Exists(Path.Combine(gameFolder, f))));
        string addon = Path.Combine(gameFolder, HbAddon.TrimEnd('/').Replace('/', Path.DirectorySeparatorChar));
        if (Directory.Exists(addon))
            files.AddRange(Directory.GetFiles(addon, "*", SearchOption.AllDirectories)
                .Select(f => Path.GetRelativePath(gameFolder, f).Replace(Path.DirectorySeparatorChar, '/')));
        foreach (string rel in files.Distinct(StringComparer.OrdinalIgnoreCase))
        {
            bool parked = rel.EndsWith(Off, StringComparison.OrdinalIgnoreCase);
            string active = parked ? rel.Substring(0, rel.Length - Off.Length) : rel;
            if (!Optional(active)) continue;
            string full = Path.Combine(gameFolder, rel.Replace('/', Path.DirectorySeparatorChar));
            string activeFull = Path.Combine(gameFolder, active.Replace('/', Path.DirectorySeparatorChar));
            bool wanted = Wanted(active, state);
            if (!wanted && !parked) File.Move(full, full + Off, true);
            else if (wanted && parked && !File.Exists(activeFull)) File.Move(full, activeFull);
        }
    }

    /// <summary>The server offers Hearthbound UI: its files are among the manifest's optional ones.</summary>
    public static bool HbOffered(Manifest manifest) => manifest?.Optional?.Any(f => IsHb(f.Path)) == true;
}
