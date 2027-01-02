using System.Diagnostics;

namespace AfkClient;

internal static class Game
{
    // AFK64.exe is the client AFK installs; the others keep older or plain clients working.
    static readonly string[] ExeNames = { "AFK64.exe", "CoACustomRace.exe", "CoA64.exe", "Ascension.exe", "Ascension-b.exe", "Wow.exe" };

    public static bool IsClientFolder(string folder)
    {
        try
        {
            return !string.IsNullOrWhiteSpace(folder) &&
                Directory.Exists(folder) &&
                Directory.Exists(Path.Combine(folder, "Data"));
        }
        catch { return false; }
    }

    public static string FindExe(string folder)
    {
        foreach (string name in ExeNames)
        {
            string file = Path.Combine(folder, name);
            if (File.Exists(file)) return file;
        }
        return null;
    }

    public static bool IsRunning(string folder)
    {
        try
        {
            foreach (string name in ExeNames)
            {
                foreach (var process in Process.GetProcessesByName(Path.GetFileNameWithoutExtension(name)))
                {
                    try
                    {
                        string file = process.MainModule?.FileName;
                        if (!string.IsNullOrEmpty(file) &&
                            Path.GetFullPath(file).StartsWith(Path.GetFullPath(folder).TrimEnd('\\') + "\\", StringComparison.OrdinalIgnoreCase))
                            return true;
                    }
                    catch { }
                }
            }
        }
        catch { }
        return false;
    }

    /// <summary>
    /// Empties the game's Cache. File by file: one that is write-protected or still held by a game that is just closing
    /// used to stop the whole deletion, without a word. Returns how many files would not go (0: the cache is empty).
    /// </summary>
    public static int ClearCache(string folder)
    {
        string cache = Path.Combine(folder, "Cache");
        int left = 0;
        for (int attempt = 0; attempt < 4; attempt++)
        {
            if (attempt > 0) Thread.Sleep(500);
            left = 0;
            try
            {
                if (!Directory.Exists(cache)) return 0;
                foreach (string file in Directory.GetFiles(cache, "*", SearchOption.AllDirectories))
                {
                    try { File.SetAttributes(file, FileAttributes.Normal); File.Delete(file); }
                    catch { left++; }
                }
                if (left == 0) { try { Directory.Delete(cache, true); } catch { } return 0; }
            }
            catch { left = Math.Max(left, 1); }
        }
        return left;
    }

    /// <summary>Starts the game with an empty Cache. Returns how many cache files would not go.</summary>
    public static int Launch(string folder)
    {
        string exe = FindExe(folder);
        if (exe == null) throw new InvalidOperationException("The game folder has no AFK64.exe, CoACustomRace.exe, CoA64.exe, Ascension.exe or Wow.exe.");
        if (IsRunning(folder)) throw new InvalidOperationException("The game is already running.");
        // Module and database changes alter items, creatures and quests without a new server revision; the client
        // would keep showing the old values from its Cache, so every start begins with an empty one.
        int left = ClearCache(folder);
        Process.Start(new ProcessStartInfo(exe) { WorkingDirectory = folder, UseShellExecute = true });
        return left;
    }

    public static void OpenUrl(string url)
    {
        if (!Uri.TryCreate(url, UriKind.Absolute, out var uri) ||
            (uri.Scheme != Uri.UriSchemeHttp && uri.Scheme != Uri.UriSchemeHttps)) return;
        Process.Start(new ProcessStartInfo(uri.ToString()) { UseShellExecute = true });
    }
}
