using System.Diagnostics;
using Microsoft.Win32;

namespace AfkClient;

/// <summary>sahnetee's Spoken Players voicepack on this PC: Windows voices that Companion Voice speaks with. Its own
/// setup installs it (we never ship the voices); this downloads that setup from his site and starts it.</summary>
internal static class Spoken
{
    const string SetupUrl = "https://spokenplayers.sahnet.ee/download/SpokenPlayersVoicepack-Setup.exe";

    public static int Voices()
    {
        try
        {
            using var hk = RegistryKey.OpenBaseKey(RegistryHive.LocalMachine, RegistryView.Registry64);
            using var k = hk.OpenSubKey(@"SOFTWARE\Microsoft\Speech\Voices\Tokens");
            return k == null ? 0 : k.GetSubKeyNames().Count(n => n.StartsWith("SpokenPlayers_", StringComparison.OrdinalIgnoreCase));
        }
        catch { return 0; }
    }

    public static async Task<int> InstallAsync(Action<string, int> report)
    {
        string dir = Path.Combine(Path.GetTempPath(), "AFK Client");
        Directory.CreateDirectory(dir);
        string setup = Path.Combine(dir, "SpokenPlayersVoicepack-Setup.exe");
        using (var http = new HttpClient { Timeout = TimeSpan.FromMinutes(10) })
        using (var resp = await http.GetAsync(SetupUrl, HttpCompletionOption.ResponseHeadersRead))
        {
            resp.EnsureSuccessStatusCode();
            long total = resp.Content.Headers.ContentLength ?? 0, done = 0;
            await using var src = await resp.Content.ReadAsStreamAsync();
            await using var dst = File.Create(setup);
            var buffer = new byte[256 * 1024];
            int n;
            while ((n = await src.ReadAsync(buffer)) > 0)
            {
                await dst.WriteAsync(buffer.AsMemory(0, n));
                done += n;
                report("Downloading the Spoken Players setup ...", total > 0 ? (int)(done * 100 / total) : -1);
            }
        }
        report("The Spoken Players setup is open: choose your game and races there.", -1);
        using (var p = Process.Start(new ProcessStartInfo(setup) { UseShellExecute = true, Verb = "runas" }))
            if (p != null) await p.WaitForExitAsync();
        return Voices();
    }
}
