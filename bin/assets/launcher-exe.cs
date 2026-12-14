// Kauê Modz Launcher.exe v1.1.1: 1 só .exe.
// - Ao lado de bin\launcher.ps1 (pacote completo): abre o launcher local.
// - Sozinho: baixa o pacote completo da Release mais nova, instala em
//   %LOCALAPPDATA%\KaueModz\app (mods em %LOCALAPPDATA%\KaueModz\mods) e abre.
// Compilado com: csc /target:winexe /win32icon:bin\assets\icon.ico /out:"Kauê Modz Launcher.exe" bin\assets\launcher-exe.cs
using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Net;
using System.Windows.Forms;

[assembly: System.Reflection.AssemblyTitle("Kauê Modz Launcher")]
[assembly: System.Reflection.AssemblyProduct("Kauê Modz")]
[assembly: System.Reflection.AssemblyVersion("1.1.1.0")]

static class KaueModzLauncher {
    static void RunLauncher(string appDir) {
        string script = Path.Combine(appDir, "bin", "launcher.ps1");
        var psi = new ProcessStartInfo("powershell.exe",
            "-NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File \"" + script + "\"");
        psi.WorkingDirectory = appDir;
        psi.UseShellExecute = false;
        psi.CreateNoWindow = true;
        Process.Start(psi);
    }
    [STAThread]
    static void Main() {
        string here = AppDomain.CurrentDomain.BaseDirectory;
        if (File.Exists(Path.Combine(here, "bin", "launcher.ps1"))) { RunLauncher(here); return; }
        string root = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "KaueModz");
        string app = Path.Combine(root, "app");
        Directory.CreateDirectory(Path.Combine(root, "mods"));
        if (File.Exists(Path.Combine(app, "bin", "launcher.ps1")) &&
            File.Exists(Path.Combine(app, "bin", "vodka.exe"))) { RunLauncher(app); return; }
        try {
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
            MessageBox.Show("Primeira vez: vou baixar o Kauê Modz e instalar em AppData\\Local\\KaueModz. Pode demorar um pouco.", "Kauê Modz");
            string api;
            using (var wc = new WebClient()) {
                wc.Headers.Add("User-Agent", "Kaue-Modz");
                api = wc.DownloadString("https://api.github.com/repos/kaueyago/Kaue-Modz/releases/latest");
            }
            string url = null;
            foreach (string part in api.Split('"')) {
                if (part.StartsWith("https://github.com/kaueyago/Kaue-Modz/releases/download/") &&
                    part.Contains("Kaue-Modz-v") && part.EndsWith(".zip") && !part.Contains("update") && !part.Contains("Menu")) { url = part; break; }
            }
            if (url == null) throw new Exception("pacote nao encontrado na Release");
            string tmp = Path.Combine(Path.GetTempPath(), "kaue-modz-" + Guid.NewGuid().ToString("N"));
            Directory.CreateDirectory(tmp);
            string zip = Path.Combine(tmp, "pkg.zip");
            using (var wc = new WebClient()) { wc.Headers.Add("User-Agent", "Kaue-Modz"); wc.DownloadFile(url, zip); }
            ZipFile.ExtractToDirectory(zip, tmp);
            string found = null;
            foreach (string d in Directory.GetDirectories(tmp, "*", SearchOption.AllDirectories))
                if (File.Exists(Path.Combine(d, "bin", "launcher.ps1"))) { found = d; break; }
            if (found == null) throw new Exception("pacote sem launcher");
            if (Directory.Exists(app)) Directory.Delete(app, true);
            Directory.Move(found, app);
            RunLauncher(app);
        } catch (Exception ex) {
            MessageBox.Show("Nao deu para instalar o Kauê Modz:\n" + ex.Message +
                "\n\nBaixe o pacote completo em https://github.com/kaueyago/Kaue-Modz/releases/latest", "Kauê Modz");
        }
    }
}
