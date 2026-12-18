# Вернуть стандартные закреплённые значки на панель задач (Microsoft Edge и Microsoft Store)
# Restore default pinned taskbar icons (Microsoft Edge and Microsoft Store)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Пуск -> ПКМ по нужному приложению (Edge, Microsoft Store и др.) -> Дополнительно -> «Закрепить на панели задач»
#   EN: Start -> Right-click desired app (Edge, Microsoft Store, etc.) -> More -> "Pin to taskbar"
#
# Примечание / Note: на части сборок Windows 10/11 программное закрепление (Pin) ограничено системой —
# если значок не появился, закрепите нужные приложения вручную через меню «Пуск».

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class TaskbarPinShellRes {
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    private static extern IntPtr LoadLibraryEx(string lpFileName, IntPtr hFile, uint dwFlags);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    private static extern int LoadString(IntPtr hInstance, uint uID, StringBuilder lpBuffer, int nBufferMax);
    [DllImport("kernel32.dll")]
    private static extern bool FreeLibrary(IntPtr hModule);
    public static string GetString(string dll, uint id) {
        IntPtr h = LoadLibraryEx(dll, IntPtr.Zero, 2);
        if (h == IntPtr.Zero) return null;
        try {
            var sb = new StringBuilder(256);
            int n = LoadString(h, id, sb, sb.Capacity);
            return n > 0 ? sb.ToString() : null;
        } finally { FreeLibrary(h); }
    }
}
"@ -ErrorAction SilentlyContinue

$pinLocalized = [TaskbarPinShellRes]::GetString("shell32.dll", 5386)
if ($pinLocalized) { $pinLocalized = $pinLocalized -replace '&', '' }

$shell   = New-Object -ComObject Shell.Application
$appsNs  = $shell.Namespace('shell:::{4234d49b-0245-4df3-b780-3893943456e1}')
$targets = @('MSEdge', 'Microsoft.WindowsStore_8wekyb3d8bbwe!App')
$pinned  = 0

if ($appsNs) {
    foreach ($item in $appsNs.Items()) {
        $p = "$($item.Path)"
        if ($targets -contains $p) {
            foreach ($verb in $item.Verbs()) {
                $clean = $verb.Name -replace '&', ''
                if (($pinLocalized -and $clean -ieq $pinLocalized) -or $clean -match 'Pin to taskbar|Закрепить на панели задач|Закріпити на панелі завдань') {
                    $verb.DoIt()
                    $pinned++
                    Write-Host "Pinned back: $($item.Name)"
                    break
                }
            }
        }
    }
}

[System.Runtime.InteropServices.Marshal]::ReleaseComObject($shell) | Out-Null

if ($pinned -eq 0) {
    Write-Host "Windows restricted programmatic pinning on this build. Pin apps manually via Start -> Right-click -> Pin to taskbar."
} else {
    Write-Host "Restored $pinned default taskbar pins."
}
