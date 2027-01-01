#requires -Version 5.1
<#
.SYNOPSIS
    Builds, updates and configures a Conquest of Azeroth (AzerothCore + Playerbots)
    server from source, on Windows 10/11 (Windows PowerShell 5.1) or on Linux (PowerShell 7).

.DESCRIPTION
    This is the engine behind the AFK Realm app. It can also run on its own:

        powershell -ExecutionPolicy Bypass -File engine.ps1                  (interactive)
        powershell -ExecutionPolicy Bypass -File engine.ps1 -NonInteractive -Mode Install

    Modes
        Install   first installation (a clean rebuild if a server already exists)
        Update    fetch new commits of the core, Playerbots and custom modules;
                  rebuild incrementally only when something changed
        Rebuild   build the current versions again (no update), with your own patches; -Clean for a clean build
        Setup     database, world data and configuration only, no compiling
        Backup    snapshot of the server: programs, configs, databases and versions
        Restore   roll the server back to a snapshot (-Snapshot <folder name>)
        RestoreParts  take only parts of a snapshot (-Snapshot <folder name or full path>,
                  -Parts "accounts,characters,settings"); the snapshot may come from another server
        Modules   add modules (-AddModules "<git url>;...") and/or remove them
                  (-RemoveModules "<folder name>;..."), rebuild, record or undo
                  their database changes

    In -NonInteractive mode the database password is read from the environment
    variable AC_DB_PASSWORD and progress is reported as machine-readable lines:
        ##AC|PHASE|<id>|<text>    ##AC|CHANGE|<text>    ##AC|SOURCES|<count>
        ##AC|NOTE|<text>          (module results worth showing at the end)
        ##AC|DONE|ok|uptodate     ##AC|FAIL|<message>
#>
[CmdletBinding()]
param(
    [string]$InstallRoot = '',
    [ValidateRange(1024, 65535)][int]$DatabasePort = 3307,
    [ValidateSet('', 'Install', 'Update', 'Rebuild', 'Setup', 'Backup', 'Restore', 'RestoreParts', 'Modules')][string]$Mode = '',
    [string]$Snapshot = '',
    [string]$Parts = '',
    [string]$AddModules = '',
    [string]$RemoveModules = '',
    # Update only: the modules are brought up to date and the server is built again, the CoA core and Playerbots stay
    # at the versions the server has (a module fix without the risk of a new core).
    [switch]$ModulesOnly,
    # Update only: the CoA core and Playerbots move to their newest versions, the modules stay at theirs.
    [switch]$CoreOnly,
    # Rebuild only: throw the build files away and compile everything (slow); without it the build is incremental.
    [switch]$Clean,
    [switch]$NonInteractive
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
if ($NonInteractive) { try { [Console]::OutputEncoding = New-Object Text.UTF8Encoding($false) } catch { } }
# Text piped into mysql.exe (Invoke-Sql) is sent as UTF-8; Windows PowerShell 5.1 would send ASCII.
$OutputEncoding = New-Object Text.UTF8Encoding($false)

# Windows or Linux. Windows PowerShell 5.1 has no $IsWindows, so the path separator decides.
$OnWindows = [IO.Path]::DirectorySeparatorChar -eq '\'
# The name of a program file: worldserver.exe on Windows, worldserver on Linux.
function Exe([string]$Name) { if ($OnWindows) { return "$Name.exe" } else { return $Name } }

# =============================================================================
#  Server profile - everything specific to the Conquest of Azeroth project
# =============================================================================
$Project = @{
    Name       = 'Conquest of Azeroth'
    # Every build uses the newest commit of these branches. Revision is filled in at
    # run time and recorded in Dependencies\revisions.txt, so the log and later
    # repairs know exactly which code was built.
    # Moved = earlier addresses of the same repository; a revision recorded under one of them still counts.
    Core       = @{ Repo = 'https://github.com/Conquest-of-AzerothCore/azerothcore-wotlk-coa.git'; Branch = 'main'; Revision = ''
                    Moved = @('https://github.com/jealous-sound/azerothcore-wotlk-coa.git') }
    Playerbots = @{ Repo = 'https://github.com/Zyth45/mod-playerbots.git'; Branch = 'coa'; Revision = ''; Folder = 'mod-playerbots'; Moved = @() }
    # Zyth45's Dungeon Clear is part of the server itself, like Playerbots: always downloaded and built, never removable.
    DungeonClear = @{ Repo = 'https://github.com/Zyth45/mod-dungeon-clear.git'; Branch = 'coa'; Revision = ''; Folder = 'mod-dungeon-clear'; Moved = @() }
    # The CoA fork ships its world content as a versioned package with its own importer.
    WorldImporter = 'apps\coa-world\world_data.py'
}

# Third-party downloads, pinned to exact files and checksums.
$Downloads = @{
    Boost   = @{ Version = '1.87.0'; Folder = 'boost_1_87_0'; MinBytes = 200MB
                 Url = 'https://archives.boost.io/release/1.87.0/binaries/boost_1_87_0-msvc-14.3-64.exe'
                 Sha256 = '7b204c1cfa1a41f771361d23a99d3b4d5d677d7b52064eb73f37ba47b2d238bb' }
    MySql   = @{ Version = '8.4.9'; MinBytes = 200MB
                 Url = 'https://cdn.mysql.com/archives/mysql-8.4/mysql-8.4.9-winx64.zip'
                 Sha256 = '5795ba250e89290f7507ed3bcc6a655be373616abb58b877acdea71e1b8f4e8c' }
    OpenSsl = @{ Version = '3.5.7'; MinBytes = 30MB
                 Url = 'https://download.firedaemon.com/FireDaemon-OpenSSL/openssl-3.5.7.zip'
                 Sha256 = '2591459A06A6DF2D2E2B23B02A28D7C180B95C02FB4965099A708B7365A74014' }
    Python  = @{ Version = '3.13.15'; MinBytes = 5MB
                 Url = 'https://www.python.org/ftp/python/3.13.15/python-3.13.15-embed-amd64.zip'
                 Sha256 = 'd1f04d990aee1253d8569e8e5104e30fa9f5fa830899f14843448872d936a2cf' }
    # Reads the CoA client's MPQ archives for apps\coa-dbc\client_dbc.py.
    MpqCli  = @{ Version = '0.9.9'; MinBytes = 500KB
                 Url = 'https://github.com/thegraydot/mpqcli/releases/download/v0.9.9/mpqcli-windows-amd64.exe'
                 Sha256 = 'c4b1d04ad84f18c90157389c1bfa69a85e45dc153c2f390d32e814c713d5350d' }
    # Linux: the official MySQL build for any glibc 2.28 system (no AppArmor rules, nothing installed system-wide).
    MySqlLinux = @{ Version = '8.4.9'; MinBytes = 40MB
                 Url = 'https://cdn.mysql.com/archives/mysql-8.4/mysql-8.4.9-linux-glibc2.28-x86_64-minimal.tar.xz'
                 Sha256 = '' }
    MpqCliLinux = @{ Version = '0.9.9'; MinBytes = 500KB
                 Url = 'https://github.com/thegraydot/mpqcli/releases/download/v0.9.9/mpqcli-linux-amd64-musl'
                 Sha256 = '12755a0a12b4b6a60baaf88e9d568b2ca99ebed5414d51e9ff689ee37387c4fe' }
    VsBootstrapper = 'https://aka.ms/vs/17/release/vs_BuildTools.exe'
    MinimumCMake = [version]'3.27.0'
}

# =============================================================================
#  Paths
# =============================================================================
if (-not $InstallRoot) { $InstallRoot = $PSScriptRoot }
$InstallRoot = [IO.Path]::GetFullPath($InstallRoot).TrimEnd('\', '/')
if (-not $InstallRoot) { $InstallRoot = '/' }
$Paths = @{
    Root        = $InstallRoot
    Deps        = Join-Path $InstallRoot 'Dependencies'
    Downloads   = Join-Path $InstallRoot 'Dependencies\Downloads'
    Source      = Join-Path $InstallRoot 'Dependencies\Source'
    Build       = Join-Path $InstallRoot 'Dependencies\Build'
    Server      = Join-Path $InstallRoot 'Server'
    ServerBin   = $(if ($OnWindows) { Join-Path $InstallRoot 'Server' } else { Join-Path $InstallRoot 'Server/bin' })
    Configs     = Join-Path $InstallRoot 'Server\configs'
    Data        = Join-Path $InstallRoot 'Server\Data'
    Db          = Join-Path $InstallRoot 'DB'
    MySql       = Join-Path $InstallRoot 'DB\mysql'
    DbData      = Join-Path $InstallRoot 'DB\data'
    MyIni       = Join-Path $InstallRoot 'DB\my.ini'
    Logs        = Join-Path $InstallRoot 'logs'
    Log         = Join-Path $InstallRoot 'logs\install.log'
    Revisions   = Join-Path $InstallRoot 'Dependencies\revisions.txt'
    BuildMarker = Join-Path $InstallRoot 'Dependencies\last-successful-build.txt'
    Backups     = Join-Path $InstallRoot 'Backups'
    ModuleList  = Join-Path $InstallRoot 'Dependencies\modules.txt'
    ModuleTrash = Join-Path $InstallRoot 'Dependencies\ModulesRemoved'
    ModuleSettings = Join-Path $InstallRoot 'Dependencies\module-settings.txt'
    # The owner's own changes to the source code, as .patch files: Patches\core and Patches\mod-playerbots. They are put
    # into every build after the module patches, so a change made by hand survives updates and rebuilds.
    OwnPatches  = Join-Path $InstallRoot 'Patches'
    # EsteriaWoW only: the game client (wowdecomp), its build folder and the programs built from it.
    ClientSource = Join-Path $InstallRoot 'Dependencies\ClientSource'
    ClientBuild  = Join-Path $InstallRoot 'Dependencies\ClientBuild'
    ClientExe    = Join-Path $InstallRoot 'Dependencies\ClientExe'
}
# The kind of server, chosen when it was set up (Dependencies\server-kind.txt, written by AFK Realm before the first
# run): 'coa' = Conquest of Azeroth (the default, also for every server set up before there was a choice),
# 'azerothcore' = AzerothCore with Playerbots and Dungeon Clear (the Playerbot branch of the mod-playerbots project's
# AzerothCore: the stock core plus the hooks the bots need), 'esteria' = EsteriaWoW (AzerothCore with its own races,
# Eluna and its modules, Playerbots and Dungeon Clear among them, all in one repository).
$ServerKind = 'coa'
$kindFile = Join-Path $Paths.Deps 'server-kind.txt'
if (Test-Path -LiteralPath $kindFile) {
    $k = ([IO.File]::ReadAllText($kindFile)).Trim().ToLowerInvariant()
    if ($k -eq 'azerothcore' -or $k -eq 'esteria') { $ServerKind = $k }
}
# Playerbots and Dungeon Clear are repositories of their own on CoA and AzerothCore (Separate); on EsteriaWoW they are
# part of the core's repository.
$Project.Playerbots.Separate = $true
$Project.DungeonClear.Separate = $true
if ($ServerKind -eq 'azerothcore') {
    $Project.Name = 'AzerothCore'
    $Project.Core = @{ Repo = 'https://github.com/mod-playerbots/azerothcore-wotlk.git'; Branch = 'Playerbot'; Revision = ''; Moved = @() }
    $Project.Playerbots = @{ Repo = 'https://github.com/mod-playerbots/mod-playerbots.git'; Branch = 'master'; Revision = ''; Folder = 'mod-playerbots'
                             Moved = @('https://github.com/liyunfan1223/mod-playerbots.git'); Separate = $true }
    $Project.DungeonClear = @{ Repo = 'https://github.com/Zyth45/mod-dungeon-clear.git'; Branch = 'master'; Revision = ''; Folder = 'mod-dungeon-clear'; Moved = @(); Separate = $true }
} elseif ($ServerKind -eq 'esteria') {
    $Project.Name = 'EsteriaWoW'
    # The repository is about 6 GB, most of it race material, design work and a copy of another core. Only what
    # the server is built and its database set up from is checked out (partial clone, sparse checkout); Eluna is
    # a submodule.
    # The AFKRealm branch: the state of EsteriaWoW its author keeps for AFK Realm.
    $Project.Core = @{ Repo = 'https://github.com/STRHercules/EsteriaWoW.git'; Branch = 'AFKRealm'; Revision = ''; Moved = @()
                       Sparse = @('apps', 'conf', 'data/sql', 'deps', 'env/dist/etc', 'modules', 'src'); Submodules = @('src/server/game/LuaEngine')
                       # Module folders of the repository that are not built: mod-attunement-plus is the old standalone
                       # copy of what mod-custom-server does now ("superseded" in its docs/status/Modules.md); its stat
                       # calls no longer exist in the core.
                       NotBuilt = @('mod-attunement-plus') }
    $Project.Playerbots.Separate = $false
    $Project.DungeonClear.Separate = $false
    # The game client the EsteriaWoW realm needs, rebuilt from source (wowdecomp, its AFKRealm branch) with every
    # update and put into the owner's game by AFK Realm. Checked out with LF line ends: its CMake compares SHA-256
    # sums of checked-in files (Repair-ClientGeneratedHashes).
    $Project.Client = @{ Repo = 'https://github.com/STRHercules/wowdecomp.git'; Branch = 'AFKRealm'; Revision = ''; Moved = @(); Lf = $true }
}
$IsCoa = $ServerKind -eq 'coa'
$Paths.Modules = Join-Path $Paths.Source 'modules'
$Paths.Playerbots = Join-Path $Paths.Modules $Project.Playerbots.Folder
$Paths.DungeonClear = Join-Path $Paths.Modules $Project.DungeonClear.Folder
# The repositories downloaded next to the core (Playerbots and Dungeon Clear on CoA), with their folders.
# MovesWithCore: updated together with the core (-CoreOnly), not with the modules.
function Get-ExtraParts {
    $list = @()
    if ($Project.Playerbots.Separate) { $list += @{ Name = 'Playerbots'; Key = 'playerbots'; Item = $Project.Playerbots; Folder = $Paths.Playerbots; MovesWithCore = $true } }
    if ($Project.DungeonClear.Separate) { $list += @{ Name = 'Dungeon Clear'; Key = 'dungeon'; Item = $Project.DungeonClear; Folder = $Paths.DungeonClear; MovesWithCore = $false } }
    if ($ServerKind -eq 'esteria' -and $OnWindows) { $list += @{ Name = 'Esteria client'; Key = 'client'; Item = $Project.Client; Folder = $Paths.ClientSource; MovesWithCore = $true } }
    # unrolled: callers wrap the call in @() (an empty list gives nothing)
    return $list
}
# A long server folder makes the paths of the build longer than Windows' 260 characters: Boost's installer, the
# compiler and MSBuild then fail. A new server in a folder longer than 24 characters therefore builds through a short
# junction, <drive>\afk\<8 characters>, that leads to its Dependencies folder - the files stay where they are, only the
# paths the tools see are short. A server that has already been built at its long path keeps it.
function Use-ShortDependencies {
    if (-not $OnWindows) { return }                         # no 260-character limit on Linux
    $real = $Paths.Deps
    $marker = Join-Path $real 'short-path.txt'
    $short = $null
    if (Test-Path $marker) { $short = [IO.File]::ReadAllText($marker).Trim() }
    elseif ($InstallRoot.Length -gt 24 -and -not (Test-Path $Paths.BuildMarker)) {
        $sha = [Security.Cryptography.SHA1]::Create()
        $hash = -join ($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($InstallRoot.ToLowerInvariant()))[0..3] | ForEach-Object { $_.ToString('x2') })
        $short = Join-Path ([IO.Path]::GetPathRoot($InstallRoot)) "afk\$hash"
    }
    if (-not $short) { return }
    try {
        if (-not (Test-Path $short)) {
            New-Item -ItemType Directory -Force -Path (Split-Path $short) | Out-Null
            $out = & cmd.exe /c "mklink /J `"$short`" `"$real`"" 2>&1
            if ($LASTEXITCODE -ne 0) { throw "$out" }
        }
        [IO.File]::WriteAllText($marker, $short)
        # The junction has to lead to this very folder: the marker is seen through it.
        if (-not (Test-Path (Join-Path $short 'short-path.txt'))) { throw "$short leads somewhere else" }
    } catch {
        Remove-Item $marker -Force -ErrorAction SilentlyContinue
        Write-Log "The short path for the build could not be made ($($_.Exception.Message)); building at $real." Yellow
        return
    }
    foreach ($key in @('Deps', 'Downloads', 'Source', 'Build', 'Revisions', 'BuildMarker', 'ModuleList', 'ModuleTrash', 'ModuleSettings', 'ClientSource', 'ClientBuild', 'ClientExe')) {
        $Paths[$key] = $short + $Paths[$key].Substring($real.Length)
    }
    $Paths.Modules = Join-Path $Paths.Source 'modules'
    $Paths.Playerbots = Join-Path $Paths.Modules $Project.Playerbots.Folder
    $Paths.DungeonClear = Join-Path $Paths.Modules $Project.DungeonClear.Folder
    Write-Log "Long server folder: the build works through $short (it leads to $real)."
}

# SQL procedures that record and undo the database changes of modules (extracted next to this script).
$JournalSql = Join-Path $PSScriptRoot 'module-journal.sql'

# =============================================================================
#  Output and logging
# =============================================================================
# A text for the window of AFK Realm in a form it can translate: the English text with places ({0}, {1} ...)
# and the values, between marks (1: start, 2: next value, 3: end). AFK Realm shows it in the user's language;
# the log gets the English text (Plain). Values may be such texts themselves.
function Tr([string]$Format) {
    $values = @($args | ForEach-Object { [string]$_ })
    return ([string][char]1 + $Format + (($values | ForEach-Object { [string][char]2 + $_ }) -join '') + [string][char]3)
}
function Plain([string]$Text) {
    if ($null -eq $Text -or $Text.IndexOf([char]1) -lt 0) { return $Text }
    $rx = New-Object Text.RegularExpressions.Regex ('\x01([^\x01\x03]*)\x03')
    $evaluator = [Text.RegularExpressions.MatchEvaluator] {
        param($m)
        $p = $m.Groups[1].Value.Split([char]2)
        if ($p.Count -gt 1) { try { return ($p[0] -f [object[]]$p[1..($p.Count - 1)]) } catch { return ($p -join ' ') } }
        return $p[0]
    }
    for ($i = 0; $i -lt 10 -and $rx.IsMatch($Text); $i++) { $Text = $rx.Replace($Text, $evaluator) }
    return $Text
}
function Write-Log {
    param([string]$Text, [ConsoleColor]$Color = [ConsoleColor]::Gray)
    $Text = Plain $Text
    try { [IO.File]::AppendAllText($script:Paths.Log, ('{0:yyyy-MM-dd HH:mm:ss} {1}{2}' -f (Get-Date), $Text, [Environment]::NewLine), (New-Object Text.UTF8Encoding($false))) } catch { }
    Write-Host $Text -ForegroundColor $Color
}
function Write-Section([string]$Text) { Write-Log ''; Write-Log "=== $Text ===" Cyan }
function Send-Event([string]$Kind, [string]$Text = '') {
    Write-Host ('##AC|{0}|{1}' -f $Kind, ($Text -replace '[\r\n]+', ' '))
}
function Enter-Phase([string]$Id, [string]$Text) { Send-Event 'PHASE' "$Id|$(Tr $Text)"; Write-Section $Text }

# =============================================================================
#  Running programs
# =============================================================================
# Runs a console program, streams every output line to the screen and the log
# (as plain UTF-8 text) and returns its exit code. Windows PowerShell 5.1 turns
# stderr lines into error records, so they are unwrapped to their message.
function Invoke-Program {
    param([Parameter(Mandatory)][string]$Path, [string[]]$Arguments = @(), [string]$WorkingDirectory = '', [switch]$AllowFailure)
    Write-Log ('> {0} {1}' -f $Path, ($Arguments -join ' ')) DarkGray
    $previousLocation = Get-Location
    $previousPreference = $ErrorActionPreference
    $writer = New-Object IO.StreamWriter($script:Paths.Log, $true, (New-Object Text.UTF8Encoding($false)))
    try {
        if ($WorkingDirectory) { Set-Location $WorkingDirectory }
        $ErrorActionPreference = 'Continue'
        & $Path @Arguments 2>&1 | ForEach-Object {
            $line = if ($_ -is [Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" }
            $writer.WriteLine($line)
            Write-Host $line
        }
        $code = $LASTEXITCODE
    } finally {
        $writer.Dispose()
        $ErrorActionPreference = $previousPreference
        Set-Location $previousLocation
    }
    if ($code -ne 0 -and -not $AllowFailure) { throw (Tr '{0} failed with exit code {1}.' (Split-Path $Path -Leaf) $code) }
    return $code
}

# Runs a console program quietly and returns its standard output as text ($null on failure).
function Get-ProgramOutput {
    param([Parameter(Mandatory)][string]$Path, [string[]]$Arguments = @())
    $previousPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $out = & $Path @Arguments 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }
    } finally { $ErrorActionPreference = $previousPreference }
    return ((@($out) | ForEach-Object { "$_" }) -join "`n").Trim()
}

# Starts an installer and waits for that process only. Start-Process -Wait would
# also wait for every helper the installer leaves running, which used to freeze
# the console after a successful install.
function Start-Installer {
    param([Parameter(Mandatory)][string]$Path, [string]$ArgumentLine = '')
    Write-Log ('> {0} {1}' -f $Path, $ArgumentLine) DarkGray
    $process = Start-Process -FilePath $Path -ArgumentList $ArgumentLine -WorkingDirectory $env:SystemRoot -PassThru
    $process.WaitForExit()
    Write-Log ('  exit code {0}' -f $process.ExitCode) DarkGray
    return $process.ExitCode
}

function Quote-Argument([string]$Value) {
    if ($Value -match '[\s"]') { return '"' + $Value.Replace('"', '\"') + '"' }
    return $Value
}

# =============================================================================
#  Downloads
# =============================================================================
function Test-FileHash([string]$File, [string]$Sha256) {
    if (-not $Sha256) { return $true }
    return ((Get-FileHash $File -Algorithm SHA256).Hash -eq $Sha256.ToUpperInvariant())
}

# Downloads a file into Dependencies\Downloads, verifies size and checksum and
# reuses a previous download when it is still valid. HTTP is tried first with a
# progress readout, then BITS, then curl.exe.
function Save-Download {
    param([Parameter(Mandatory)][string]$Url, [Parameter(Mandatory)][string]$FileName, [string]$Sha256 = '', [long]$MinBytes = 1KB)
    New-Item -ItemType Directory -Force -Path $Paths.Downloads | Out-Null
    $target = Join-Path $Paths.Downloads $FileName
    if ((Test-Path $target) -and (Get-Item $target).Length -ge $MinBytes -and (Test-FileHash $target $Sha256)) {
        Write-Log "Using the cached download $FileName"
        return $target
    }
    $partial = "$target.part"
    $failures = @()
    $methods = if ($OnWindows) { @('HTTP', 'BITS', 'curl') } else { @('HTTP', 'curl') }
    foreach ($method in $methods) {
        Remove-Item $partial -Force -ErrorAction SilentlyContinue
        Write-Log "Downloading $FileName ($method)"
        try {
            switch ($method) {
                'HTTP' { Receive-HttpFile $Url $partial $FileName }
                'BITS' { Start-BitsTransfer -Source $Url -Destination $partial -ErrorAction Stop }
                'curl' {
                    $curl = if ($OnWindows) { Join-Path $env:SystemRoot 'System32\curl.exe' } else { Find-Program 'curl' }
                    if (-not $curl -or -not (Test-Path $curl)) { throw (Tr 'curl.exe is not available.') }
                    [void](Invoke-Program $curl @('-L', '--fail', '--retry', '3', '-o', $partial, $Url))
                }
            }
            if (-not (Test-Path $partial) -or (Get-Item $partial).Length -lt $MinBytes) { throw (Tr 'The download is incomplete.') }
            if (-not (Test-FileHash $partial $Sha256)) { throw (Tr 'The checksum does not match the expected file.') }
            Move-Item $partial $target -Force
            Write-Log ('Downloaded {0} ({1:N1} MB)' -f $FileName, ((Get-Item $target).Length / 1MB))
            return $target
        } catch {
            $failures += "$method`: $($_.Exception.Message)"
            Write-Log "  $method failed: $($_.Exception.Message)" Yellow
        }
    }
    throw (Tr 'Could not download {0} from {1}. {2}' $FileName $Url ($failures -join ' | '))
}

function Receive-HttpFile([string]$Url, [string]$Destination, [string]$Label) {
    $request = [Net.HttpWebRequest]::Create($Url)
    $request.UserAgent = 'AFK-Realm'
    $request.AllowAutoRedirect = $true
    $response = $request.GetResponse()
    try {
        $total = $response.ContentLength
        $stream = $response.GetResponseStream()
        $output = [IO.File]::Create($Destination)
        try {
            $buffer = New-Object byte[] 1048576
            $done = 0L; $lastReported = -1
            while (($read = $stream.Read($buffer, 0, $buffer.Length)) -gt 0) {
                $output.Write($buffer, 0, $read)
                $done += $read
                if ($total -gt 0) {
                    $percent = [int][math]::Floor($done * 100 / $total)
                    if ($percent -ge $lastReported + 5) {
                        $lastReported = $percent
                        Write-Host ('Downloading {0}: {1}% ({2:N0} of {3:N0} MB)' -f $Label, $percent, ($done / 1MB), ($total / 1MB))
                    }
                }
            }
        } finally { $output.Dispose(); $stream.Dispose() }
    } finally { $response.Dispose() }
}

function Expand-Download([string]$Zip, [string]$Destination) {
    Remove-Item $Destination -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force -Path $Destination | Out-Null
    if ($Zip -match '\.(tar\.gz|tgz|tar\.xz|tar)$') {
        # tar keeps the file modes (programs stay executable), which Expand-Archive would not.
        [void](Invoke-Program 'tar' @('-xf', $Zip, '-C', $Destination))
        return
    }
    Expand-Archive -Path $Zip -DestinationPath $Destination -Force
}

# Returns the only top-level folder of an extracted archive (most ZIPs wrap their content in one).
function Get-SingleFolder([string]$Path) {
    $folders = @(Get-ChildItem $Path -Directory)
    if ($folders.Count -ne 1) { throw (Tr 'Unexpected archive layout in {0}.' $Path) }
    return $folders[0].FullName
}

# =============================================================================
#  Build tools: Git and CMake
# =============================================================================
function Find-Program([string]$Name, [string[]]$KnownLocations = @()) {
    $command = Get-Command $Name -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { return $command.Source }
    foreach ($location in $KnownLocations) { if (Test-Path $location) { return $location } }
    return $null
}

# Asks the GitHub API for the newest release asset whose name matches a pattern.
function Get-LatestReleaseAsset([string]$Repository, [string]$Pattern) {
    $release = Invoke-RestMethod -UseBasicParsing -Uri "https://api.github.com/repos/$Repository/releases/latest" -Headers @{ 'User-Agent' = 'AFK-Realm' }
    $asset = @($release.assets | Where-Object { $_.name -match $Pattern }) | Select-Object -First 1
    if (-not $asset) { throw (Tr 'No download matching "{0}" was found in the latest {1} release.' $Pattern $Repository) }
    return $asset
}

# Git may be found in a known folder without being on PATH (or be the portable copy).
# CMake looks for git on PATH only, so the folder is added for this process and all
# programs it starts, and Invoke-Configure also passes the path explicitly.
function Use-Git([string]$Git) {
    $folder = Split-Path $Git -Parent
    $separator = [IO.Path]::PathSeparator
    if (-not (@($env:PATH -split [regex]::Escape([string]$separator)) -contains $folder)) { $env:PATH = "$folder$separator$env:PATH" }
    $script:GitExe = $Git
    # Git refuses repositories it thinks belong to someone else ("detected dubious ownership", exit code 128): on a
    # drive that records no owner (exFAT, FAT32, many USB and network drives) every folder looks like that, and so
    # does a server folder made under another Windows account. The folders here are AFK Realm's own, so every one is
    # trusted - for the git calls of this engine only (and CMake's, which inherit it), never in the user's settings.
    $count = 0
    if ($env:GIT_CONFIG_COUNT -match '^\d+$') { $count = [int]$env:GIT_CONFIG_COUNT }
    Set-Item "env:GIT_CONFIG_KEY_$count" 'safe.directory'
    Set-Item "env:GIT_CONFIG_VALUE_$count" '*'
    $env:GIT_CONFIG_COUNT = [string]($count + 1)
    # The portable copy AFK Realm set up (MinGit in Dependencies\Git) also gets it in its own system settings, in case
    # a Git does not take it from the environment. A Git the user installed is never changed.
    if ($Git.StartsWith($Paths.Deps, [StringComparison]::OrdinalIgnoreCase) -or $Git.StartsWith($InstallRoot, [StringComparison]::OrdinalIgnoreCase)) {
        $have = Get-ProgramOutput $Git @('config', '--system', '--get-all', 'safe.directory')
        if (-not (@($have) -contains '*')) { [void](Invoke-Program $Git @('config', '--system', '--add', 'safe.directory', '*') -AllowFailure) }
    }
    Write-Log "Git: $Git"
    return $Git
}

function Resolve-Git {
    if (-not $OnWindows) {
        $git = Find-Program 'git'
        if (-not $git) { throw (Tr '{0} is not installed. {1}' 'git' (Get-LinuxPackageHint)) }
        return Use-Git $git
    }
    $git = Find-Program 'git.exe' @("$env:ProgramFiles\Git\cmd\git.exe", "${env:ProgramFiles(x86)}\Git\cmd\git.exe", "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe")
    if ($git) { return Use-Git $git }
    $portable = Join-Path $Paths.Deps 'Git\cmd\git.exe'
    if (-not (Test-Path $portable)) {
        Write-Log 'Git is not installed; setting up a portable copy (MinGit).'
        $asset = Get-LatestReleaseAsset 'git-for-windows/git' '^MinGit-[\d.]+-64-bit\.zip$'
        $zip = Save-Download $asset.browser_download_url 'MinGit-64-bit.zip' '' 20MB
        Expand-Download $zip (Join-Path $Paths.Deps 'Git')
        if (-not (Test-Path $portable)) { throw (Tr 'git.exe is missing after extracting MinGit.') }
    }
    return Use-Git $portable
}

function Resolve-CMake {
    $cmake = if ($OnWindows) { Find-Program 'cmake.exe' @("$env:ProgramFiles\CMake\bin\cmake.exe") } else { Find-Program 'cmake' }
    if ($cmake) {
        $versionText = Get-ProgramOutput $cmake @('--version')
        if ($versionText -match '(\d+\.\d+\.\d+)' -and [version]$Matches[1] -ge $Downloads.MinimumCMake) { Write-Log "CMake: $cmake"; return $cmake }
        Write-Log "The installed CMake is older than $($Downloads.MinimumCMake); a portable copy is used instead."
    }
    $folder = Join-Path $Paths.Deps 'CMake'
    $portable = Join-Path $folder ('bin\' + (Exe 'cmake'))
    if (-not (Test-Path $portable)) {
        if ($OnWindows) {
            $asset = Get-LatestReleaseAsset 'Kitware/CMake' 'windows-x86_64\.zip$'
            $zip = Save-Download $asset.browser_download_url 'cmake-windows-x86_64.zip' '' 20MB
        } else {
            $asset = Get-LatestReleaseAsset 'Kitware/CMake' 'linux-x86_64\.tar\.gz$'
            $zip = Save-Download $asset.browser_download_url 'cmake-linux-x86_64.tar.gz' '' 20MB
        }
        $temp = Join-Path $Paths.Deps '_cmake'
        Expand-Download $zip $temp
        Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue
        Move-Item (Get-SingleFolder $temp) $folder
        Remove-Item $temp -Recurse -Force
        if (-not (Test-Path $portable)) { throw (Tr 'cmake.exe is missing after extracting CMake.') }
    }
    Write-Log "CMake: $portable"
    return $portable
}

# =============================================================================
#  Visual Studio 2022 C++ Build Tools
# =============================================================================
$VsWhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$VsWorkload = 'Microsoft.VisualStudio.Workload.VCTools'
$VsToolset = 'Microsoft.VisualStudio.Component.VC.Tools.x86.x64'

# All registered VS 2022 instances, as objects with path, version and state.
function Get-VisualStudioInstances {
    if (-not (Test-Path $VsWhere)) { return @() }
    $json = Get-ProgramOutput $VsWhere @('-all', '-prerelease', '-products', '*', '-version', '[17.0,18.0)', '-format', 'json', '-utf8')
    if (-not $json) { return @() }
    # Windows PowerShell 5.1 hands a JSON list on as one object; going through a variable
    # splits it into its instances (with two installations the fields were mixed up otherwise).
    $parsed = $json | ConvertFrom-Json
    return @($parsed | ForEach-Object { $_ })
}

# The newest VS 2022 instance that has the x64 C++ compiler, or $null.
function Find-VisualStudio {
    if (-not (Test-Path $VsWhere)) { return $null }
    $path = Get-ProgramOutput $VsWhere @('-latest', '-products', '*', '-version', '[17.0,18.0)', '-requires', $VsToolset, '-property', 'installationPath')
    if (-not $path) { return $null }
    $path = ($path -split "`n")[0].Trim()
    $instance = @(Get-VisualStudioInstances) | Where-Object { $_.installationPath -eq $path } | Select-Object -First 1
    # CMake only accepts a version of exactly four numbers; anything else is left out.
    $version = if ($instance) { [string]$instance.installationVersion } else { '' }
    if ($version -notmatch '^\d+\.\d+\.\d+\.\d+$') { $version = '' }
    return [pscustomobject]@{
        Path           = $path
        Version        = $version
        RebootRequired = [bool]($instance -and $instance.PSObject.Properties['isRebootRequired'] -and $instance.isRebootRequired)
    }
}

function Test-RebootPending {
    $keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending',
            'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
    foreach ($key in $keys) { if (Test-Path $key) { return $true } }
    $session = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations -ErrorAction SilentlyContinue
    return [bool]($session -and $session.PendingFileRenameOperations)
}

function Wait-VisualStudioInstallerIdle([int]$Seconds = 900) {
    $deadline = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $deadline) {
        if (-not (Get-Process -Name 'vs_installer', 'vs_installershell', 'setup', 'vs_bootstrapper' -ErrorAction SilentlyContinue |
                  Where-Object { try { $_.Path -like '*Visual Studio*' -or $_.Path -like '*vs_*' } catch { $false } })) { return }
        Start-Sleep -Seconds 5
    }
}

function Get-VisualStudioExitMessage([int]$Code) {
    switch ($Code) {
        0     { 'success' }
        3010  { 'success, Windows needs a restart' }
        1641  { 'success, a restart was started' }
        5007  { 'blocked by a policy or security software' }
        8001  { 'the installer could not be updated' }
        8004  { 'the target folder was rejected (network drive, too long, special characters or not empty)' }
        8006  { 'another Visual Studio installation is running' }
        default { 'installation error (common causes: too little disk space, a pending Windows restart, a proxy or antivirus blocking the download)' }
    }
}

function Resolve-VisualStudio {
    $vs = Find-VisualStudio
    if ($vs) { Write-Log "Visual Studio C++ toolset: $($vs.Path)"; return $vs }

    if (Test-RebootPending) {
        Write-Log 'Windows is waiting for a restart. If the Visual Studio installation fails, restart Windows and run this again.' Yellow
    }
    $bootstrapper = Save-Download $Downloads.VsBootstrapper 'vs_buildtools.exe' '' 1MB
    if ((Get-AuthenticodeSignature $bootstrapper).Status -ne 'Valid') { throw (Tr 'The Visual Studio installer does not carry a valid Microsoft signature.') }

    $components = "--add $VsWorkload --includeRecommended --wait --norestart"
    $localFolder = Join-Path $Paths.Deps 'VSBuildTools'
    $attempts = New-Object Collections.Generic.List[object]
    # An existing VS 2022 without the C++ workload is extended instead of installing a second copy.
    $existing = @(Get-VisualStudioInstances) | Select-Object -First 1
    $systemSetup = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\setup.exe"
    if ($existing -and (Test-Path $systemSetup)) {
        $attempts.Add(@{ Text = "add C++ to the Visual Studio in $($existing.installationPath)"; Exe = $systemSetup
                         Args = ('modify --installPath {0} --passive {1}' -f (Quote-Argument $existing.installationPath), $components) })
    }
    $attempts.Add(@{ Text = "install into $localFolder"; Exe = $bootstrapper; Reset = $localFolder
                     Args = ('--installPath {0} --passive {1}' -f (Quote-Argument $localFolder), $components) })
    $attempts.Add(@{ Text = 'install into the default location'; Exe = $bootstrapper
                     Args = ('--passive --nocache {0}' -f $components) })

    $results = @()
    foreach ($attempt in $attempts) {
        Write-Log "Visual Studio: $($attempt.Text) (the Visual Studio installer window opens; please do not close it)" Cyan
        if ($attempt.ContainsKey('Reset') -and (Test-Path $attempt.Reset) -and -not (Get-VisualStudioInstances | Where-Object { $_.installationPath -eq $attempt.Reset })) {
            Remove-Item $attempt.Reset -Recurse -Force -ErrorAction SilentlyContinue   # leftover of an earlier failed attempt
        }
        Wait-VisualStudioInstallerIdle
        $code = Start-Installer $attempt.Exe $attempt.Args
        Wait-VisualStudioInstallerIdle 300
        $vs = Find-VisualStudio
        if ($vs) {
            Write-Log "Visual Studio C++ toolset installed: $($vs.Path)"
            if ($code -eq 3010 -or $vs.RebootRequired) { Write-Log 'Visual Studio asks for a Windows restart. If the build fails, restart and run this again.' Yellow }
            return $vs
        }
        $message = Get-VisualStudioExitMessage $code
        Write-Log "  failed: exit code $code - $message" Yellow
        $results += "$($attempt.Text): $code ($message)"
        if ($code -eq 5007) { break }
    }
    throw (Tr 'Visual Studio 2022 Build Tools could not be installed. {0} Install "Build Tools for Visual Studio 2022" with the workload "Desktop development with C++" manually, then run this again.' ($results -join ' | '))
}

# =============================================================================
#  Linux: compiler and libraries of the distribution
# =============================================================================
# On Linux the build uses the compiler and the libraries the distribution brings. Installing them needs root once;
# AFK Realm itself never runs as root. What is missing is named together with the one command that installs it.
$LinuxPackages = [ordered]@{
    apt    = 'git cmake make ninja-build g++ clang libssl-dev libbz2-dev libreadline-dev libncurses-dev libboost-all-dev default-libmysqlclient-dev libjemalloc-dev python3 curl xz-utils libaio-dev libnuma1'
    dnf    = 'git cmake make ninja-build gcc-c++ clang openssl-devel bzip2-devel readline-devel ncurses-devel boost-devel community-mysql-devel jemalloc-devel python3 curl xz libaio numactl-libs'
    # Arch has only MariaDB's client library in its repositories, and the core cannot be built with it (no mysql_ssl_mode,
    # no mysql_stmt_bind_named_param); MySQL's comes from the AUR (libmysqlclient), see Get-LinuxPackageCommand
    pacman = 'git cmake make ninja gcc clang openssl bzip2 readline ncurses boost jemalloc python curl xz libaio numactl'
    zypper = 'git cmake make ninja gcc-c++ clang libopenssl-devel libbz2-devel readline-devel ncurses-devel boost-devel libmysqlclient-devel jemalloc-devel python3 curl xz libaio1 libnuma1'
}

function Get-LinuxPackageManager {
    foreach ($pm in $LinuxPackages.Keys) { if (Find-Program $pm) { return $pm } }
    return $null
}

# The command that installs everything the build needs, for this distribution.
function Get-LinuxPackageCommand {
    $pm = Get-LinuxPackageManager
    switch ($pm) {
        'apt'    { return "sudo apt install $($LinuxPackages.apt)" }
        'dnf'    { return "sudo dnf install $($LinuxPackages.dnf)" }
        'pacman' { return "sudo pacman -S --needed $($LinuxPackages.pacman)  +  MySQL's client library from the AUR: yay -S libmysqlclient (or paru -S libmysqlclient)" }
        'zypper' { return "sudo zypper install $($LinuxPackages.zypper)" }
        default  { return "install: git, cmake, ninja or make, a C++ compiler (g++ or clang), and the development files of OpenSSL, Boost (1.74 or newer), the MySQL client library, readline, bzip2, ncurses and jemalloc" }
    }
}
function Get-LinuxPackageHint { return (Tr 'Install the build tools once with: {0}' (Get-LinuxPackageCommand)) }

function Find-Header([string]$Relative) {
    foreach ($root in @('/usr/include', '/usr/local/include', '/usr/include/x86_64-linux-gnu', '/usr/include/aarch64-linux-gnu')) {
        if (Test-Path (Join-Path $root $Relative)) { return (Join-Path $root $Relative) }
    }
    return $null
}

# True when the compiler can compile and link a small C++ program.
function Test-CxxLinks([string]$Compiler, [string[]]$Extra = @()) {
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('afk-cxx-' + [guid]::NewGuid().ToString('N'))
    try {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $src = Join-Path $dir 'test.cpp'
        [IO.File]::WriteAllText($src, "#include <string>`n#include <iostream>`nint main() { std::string s = `"ok`"; std::cout << s << std::endl; return 0; }`n")
        $psi = New-Object Diagnostics.ProcessStartInfo $Compiler
        foreach ($a in @($Extra) + @('-std=c++17', $src, '-o', (Join-Path $dir 'test'))) { [void]$psi.ArgumentList.Add($a) }
        $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.UseShellExecute = $false
        $proc = [Diagnostics.Process]::Start($psi)
        $err = $proc.StandardError.ReadToEnd(); [void]$proc.StandardOutput.ReadToEnd()
        $proc.WaitForExit()
        if ($proc.ExitCode -ne 0) { Write-Log "$Compiler cannot build a test program: $(($err -split "`n" | Where-Object { $_ -match 'error' } | Select-Object -First 2) -join ' ')" Yellow; return $false }
        return $true
    } catch { return $false }
    finally { Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue }
}

# Everything the Linux build needs, or one error naming what is missing and how to get it.
function Resolve-LinuxToolchain {
    $missing = New-Object Collections.Generic.List[string]
    # A compiler counts only if it can link a C++ program: clang uses the newest GCC folder it finds, and on a fresh
    # Ubuntu that folder can lack its libstdc++ ("-lstdc++ not found") while g++ links fine.
    $cxx = $null
    # clang first: it builds the core much faster than g++. Test-CxxLinks drops it where its GCC folder lacks libstdc++
    # (fresh Ubuntu), and g++ takes over there. 1.3.35-1.3.44 put g++ first and made every clang build slow.
    $found = @('clang++', 'g++' | ForEach-Object { Find-Program $_ } | Where-Object { $_ })
    $gccInstallDir = $null
    foreach ($candidate in $found) {
        # /usr/lib/ccache/clang++ is a wrapper. Where the wrapper cannot link (its ccache loses the compiler's C++
        # headers: "'string' file not found"), the compiler behind it can, so try that one too.
        $variants = @($candidate)
        if ($candidate -match '[\\/]ccache[\\/]') {
            $plain = Join-Path '/usr/bin' (Split-Path $candidate -Leaf)
            if (Test-Path $plain) { $variants += $plain }
        }
        foreach ($variant in $variants) {
            if (Test-CxxLinks $variant) { $cxx = $variant; break }
            if ($variant -like '*clang++') {
                # Ubuntu 26.04 brings a newer GCC folder (runtime only, no libstdc++ to link) that clang picks; pointed at
                # the newest GCC folder that has libstdc++, clang links again.
                $withLib = @(Get-ChildItem '/usr/lib/gcc/x86_64-linux-gnu', '/usr/lib/gcc/aarch64-linux-gnu' -Directory -ErrorAction SilentlyContinue |
                    Where-Object { $_.Name -match '^\d+$' -and ((Test-Path (Join-Path $_.FullName 'libstdc++.so')) -or (Test-Path (Join-Path $_.FullName 'libstdc++.a'))) } |
                    Sort-Object { [int]$_.Name } -Descending)
                foreach ($g in $withLib) {
                    if (Test-CxxLinks $variant @("--gcc-install-dir=$($g.FullName)")) {
                        $cxx = $variant; $gccInstallDir = $g.FullName
                        Write-Log "clang uses the libstdc++ of GCC $($g.Name) ($($g.FullName)); the newest GCC folder has none."
                        break
                    }
                }
                if ($cxx) { break }
            }
        }
        if ($cxx) { break }
    }
    if (-not $cxx -and $found.Count -gt 0) {
        $gccDir = @(Get-ChildItem '/usr/lib/gcc/x86_64-linux-gnu', '/usr/lib/gcc/aarch64-linux-gnu' -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^\d+$' } | Sort-Object { [int]$_.Name } | Select-Object -Last 1)
        $fix = if ($gccDir.Count -gt 0 -and (Get-LinuxPackageManager) -eq 'apt') { "sudo apt install libstdc++-$($gccDir[0].Name)-dev g++" } else { Get-LinuxPackageCommand }
        throw (Tr 'The C++ compiler cannot build a program: the C++ standard library (libstdc++) is missing. Install it once with: {0}' $fix)
    }
    if (-not $cxx) { $missing.Add('C++ compiler (g++ or clang)') }
    $generator = if (Find-Program 'ninja') { 'Ninja' } elseif (Find-Program 'make') { 'Unix Makefiles' } else { $missing.Add('ninja or make'); '' }
    foreach ($h in @(@{ File = 'boost/version.hpp'; Name = 'Boost' }, @{ File = 'openssl/ssl.h'; Name = 'OpenSSL' },
                     @{ File = 'readline/readline.h'; Name = 'readline' }, @{ File = 'bzlib.h'; Name = 'bzip2' })) {
        if (-not (Find-Header $h.File)) { $missing.Add($h.Name) }
    }
    if (-not (Find-Header 'mysql/mysql.h') -and -not (Find-Header 'mariadb/mysql.h')) { $missing.Add('MySQL client library') }
    $boost = Find-Header 'boost/version.hpp'
    if ($boost) {
        $m = [regex]::Match([IO.File]::ReadAllText($boost), '#define BOOST_VERSION (\d+)')
        if ($m.Success -and [int]$m.Groups[1].Value -lt 107400) { $missing.Add('Boost 1.74 or newer') }
    }
    if ($missing.Count -gt 0) { throw (Tr 'Missing for the build: {0}. {1}' ($missing -join ', ') (Get-LinuxPackageHint)) }
    $jemalloc = [bool](Find-Header 'jemalloc/jemalloc.h')
    if (-not $jemalloc) { Write-Log 'jemalloc is not installed; the server is built with the normal memory allocator.' Yellow }
    Write-Log "C++ compiler: $cxx; build tool: $generator"
    return [pscustomobject]@{ Compiler = $cxx; Generator = $generator; Jemalloc = $jemalloc; GccInstallDir = $gccInstallDir }
}

# =============================================================================
#  Libraries: OpenSSL 3 and Boost
# =============================================================================
function Test-OpenSslFolder([string]$Path) {
    if (-not $Path -or -not (Test-Path (Join-Path $Path 'include\openssl\opensslv.h'))) { return $false }
    return ((Get-Content (Join-Path $Path 'include\openssl\opensslv.h') -Raw) -match '(?m)^\s*#\s*define\s+OPENSSL_VERSION_MAJOR\s+3\b')
}

function Resolve-OpenSsl {
    foreach ($candidate in @($env:OPENSSL_ROOT_DIR, "$env:ProgramFiles\OpenSSL-Win64", "$env:ProgramFiles\OpenSSL")) {
        if (Test-OpenSslFolder $candidate) { Write-Log "OpenSSL: $candidate"; return $candidate }
    }
    $folder = Join-Path $Paths.Deps ('openssl-{0}-x64' -f $Downloads.OpenSsl.Version)
    if (-not (Test-OpenSslFolder $folder)) {
        # FireDaemon publishes the Windows builds that openssl.org links to.
        $zip = Save-Download $Downloads.OpenSsl.Url ('openssl-{0}.zip' -f $Downloads.OpenSsl.Version) $Downloads.OpenSsl.Sha256 $Downloads.OpenSsl.MinBytes
        $temp = Join-Path $Paths.Deps '_openssl'
        Expand-Download $zip $temp
        $x64 = Get-ChildItem $temp -Directory -Recurse | Where-Object { $_.Name -eq 'x64' -and (Test-Path (Join-Path $_.FullName 'include\openssl\ssl.h')) } | Select-Object -First 1
        if (-not $x64) { throw (Tr 'The OpenSSL archive has an unexpected layout.') }
        Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue
        Copy-Item $x64.FullName $folder -Recurse
        Remove-Item $temp -Recurse -Force
        if (-not (Test-OpenSslFolder $folder)) { throw (Tr 'OpenSSL is incomplete after extraction.') }
    }
    Write-Log "OpenSSL: $folder"
    return $folder
}

function Test-BoostFolder([string]$Path) {
    return ($Path -and (Test-Path (Join-Path $Path 'boost\version.hpp')) -and (Test-Path (Join-Path $Path 'lib64-msvc-14.3')))
}

function Resolve-Boost {
    if (Test-BoostFolder $env:BOOST_ROOT) { Write-Log "Boost: $env:BOOST_ROOT"; Use-Boost $env:BOOST_ROOT; return $env:BOOST_ROOT }
    $folder = Join-Path $Paths.Deps $Downloads.Boost.Folder
    if (-not (Test-BoostFolder $folder)) {
        $installer = Save-Download $Downloads.Boost.Url 'boost-installer.exe' $Downloads.Boost.Sha256 $Downloads.Boost.MinBytes
        $setupLog = Join-Path $Paths.Logs 'boost-install.log'
        Write-Log 'Installing Boost (unpacks thousands of files; this can take a while without further output) ...'
        Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue
        # One pre-quoted argument line: Start-Process does not quote array elements, so a path with spaces would break.
        $code = Start-Installer $installer ('/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /DIR="{0}" /LOG="{1}"' -f $folder, $setupLog)
        $deadline = (Get-Date).AddSeconds(30)
        while (-not (Test-BoostFolder $folder) -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 500 }
        if (-not (Test-BoostFolder $folder)) { throw (Tr 'Boost could not be installed (installer exit code {0}). Details: {1}' $code $setupLog) }
    }
    Write-Log "Boost: $folder"
    Use-Boost $folder
    return $folder
}

# The core's CMake takes the Boost_ROOT environment variable before anything given on the command line (Windows does
# not tell BOOST_ROOT and Boost_ROOT apart). Another Boost the user installed for something else (a newer one with
# headers only, say) then wins and the build stops with "Could NOT find Boost (missing: filesystem ...)". For this
# run, both point at the Boost the build uses; the user's settings are not changed.
function Use-Boost([string]$Folder) {
    $other = [Environment]::GetEnvironmentVariable('Boost_ROOT')
    if ($other -and -not [string]::Equals($other.TrimEnd('\', '/'), $Folder.TrimEnd('\', '/'), [StringComparison]::OrdinalIgnoreCase)) {
        Write-Log "Another Boost is set in Windows (BOOST_ROOT = $other); this build uses $Folder."
    }
    $env:Boost_ROOT = $Folder
    $env:BOOST_ROOT = $Folder
}

# =============================================================================
#  Portable MySQL database
# =============================================================================
function Get-MySqlTool([string]$Name) {
    if (-not $OnWindows) { $Name = $Name -replace '\.exe$', '' }
    return (Join-Path $Paths.MySql "bin\$Name")
}

# Linux: the server's own MySQL in DB/mysql - the official build when it can be downloaded, otherwise a copy of the
# system's mysqld (a copy, so the AppArmor rules of /usr/sbin/mysqld, which only allow /var/lib/mysql, do not apply).
# It is always started through DB/mysqld.sh, which gives it the libraries it needs.
function Install-MySqlLinux {
    $mysqld = Join-Path $Paths.MySql 'bin/mysqld'
    $source = Join-Path $Paths.MySql 'afk-source.txt'
    if ((Test-Path $mysqld) -and (Test-Path $source)) { Write-MySqlLauncher; return }
    $official = $false
    try {
        $file = Save-Download $Downloads.MySqlLinux.Url ('mysql-{0}-linux-minimal.tar.xz' -f $Downloads.MySqlLinux.Version) $Downloads.MySqlLinux.Sha256 $Downloads.MySqlLinux.MinBytes
        Write-Log 'Unpacking MySQL ...'
        $temp = Join-Path $Paths.Db '_mysql'
        Expand-Download $file $temp
        Remove-Item $Paths.MySql -Recurse -Force -ErrorAction SilentlyContinue
        Move-Item (Get-SingleFolder $temp) $Paths.MySql
        Remove-Item $temp -Recurse -Force
        foreach ($tool in 'mysqld', 'mysql', 'mysqladmin', 'mysqldump') {
            if (-not (Test-Path (Join-Path $Paths.MySql "bin/$tool"))) { throw (Tr 'The MySQL package is missing {0}.' "bin/$tool") }
        }
        [IO.File]::WriteAllText($source, 'official')
        $official = $true
    } catch {
        Write-Log "The official MySQL could not be set up ($($_.Exception.Message)); the MySQL server of this system is used instead." Yellow
    }
    if (-not $official) {
        $system = @('/usr/sbin/mysqld', '/usr/libexec/mysqld', '/usr/bin/mysqld') | Where-Object { Test-Path $_ } | Select-Object -First 1
        if (-not $system) { $system = Find-Program 'mysqld' }
        if (-not $system) { throw (Tr 'MySQL could not be downloaded, and this system has no MySQL server either. Install it ({0}) or check the internet connection.' $(if (Get-LinuxPackageManager) { 'mysql-server' } else { 'MySQL 8' })) }
        Remove-Item $Paths.MySql -Recurse -Force -ErrorAction SilentlyContinue
        New-Item -ItemType Directory -Force -Path (Join-Path $Paths.MySql 'bin') | Out-Null
        Copy-Item $system $mysqld
        [void](Invoke-Program 'chmod' @('755', $mysqld))
        foreach ($tool in 'mysql', 'mysqladmin', 'mysqldump') {
            $found = Find-Program $tool
            if (-not $found) { throw (Tr '{0} is not installed. {1}' $tool (Get-LinuxPackageHint)) }
            # A small script instead of a link: the scripts of CoA pass --no-login-paths, which clients older than 8.4 do not know.
            $wrapper = Join-Path $Paths.MySql "bin/$tool"
            Remove-Item $wrapper -Force -ErrorAction SilentlyContinue
            [IO.File]::WriteAllText($wrapper, "#!/bin/sh`n# $tool of this system, written by AFK Realm`nfor a in `"`$@`"; do shift; [ `"`$a`" = --no-login-paths ] || set -- `"`$@`" `"`$a`"; done`nexec `"$found`" `"`$@`"`n")
            [void](Invoke-Program 'chmod' @('755', $wrapper))
        }
        [IO.File]::WriteAllText($source, "system $system")
        Write-Log "MySQL: a copy of $system"
    }
    Write-MySqlLauncher
}

# DB/mysqld.sh starts the database. The official build asks for libaio.so.1, which newer distributions only have as
# libaio.so.1t64; a link of that name in DB/mysql/compat gives it what it looks for.
function Write-MySqlLauncher {
    $compat = Join-Path $Paths.MySql 'compat'
    New-Item -ItemType Directory -Force -Path $compat | Out-Null
    foreach ($lib in @(Get-ChildItem '/usr/lib', '/usr/lib64', '/usr/lib/x86_64-linux-gnu', '/lib/x86_64-linux-gnu' -Filter 'libaio.so.1t64*' -ErrorAction SilentlyContinue | Select-Object -First 1)) {
        $link = Join-Path $compat 'libaio.so.1'
        if (-not (Test-Path $link)) { [void](Invoke-Program 'ln' @('-sf', $lib.FullName, $link) -AllowFailure) }
    }
    $libs = @($compat, (Join-Path $Paths.MySql 'lib'), (Join-Path $Paths.MySql 'lib/private')) -join ':'
    $script = "#!/bin/sh`n# Starts the database of this server. Written by AFK Realm.`nexport LD_LIBRARY_PATH=`"$libs`${LD_LIBRARY_PATH:+:`$LD_LIBRARY_PATH}`"`nexec `"$(Join-Path $Paths.MySql 'bin/mysqld')`" `"`$@`"`n"
    $launcher = Join-Path $Paths.Db 'mysqld.sh'
    [IO.File]::WriteAllText($launcher, $script)
    [void](Invoke-Program 'chmod' @('755', $launcher))
    # A drive that keeps no Linux permissions (NTFS/exFAT with an fmask/umask, a network share) or runs no programs
    # (noexec): chmod does nothing there, and PowerShell refused the script as "a document". Said plainly instead.
    $mode = [IO.File]::GetUnixFileMode($launcher)
    if (($mode -band [IO.UnixFileMode]::UserExecute) -eq 0 -or ($mode -band [IO.UnixFileMode]::OtherWrite) -ne 0) {
        throw (Tr 'The server folder {0} is on a drive without Linux file permissions (an NTFS or exFAT drive of Windows, or a network share): programs cannot be made executable there, and the database ignores a settings file everyone may change. Put the server on a Linux drive (ext4, btrfs, xfs), or mount this drive with uid=<your user id>,gid=<your group id>,umask=022 (ntfs-3g also with "permissions").' $InstallRoot)
    }
}

# Starts a program on Linux in a session of its own, without the output of this script: it keeps running when the
# script (or AFK Realm) ends.
function Start-Detached([string]$Program, [string[]]$Arguments, [string]$WorkingDirectory) {
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = 'setsid'
    foreach ($a in @('-f', 'sh', '-c', 'exec "$0" "$@" </dev/null >/dev/null 2>&1', $Program) + $Arguments) { $psi.ArgumentList.Add($a) }
    $psi.UseShellExecute = $false
    if ($WorkingDirectory) { $psi.WorkingDirectory = $WorkingDirectory }
    $p = [Diagnostics.Process]::Start($psi)
    $p.WaitForExit()
}

function Install-MySql {
    if (-not $OnWindows) { Install-MySqlLinux; return }
    if ((Test-Path (Join-Path $Paths.MySql 'bin\mysqld.exe')) -and (Test-Path (Join-Path $Paths.MySql 'lib\mysqlclient.lib'))) { return }
    $zip = Save-Download $Downloads.MySql.Url ('mysql-{0}-winx64.zip' -f $Downloads.MySql.Version) $Downloads.MySql.Sha256 $Downloads.MySql.MinBytes
    Write-Log 'Unpacking MySQL (about 1 GB; this can take a while) ...'
    $temp = Join-Path $Paths.Db '_mysql'
    Expand-Download $zip $temp
    Remove-Item $Paths.MySql -Recurse -Force -ErrorAction SilentlyContinue
    Move-Item (Get-SingleFolder $temp) $Paths.MySql
    Remove-Item $temp -Recurse -Force
    foreach ($file in 'bin\mysqld.exe', 'bin\mysql.exe', 'bin\mysqladmin.exe', 'include\mysql.h', 'lib\mysqlclient.lib', 'lib\libmysql.dll') {
        if (-not (Test-Path (Join-Path $Paths.MySql $file))) { throw (Tr 'The MySQL package is missing {0}.' $file) }
    }
}

function Write-MySqlConfig {
    $forward = { param($p) $p.Replace('\', '/') }
    $lines = @(
        '[mysqld]'
        "basedir=$(& $forward $Paths.MySql)"
        "datadir=$(& $forward $Paths.DbData)"
        "port=$DatabasePort"
        'bind-address=127.0.0.1'
        'mysqlx=0'
        'character-set-server=utf8mb4'
        'collation-server=utf8mb4_unicode_ci'
        'max_allowed_packet=128M'
        # No binary log: nothing replicates from this database, and World Journey's large UPDATEs spilled the binlog
        # cache to /tmp, which a tmpfs /tmp could not hold (errno 122, 'binlog_error_action' stopped mysqld).
        'skip-log-bin'
        "log-error=$(& $forward (Join-Path $Paths.Logs 'mysql-error.log'))"
        ''
        '[client]'
        "port=$DatabasePort"
        'host=127.0.0.1'
        'protocol=tcp'
    )
    if (-not $OnWindows) {
        # The socket goes to /tmp: a socket path has to stay under 108 characters. The official build reads its
        # messages from its own folder; the copy of the system's mysqld keeps the places it was built with.
        $official = (Test-Path (Join-Path $Paths.MySql 'afk-source.txt')) -and ([IO.File]::ReadAllText((Join-Path $Paths.MySql 'afk-source.txt')).Trim() -eq 'official')
        $extra = @("socket=/tmp/afk-realm-mysql-$DatabasePort.sock", "pid-file=$(Join-Path $Paths.Db 'mysqld.pid')")
        # secure-file-priv: a build of a distribution points it to /var/lib/mysql-files and refuses to start without it.
        $files = Join-Path $Paths.Db 'files'
        New-Item -ItemType Directory -Force -Path $files | Out-Null
        $extra += @("secure-file-priv=$files")
        # mysqld refuses to run as root unless told so (servers rented as root, containers)
        if ((& id -u) -eq '0') { $extra += @('user=root') }
        if ($official) { $extra += @("lc-messages-dir=$(Join-Path $Paths.MySql 'share')") }
        else {
            $lines = $lines | Where-Object { $_ -notlike 'basedir=*' }
            # the messages of the system's mysqld stay where the distribution put them
            $messages = @('/usr/share/mysql', '/usr/share/mysql-8.0', '/usr/share/mariadb', '/usr/share/mysql/english/..') |
                Where-Object { Test-Path (Join-Path $_ 'english/errmsg.sys') } | Select-Object -First 1
            if ($messages) { $extra += @("lc-messages-dir=$messages") }
        }
        $i = [array]::IndexOf($lines, '')
        $lines = @($lines[0..($i - 1)]) + $extra + @($lines[$i..($lines.Count - 1)])
    }
    [IO.File]::WriteAllLines($Paths.MyIni, $lines)
}

function Test-Port([int]$Port) {
    $client = New-Object Net.Sockets.TcpClient
    try {
        $pending = $client.BeginConnect('127.0.0.1', $Port, $null, $null)
        return ($pending.AsyncWaitHandle.WaitOne(500) -and $client.Connected)
    } catch { return $false } finally { $client.Close() }
}

function Get-DatabaseProcess {
    if (-not $OnWindows) {
        return @(Get-Process -Name 'mysqld' -ErrorAction SilentlyContinue | Where-Object { try { $_.Path -and $_.Path.StartsWith($Paths.MySql) } catch { $false } })
    }
    return @(Get-CimInstance Win32_Process -Filter "Name='mysqld.exe'" -ErrorAction SilentlyContinue |
             Where-Object { $_.ExecutablePath -and $_.ExecutablePath.StartsWith($Paths.MySql, [StringComparison]::OrdinalIgnoreCase) })
}

function Start-Database {
    Write-MySqlConfig
    if (-not (Test-Path (Join-Path $Paths.DbData 'mysql'))) {
        Write-Log 'Creating a new database directory.'
        New-Item -ItemType Directory -Force -Path $Paths.DbData | Out-Null
        $mysqld = if ($OnWindows) { Join-Path $Paths.MySql 'bin\mysqld.exe' } else { Join-Path $Paths.Db 'mysqld.sh' }
        [void](Invoke-Program $mysqld @("--defaults-file=$($Paths.MyIni)", '--initialize-insecure', '--console'))
    }
    if (@(Get-DatabaseProcess).Count -eq 0) {
        if (Test-Port $DatabasePort) { throw (Tr 'Port {0} is already used by another program (another database or repack?). Stop it or choose another port.' $DatabasePort) }
        if ($OnWindows) {
            Start-Process (Join-Path $Paths.MySql 'bin\mysqld.exe') -ArgumentList "--defaults-file=`"$($Paths.MyIni)`"" -WorkingDirectory $Paths.Db -WindowStyle Hidden | Out-Null
        } else {
            Start-Detached (Join-Path $Paths.Db 'mysqld.sh') @("--defaults-file=$($Paths.MyIni)") $Paths.Db
        }
    }
    for ($i = 0; $i -lt 90; $i++) { if (Test-Port $DatabasePort) { return }; Start-Sleep -Seconds 1 }
    throw (Tr 'The database did not start. See logs\mysql-error.log.')
}

# A temporary MySQL option file keeps passwords off the command line and out of the log.
function New-ClientOptions([string]$User, [string]$Password) {
    $file = Join-Path ([IO.Path]::GetTempPath()) ('coa-db-' + [guid]::NewGuid().ToString('N') + '.cnf')
    $text = "[client]`r`nuser=$User`r`n"
    if ($Password) { $text += "password=`"$Password`"`r`n" }
    $text += "host=127.0.0.1`r`nport=$DatabasePort`r`nprotocol=tcp`r`ndefault-character-set=utf8mb4`r`n"
    [IO.File]::WriteAllText($file, $text, (New-Object Text.UTF8Encoding($false)))
    return $file
}

# Runs SQL and returns the result rows as strings. Throws with MySQL's message on failure.
function Invoke-Sql {
    param([Parameter(Mandatory)][string]$Options, [Parameter(Mandatory)][string]$Sql, [switch]$AllowFailure)
    $previousPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $out = $Sql | & (Get-MySqlTool 'mysql.exe') "--defaults-extra-file=$Options" --batch --skip-column-names 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $previousPreference }
    $lines = @($out | ForEach-Object { if ($_ -is [Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" } })
    if ($code -ne 0) {
        if ($AllowFailure) { return $null }
        throw ('MySQL: ' + (($lines | Where-Object { $_ -notmatch 'Using a password' }) -join ' '))
    }
    return $lines
}

function Get-SqlValue([string]$Options, [string]$Sql) {
    $rows = @(Invoke-Sql $Options $Sql)
    if ($rows.Count -eq 0) { return '' }
    return [string]$rows[0]
}

function Test-SqlLogin([string]$Options) { return ($null -ne (Invoke-Sql $Options 'SELECT 1;' -AllowFailure)) }

# Creates the four schemas and the 'acore' account, and gives root the chosen password.
# Works on a fresh database (root without password) and on an existing one.
function Initialize-Database([string]$Password) {
    $root = New-ClientOptions 'root' $Password
    try {
        if (-not (Test-SqlLogin $root)) {
            Remove-Item $root -Force
            $root = New-ClientOptions 'root' ''
            if (-not (Test-SqlLogin $root)) { throw (Tr 'The database rejected the password. Use the password from the first installation.') }
        }
        $pw = $Password.Replace("'", "''")
        $sql = New-Object Text.StringBuilder
        foreach ($schema in 'acore_auth', 'acore_world', 'acore_characters', 'acore_playerbots') {
            [void]$sql.AppendLine("CREATE DATABASE IF NOT EXISTS $schema CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;")
        }
        foreach ($host_ in 'localhost', '127.0.0.1') {
            [void]$sql.AppendLine("CREATE USER IF NOT EXISTS 'acore'@'$host_' IDENTIFIED BY '$pw';")
            [void]$sql.AppendLine("ALTER USER 'acore'@'$host_' IDENTIFIED BY '$pw';")
            foreach ($schema in 'acore_auth', 'acore_world', 'acore_characters', 'acore_playerbots') {
                [void]$sql.AppendLine("GRANT ALL PRIVILEGES ON $schema.* TO 'acore'@'$host_';")
            }
        }
        [void]$sql.AppendLine("ALTER USER 'root'@'localhost' IDENTIFIED BY '$pw';")
        [void]$sql.AppendLine('FLUSH PRIVILEGES;')
        [void](Invoke-Sql $root $sql.ToString())
        Write-Log 'Database schemas and user are ready.'
    } finally { Remove-Item $root -Force -ErrorAction SilentlyContinue }
}

# The auth and characters databases are created from the core's base SQL files.
# If that was interrupted (for example the first worldserver start was closed),
# the database is half created and every later start fails on a missing table.
# A half-created database without accounts or characters is recreated empty;
# one that already holds data is never touched.
function Repair-IncompleteDatabases([string]$Password) {
    $options = New-ClientOptions 'acore' $Password
    try {
        foreach ($db in @(@{ Schema = 'acore_auth'; Base = 'db_auth'; Data = 'account' },
                          @{ Schema = 'acore_characters'; Base = 'db_characters'; Data = 'characters' })) {
            $baseDir = Join-Path $Paths.Source "data\sql\base\$($db.Base)"
            if (-not (Test-Path $baseDir)) { continue }
            $expected = @(Get-ChildItem $baseDir -Filter '*.sql').Count
            $tables = [int](Get-SqlValue $options "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '$($db.Schema)';")
            if ($tables -eq 0 -or $tables -ge $expected) { continue }
            $hasTable = [int](Get-SqlValue $options "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '$($db.Schema)' AND table_name = '$($db.Data)';")
            $rows = if ($hasTable -gt 0) { [int](Get-SqlValue $options "SELECT COUNT(*) FROM $($db.Schema).$($db.Data);") } else { 0 }
            if ($rows -gt 0) {
                throw (Tr '{0} is incomplete ({1} of {2} tables) but already contains data. It was left unchanged; restore it from a backup.' $db.Schema $tables $expected)
            }
            Write-Log "$($db.Schema) was only partly created ($tables of $expected tables) and holds no data yet; recreating it." Yellow
            [void](Invoke-Sql $options "DROP DATABASE $($db.Schema); CREATE DATABASE $($db.Schema) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;")
        }
    } finally { Remove-Item $options -Force -ErrorAction SilentlyContinue }
}

# Creates missing tables and applies all pending SQL updates with the core's own
# dbimport tool, so the first worldserver start has nothing left to set up and
# errors show up here instead of in a server window that closes. The SQL files of
# modules installed through AFK Realm are held back from dbimport and applied
# afterwards with a record of their changes (see Invoke-ModuleSql).
# The name players see in the realm list. Chosen in the app on a new installation
# (passed in AC_REALM_NAME); without it the realm keeps the name it has.
function Set-RealmName([string]$Password) {
    $name = "$($env:AC_REALM_NAME)".Trim()
    if (-not $name) { return }
    if ($name.Length -gt 32 -or $name -notmatch "^[A-Za-z0-9][A-Za-z0-9 '.\-]*$") { Write-Log "The server name '$name' is not usable; the realm keeps its name." Yellow; return }
    $options = New-ClientOptions 'acore' $Password
    try {
        $quoted = "'" + $name.Replace("'", "''") + "'"
        Invoke-Sql $options "UPDATE acore_auth.realmlist SET name = $quoted ORDER BY id LIMIT 1;" | Out-Null
        Write-Log "Server name: $name"
    } catch { Write-Log "The server name could not be set: $($_.Exception.Message)" Yellow
    } finally { Remove-Item $options -Force -ErrorAction SilentlyContinue }
}

# EsteriaWoW names its pending SQL in four ways: rev_<date and time> (14 or 17 digits) and rev_<Unix time> in
# milliseconds (13 digits) or nanoseconds (19 digits). The updater applies them by file name, so on a new database a
# Unix-time file of October ran before a dated one of September that creates the table it changes (ERROR 1146
# custom_race_start_spell). Every name is brought to rev_<yyyyMMddHHmmss><milliseconds>, the original number kept
# behind it; the updater recognises a renamed file by its content and does not apply it twice. The next download
# (git reset) brings the original names back, and this runs again before every database update.
function Repair-EsteriaSqlOrder {
    if ($ServerKind -ne 'esteria') { return }
    $updates = [IO.Path]::Combine($Paths.Source, 'data', 'sql', 'updates')
    if (-not (Test-Path $updates)) { return }
    $renamed = 0
    foreach ($dir in @(Get-ChildItem $updates -Directory -Filter 'pending_db_*')) {
        foreach ($file in @(Get-ChildItem $dir.FullName -File -Filter 'rev_*.sql')) {
            $m = [regex]::Match($file.Name, '^rev_(\d+)(.*)$')
            if (-not $m.Success) { continue }
            $digits = $m.Groups[1].Value; $rest = $m.Groups[2].Value
            $name = $null
            if ($digits.Length -eq 14 -and $digits.StartsWith('20')) { $name = 'rev_{0}000_{1}{2}' -f $digits, $digits, $rest }
            elseif ($digits.Length -eq 13 -or $digits.Length -eq 19) {
                $ms = [long]$digits.Substring(0, 13)
                $time = [DateTimeOffset]::FromUnixTimeMilliseconds($ms).UtcDateTime
                $name = 'rev_{0}{1:000}_{2}{3}' -f $time.ToString('yyyyMMddHHmmss', [Globalization.CultureInfo]::InvariantCulture), ($ms % 1000), $digits, $rest
            }
            if (-not $name -or $name -eq $file.Name -or (Test-Path (Join-Path $dir.FullName $name))) { continue }
            Rename-Item -LiteralPath $file.FullName -NewName $name
            $renamed++
        }
    }
    if ($renamed -gt 0) { Write-Log "EsteriaWoW: $renamed SQL file(s) renamed so the updater applies them in the order they were written." }
}

# Module SQL goes by file name on every server kind: mod-nemesis-system's base file (nemesis_system.sql) came after its
# own updates (2026_03_22_...), which change the table it creates (ERROR 1146 character_nemesis). A copy made by an
# earlier run is replaced; the download brings the original name back (module folders are not cleaned).
function Repair-ModuleSqlOrder {
    $renamed = 0
    foreach ($fix in @(@{ Folder = 'modules/mod-nemesis-system/data/sql/db-characters/base'; From = 'nemesis_system.sql'; To = '2026_01_01_00_nemesis_system.sql' })) {
        $from = [IO.Path]::Combine($Paths.Source, $fix.Folder, $fix.From)
        if (-not (Test-Path -LiteralPath $from)) { continue }
        $to = [IO.Path]::Combine($Paths.Source, $fix.Folder, $fix.To)
        if (Test-Path -LiteralPath $to) { Remove-Item -LiteralPath $to -Force }
        Rename-Item -LiteralPath $from -NewName $fix.To
        $renamed++
    }
    if ($renamed -gt 0) { Write-Log "$renamed module SQL file(s) renamed so the updater applies the base file before its updates." }
}

# mod-esteria-housing keeps its SQL in sql\ instead of data\sql\, so the updater never applies it (its README: the files
# are applied by hand, in this order). The EsteriaWoW realm runs with housing on (env/dist/etc), and the module reads its
# tables at startup: without them the worldserver stopped ("housing_decor_catalog doesn't exist"). A database without
# the tables gets the files once, in the README's order; they are written to be applied again without harm.
$EsteriaHousingSql = @(
    @{ Db = 'acore_world'; Check = 'housing_decor_catalog'; Files = @('world\housing_world.sql', 'world\housing_commerce_world.sql',
        'world\housing_adventure_world.sql', 'world\housing_collections_world.sql', 'world\housing_household_world.sql') },
    @{ Db = 'acore_characters'; Check = 'housing_house'; Files = @('characters\housing_characters.sql') }
)
function Install-EsteriaHousingSql([string]$Options) {
    if ($ServerKind -ne 'esteria') { return }
    $folder = [IO.Path]::Combine($Paths.Source, 'modules', 'mod-esteria-housing', 'sql')
    if (-not (Test-Path $folder)) { return }
    foreach ($part in $EsteriaHousingSql) {
        $found = Get-SqlValue $Options ("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '{0}' AND table_name = '{1}';" -f $part.Db, $part.Check)
        if ($found -eq '1') { continue }
        foreach ($file in $part.Files) {
            $path = Join-Path $folder $file
            if (-not (Test-Path $path)) { Write-Log "EsteriaWoW housing: $file is missing, skipped." Yellow; continue }
            Write-Log "EsteriaWoW housing: applying $file to $($part.Db) ..."
            [void](Invoke-Sql $Options ("USE $($part.Db);`n" + [IO.File]::ReadAllText($path)))
        }
    }
}

function Update-Databases([string]$Password) {
    Repair-EsteriaSqlOrder
    Repair-ModuleSqlOrder
    $dbimport = Join-Path $Paths.ServerBin (Exe 'dbimport')
    if (-not (Test-Path $dbimport)) { Write-Log 'dbimport.exe was not built; the worldserver applies the updates on its first start.' Yellow; return }
    $root = New-ClientOptions 'root' $Password
    try {
        Install-ModuleJournal $root
        $managed = @(Get-ManagedModules $root | Where-Object { Test-Path $_.Folder })
        foreach ($m in $managed) {
            # Left over from an interrupted run.
            $leftover = [IO.Path]::Combine($m.Folder, 'data', 'sql.afk-held')
            if ((Test-Path $leftover) -and -not (Test-Path ([IO.Path]::Combine($m.Folder, 'data', 'sql')))) { Rename-Item $leftover 'sql' }
        }
        Restore-ModuleLedgers $root
        try { Repair-SpawnGuidCollisions $root } catch { Write-Log "Spawn guids could not be checked: $($_.Exception.Message)" Yellow }
        $held = @()
        Write-Log 'Creating tables and applying database updates. This can take a while.'
        try {
            foreach ($m in $managed) {
                $sql = [IO.Path]::Combine($m.Folder, 'data', 'sql')
                if (Test-Path $sql) { Rename-Item $sql 'sql.afk-held'; $held += $m.Folder }
            }
            $code = Invoke-Program $dbimport @('--config', (Join-Path $Paths.Configs 'dbimport.conf')) -WorkingDirectory $Paths.Server -AllowFailure
        } finally {
            foreach ($folder in $held) { Rename-Item ([IO.Path]::Combine($folder, 'data', 'sql.afk-held')) 'sql' }
        }
        if ($code -ne 0) { throw (Tr 'A database update failed. The MySQL error is shown just above in the log.') }
        try {
            Repair-ModuleJournal $root
            foreach ($m in $managed) {
                Invoke-ModuleSql $root $m
                $revision = Get-ProgramOutput $script:GitExe @('-C', $m.Folder, 'rev-parse', 'HEAD')
                if ($revision) { [void](Invoke-Sql $root ('UPDATE afk_modules.modules SET revision = {0} WHERE name = {1};' -f (ConvertTo-SqlString $revision), (ConvertTo-SqlString $m.Name))) }
            }
            try { Repair-ManastormReturnPads $root } catch { Write-Log "Manastorm return pads could not be checked: $($_.Exception.Message)" Yellow }
            Install-EsteriaHousingSql $root
        } finally { Save-ModuleList $root }
    } finally { Remove-Item $root -Force -ErrorAction SilentlyContinue }
    Write-Log 'Databases are complete and up to date.'
}

# A CoA core update that inserts spawns under fixed guids fails ("Duplicate entry ... creature.PRIMARY") when a spawn of
# another entry holds one, as CoA Custom's content can. Such a spawn moves to a free guid first (SpawnGuidGuard.cs too).
function Repair-SpawnGuidCollisions([string]$Options) {
    $updates = [IO.Path]::Combine($Paths.Source, 'data', 'sql', 'updates')
    $applied = @{}
    foreach ($n in @(Invoke-Sql $Options 'SELECT name FROM acore_world.updates;' -AllowFailure)) { if ($n) { $applied[$n] = $true } }
    $wanted = @{ creature = @{}; gameobject = @{} }
    $insert = [regex]::new('INSERT\s+(?:IGNORE\s+)?INTO\s+`?(creature|gameobject)`?\s*\(\s*`?guid`?\s*,\s*`?id1?`?\s*,[^)]*\)\s*VALUES\s*(.*?);', 'IgnoreCase, Singleline')
    foreach ($folder in 'db_world', 'pending_db_world') {
        $dir = Join-Path $updates $folder
        if (-not (Test-Path $dir)) { continue }
        foreach ($file in Get-ChildItem $dir -Filter '*.sql') {
            if ($applied.ContainsKey($file.Name)) { continue }
            $text = [IO.File]::ReadAllText($file.FullName)
            $freed = @{}
            # an update that deletes these guids whatever spawn holds them replaces that spawn on purpose
            foreach ($d in [regex]::Matches($text, 'DELETE\s+FROM\s+`?(creature|gameobject)`?\s+WHERE\s+(.*?);', 'IgnoreCase, Singleline')) {
                if ($d.Groups[2].Value -match '`?\bid1?`?\s*(=|IN\b)') { continue }
                $t = $d.Groups[1].Value.ToLowerInvariant()
                foreach ($n in [regex]::Matches($d.Groups[2].Value, '\d+')) { $freed["$t$($n.Value)"] = $true }
                foreach ($b in [regex]::Matches($d.Groups[2].Value, '(\d+)\s+AND\s+(\d+)', 'IgnoreCase')) {
                    $lo = [uint64]$b.Groups[1].Value; $hi = [uint64]$b.Groups[2].Value
                    if ($hi - $lo -lt 100000) { for ($g = $lo; $g -le $hi; $g++) { $freed["$t$g"] = $true } }
                }
            }
            foreach ($m in $insert.Matches($text)) {
                $t = $m.Groups[1].Value.ToLowerInvariant()
                foreach ($r in [regex]::Matches($m.Groups[2].Value, '\(\s*(\d+)\s*,\s*(\d+)\s*,')) {
                    if (-not $freed.ContainsKey("$t$($r.Groups[1].Value)")) { $wanted[$t][[uint32]$r.Groups[1].Value] = [uint32]$r.Groups[2].Value }
                }
            }
        }
    }
    $linked = @{
        creature = @('creature_addon.guid', 'game_event_creature.guid', 'pool_creature.guid', 'creature_formations.memberGUID', 'creature_formations.leaderGUID')
        gameobject = @('gameobject_addon.guid', 'game_event_gameobject.guid', 'pool_gameobject.guid')
    }
    foreach ($table in 'creature', 'gameobject') {
        $want = $wanted[$table]
        if ($want.Count -eq 0) { continue }
        $idColumn = if ((Get-SqlValue $Options "SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = 'acore_world' AND table_name = '$table' AND column_name = 'id1';") -eq '1') { 'id1' } else { 'id' }
        $keys = @($want.Keys)
        $held = @()
        for ($i = 0; $i -lt $keys.Count; $i += 500) {
            $chunk = $keys[$i..([Math]::Min($i + 499, $keys.Count - 1))] -join ','
            foreach ($line in @(Invoke-Sql $Options "SELECT guid, $idColumn FROM acore_world.$table WHERE guid IN ($chunk);")) {
                $cols = "$line".Split("`t")
                if ($cols.Count -ge 2 -and $want[[uint32]$cols[0]] -ne [uint32]$cols[1]) { $held += [uint32]$cols[0] }
            }
        }
        if ($held.Count -eq 0) { continue }
        $next = [Math]::Max([uint32](Get-SqlValue $Options "SELECT COALESCE(MAX(guid), 0) FROM acore_world.$table;"), [uint32](($keys | Measure-Object -Maximum).Maximum)) + 1
        foreach ($guid in $held) {
            [void](Invoke-Sql $Options "UPDATE acore_world.$table SET guid = $next WHERE guid = $guid;")
            foreach ($link in $linked[$table]) {
                $t, $c = $link.Split('.')
                [void](Invoke-Sql $Options "UPDATE IGNORE acore_world.$t SET $c = $next WHERE $c = $guid;" -AllowFailure)
            }
            if ($table -eq 'creature') { [void](Invoke-Sql $Options "UPDATE IGNORE acore_world.smart_scripts SET entryorguid = -$next WHERE entryorguid = -$guid AND source_type = 0;" -AllowFailure) }
            Write-Log "A CoA update needs $table guid $guid; the spawn that held it now has guid $next."
            $next++
        }
    }
}

# Manastorm (CoA core) sends players who die or wipe in a run back to a Teleport Pad in Stormwind or
# Orgrimmar: manastorm_hub_return names the two pads by their gameobject guid, and Manastorm does not
# load at all when one of them is missing ("hub returns require exactly two valid rows"). The CoA core
# gives the Orgrimmar pad guid 6901536, which its Basalthane raid updates delete again (they use
# 6901536-6901538 for their pillars), so on a fresh server the Horde pad is gone. Until the core fixes
# that, a pad that is missing is spawned again here under a free guid, at the place and with the values
# of Manastorm's own SQL, and Manastorm is pointed at it. Nothing happens while the core's pads are
# fine, and pads AFK Realm added that Manastorm no longer points at (the core brought its own) are
# taken out again.
$ManastormReturnPads = @(
    @{ Team = 0; Map = 0; Place = 'Stormwind'; Values = '-8888.36, 590.391, 93.5542, 2.21732, 0, 0, 0.895101, 0.445863' },
    @{ Team = 1; Map = 1; Place = 'Orgrimmar'; Values = '1648.1, -4431.11, 16.9532, 2.18527, 0, 0, 0.887843, 0.460146' }
)
$ManastormPadMark = 'AFK Realm: Manastorm return pad'

function Repair-ManastormReturnPads([string]$Options) {
    $found = Get-SqlValue $Options "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'acore_world' AND table_name = 'manastorm_hub_return';"
    if ($found -ne '1') { return }
    foreach ($pad in $ManastormReturnPads) {
        $row = Get-SqlValue $Options "SELECT COUNT(*) FROM acore_world.manastorm_hub_return WHERE team_id = $($pad.Team);"
        if ($row -ne '1') { continue }
        $fine = Get-SqlValue $Options ("SELECT COUNT(*) FROM acore_world.manastorm_hub_return r JOIN acore_world.gameobject g ON g.guid = r.gameobject_guid " +
            "AND g.id = 20832 AND g.map = $($pad.Map) WHERE r.team_id = $($pad.Team);")
        if ($fine -eq '1') { continue }
        $comment = ConvertTo-SqlString "$ManastormPadMark ($($pad.Place))"
        [void](Invoke-Sql $Options @"
USE acore_world;
SET @guid := (SELECT MAX(guid) + 1 FROM gameobject);
INSERT INTO gameobject (guid, id, map, zoneId, areaId, spawnMask, phaseMask, position_x, position_y, position_z, orientation,
    rotation0, rotation1, rotation2, rotation3, spawntimesecs, animprogress, state, ScriptName, VerifiedBuild, Comment)
VALUES (@guid, 20832, $($pad.Map), 0, 0, 1, 1, $($pad.Values), 300, 0, 1, '', NULL, $comment);
UPDATE manastorm_hub_return SET gameobject_guid = @guid WHERE team_id = $($pad.Team);
"@)
        Write-Log (Tr 'Manastorm: the return pad in {0} was missing from the world database (a fault of the CoA core). AFK Realm put it back.' $pad.Place) Yellow
    }
    $spare = "FROM acore_world.gameobject WHERE Comment LIKE '$ManastormPadMark%' AND guid NOT IN (SELECT gameobject_guid FROM acore_world.manastorm_hub_return)"
    if ((Get-SqlValue $Options "SELECT COUNT(*) $spare;") -ne '0') {
        [void](Invoke-Sql $Options "DELETE $spare;")
        Write-Log (Tr 'Manastorm: the CoA core brings its own return pads now; the ones AFK Realm had added were taken out.')
    }
}

function Stop-Database([string]$Password) {
    if (@(Get-DatabaseProcess).Count -eq 0) { return }
    $root = New-ClientOptions 'root' $Password
    try {
        $previousPreference = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        & (Get-MySqlTool 'mysqladmin.exe') "--defaults-extra-file=$root" shutdown 2>&1 | Out-Null
        $ErrorActionPreference = $previousPreference
    } finally { Remove-Item $root -Force -ErrorAction SilentlyContinue }
    for ($i = 0; $i -lt 60 -and @(Get-DatabaseProcess).Count -gt 0; $i++) { Start-Sleep -Seconds 1 }
    if (@(Get-DatabaseProcess).Count -gt 0) { throw (Tr 'The database could not be stopped cleanly. Close it manually and check logs\mysql-error.log.') }
    Write-Log 'Database stopped cleanly.'
}

# =============================================================================
#  Source code, revisions and updates
# =============================================================================
# The revisions of the last build are kept, so a repair without compiling
# keeps using the code that was actually built.
function Read-Revisions {
    if (-not (Test-Path $Paths.Revisions)) { return }
    foreach ($line in [IO.File]::ReadAllLines($Paths.Revisions)) {
        $f = $line.Split('|')
        if ($f.Count -ne 4 -or $f[3] -notmatch '^[0-9a-f]{40}$') { continue }
        foreach ($part in @(@{ Key = 'core'; Item = $Project.Core }) + @((Get-ExtraParts) | ForEach-Object { @{ Key = 'module'; Item = $_.Item } })) {
            if ($f[0] -eq $part.Key -and ($f[1] -eq $part.Item.Repo -or @($part.Item.Moved) -contains $f[1]) -and $f[2] -eq $part.Item.Branch) { $part.Item.Revision = $f[3] }
        }
    }
}
function Save-Revisions {
    $lines = @('core|{0}|{1}|{2}' -f $Project.Core.Repo, $Project.Core.Branch, $Project.Core.Revision)
    foreach ($part in @(Get-ExtraParts)) { $lines += 'module|{0}|{1}|{2}' -f $part.Item.Repo, $part.Item.Branch, $part.Item.Revision }
    [IO.File]::WriteAllLines($Paths.Revisions, [string[]]$lines)
}
# The built-in patches are part of the compiled server, so their content belongs in the build stamp.
# Without it, an app update with new racial scripts could report "up to date" while the old worldserver
# (built before the patch) keeps running.
# AFK Realm's own core patches: patches\ for the CoA core, patches-<kind>\ for another core (patches-esteria: what
# the EsteriaWoW code needs to compile with Visual Studio). A stock AzerothCore has none.
function Get-BuiltInPatchFolder {
    if ($IsCoa) { return (Join-Path $PSScriptRoot 'patches') }
    return (Join-Path $PSScriptRoot "patches-$ServerKind")
}
function Get-PatchStamp {
    $folder = Get-BuiltInPatchFolder
    $parts = @()
    if (Test-Path -LiteralPath $folder) {
        $parts = @(foreach ($file in @(Get-ChildItem -LiteralPath $folder -Filter '*.patch' | Sort-Object Name)) {
            $digest = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
            '{0}:{1}' -f $file.Name, $digest
        })
    }
    $own = @(Get-OwnPatches | ForEach-Object {
        'own/{0}/{1}:{2}' -f $_.Target, $_.File.Name, (Get-FileHash -LiteralPath $_.File.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    })
    $fixes = @(Get-ModuleFixes | ForEach-Object { 'fix/{0}:{1}' -f [IO.Path]::GetFileName($_.File), (Get-FileHash -LiteralPath $_.File -Algorithm SHA256).Hash.ToLowerInvariant() })
    return ((@($parts) + $own + $fixes) -join ';')
}
# The owner's own patches (Patches\core\*.patch, Patches\mod-playerbots\*.patch; .diff too), in name order.
function Get-OwnPatches {
    foreach ($target in @('core', 'mod-playerbots')) {
        $folder = Join-Path $Paths.OwnPatches $target
        if (-not (Test-Path -LiteralPath $folder)) { continue }
        foreach ($file in @(Get-ChildItem -LiteralPath $folder -File | Where-Object { $_.Extension -eq '.patch' -or $_.Extension -eq '.diff' } | Sort-Object Name)) {
            @{ Target = $target; File = $file }
        }
    }
}
function Get-BuildStamp {
    $parts = @($Project.Core.Revision) + @((Get-ExtraParts) | ForEach-Object { $_.Item.Revision }) + @(Get-PatchStamp)
    return ($parts -join '|')
}

# Brings a repository to an exact revision. Additional module folders inside the
# core's modules\ directory are never touched.
function Sync-Repository([string]$Git, [hashtable]$Item, [string]$Folder, [switch]$KeepModules) {
    # (Not "$sparse = if ... else { @() }": an empty array from an if is no value at all, and .Count on it then
    # stops the engine under strict mode - every CoA update did in 1.3.1-1.3.14.)
    $sparse = @()
    if ($Item.ContainsKey('Sparse')) { $sparse = @($Item.Sparse) }
    if (-not (Test-Path (Join-Path $Folder '.git'))) {
        Remove-Item $Folder -Recurse -Force -ErrorAction SilentlyContinue
        if ($sparse.Count -gt 0) {
            # Only the history, no files yet: the files come with the checkout, for the chosen folders only.
            [void](Invoke-Program $Git @('clone', '--filter=blob:none', '--no-checkout', '--branch', $Item.Branch, '--no-tags', $Item.Repo, $Folder))
        } else {
            $clone = @('clone', '--branch', $Item.Branch, '--no-tags')
            if ($Item.ContainsKey('Lf')) { $clone += @('--config', 'core.autocrlf=false') }
            [void](Invoke-Program $Git ($clone + @($Item.Repo, $Folder)))
        }
    }
    if ($Item.ContainsKey('Lf')) { [void](Invoke-Program $Git @('-C', $Folder, 'config', 'core.autocrlf', 'false')) }
    if ($sparse.Count -gt 0) { [void](Invoke-Program $Git (@('-C', $Folder, 'sparse-checkout', 'set', '--cone') + $sparse)) }
    [void](Invoke-Program $Git @('-C', $Folder, 'remote', 'set-url', 'origin', $Item.Repo))
    [void](Invoke-Program $Git @('-C', $Folder, 'fetch', '--no-tags', 'origin', $Item.Branch))
    if (-not $Item.Revision) {
        # No revision recorded: the one the folder is at, or else the newest of the branch.
        $Item.Revision = Get-ProgramOutput $Git @('-C', $Folder, 'rev-parse', '--verify', '--quiet', 'HEAD')
        if (-not $Item.Revision) { $Item.Revision = Get-ProgramOutput $Git @('-C', $Folder, 'rev-parse', 'FETCH_HEAD') }
    }
    [void](Invoke-Program $Git @('-C', $Folder, 'checkout', '--force', $Item.Revision))
    [void](Invoke-Program $Git @('-C', $Folder, 'reset', '--hard', $Item.Revision))
    $clean = @('-C', $Folder, 'clean', '-ffd')
    if ($KeepModules) { $clean += @('-e', 'modules/') }
    [void](Invoke-Program $Git $clean)
    if ($Item.ContainsKey('Submodules')) {
        foreach ($sub in @($Item.Submodules)) { [void](Invoke-Program $Git @('-C', $Folder, 'submodule', 'update', '--init', '--force', '--depth', '1', '--', $sub)) }
    }
    $head = Get-ProgramOutput $Git @('-C', $Folder, 'rev-parse', 'HEAD')
    if ($head -ne $Item.Revision) { throw (Tr '{0} is at {1} instead of {2}.' $Folder $head $Item.Revision) }
}

function Sync-Sources([string]$Git) {
    Sync-Repository $Git $Project.Core $Paths.Source -KeepModules
    New-Item -ItemType Directory -Force -Path (Join-Path $Paths.Source 'modules') | Out-Null
    foreach ($part in @(Get-ExtraParts)) { Sync-Repository $Git $part.Item $part.Folder }
    Save-Revisions
}

function Get-RemoteHead([string]$Git, [hashtable]$Item) {
    $remote = Get-ProgramOutput $Git @('ls-remote', $Item.Repo, "refs/heads/$($Item.Branch)")
    $latest = if ($remote) { ($remote -split '\s+')[0] } else { '' }
    if ($latest -notmatch '^[0-9a-f]{40}$') { throw (Tr 'Could not reach {0}. Check the internet connection.' $Item.Repo) }
    return $latest
}

# Installs and rebuilds always use the newest code of both branches.
function Resolve-LatestRevisions([string]$Git) {
    $Project.Core.Revision = Get-RemoteHead $Git $Project.Core
    $text = 'Newest version: {0} {1}' -f $(if ($IsCoa) { 'CoA core' } else { $Project.Name }), $Project.Core.Revision.Substring(0, 8)
    foreach ($part in @(Get-ExtraParts)) {
        $part.Item.Revision = Get-RemoteHead $Git $part.Item
        $text += ', {0} {1}' -f $part.Name, $part.Item.Revision.Substring(0, 8)
    }
    Write-Log $text Cyan
}

# Looks for new commits. Core and Playerbots move to the branch head; additional
# modules cloned by the user are fast-forwarded when that is safe.
function Find-Updates([string]$Git) {
    $changes = New-Object Collections.Generic.List[string]
    $pinned = @()
    if ($ModulesOnly) {
        Write-Log 'Modules only: the CoA core and Playerbots stay at the versions the server has.' Cyan
        foreach ($keep in @(@{ Item = $Project.Core; Folder = $Paths.Source }) + @(Get-ExtraParts)) {
            if (-not $keep.Item.Revision -and (Test-Path (Join-Path $keep.Folder '.git'))) {
                $keep.Item.Revision = Get-ProgramOutput $Git @('-C', $keep.Folder, 'rev-parse', 'HEAD')
            }
            # The EsteriaWoW game client came after the server: the first time it is the newest.
            if (-not $keep.Item.Revision -and $keep.ContainsKey('Key') -and $keep.Key -eq 'client') { $keep.Item.Revision = Get-RemoteHead $Git $keep.Item }
            if (-not $keep.Item.Revision) { throw (Tr 'The server has no source code yet; run a full update first.') }
        }
    } else {
        $pinned = @(@{ Name = 'Core'; Item = $Project.Core; Folder = $Paths.Source })
        foreach ($part in @(Get-ExtraParts)) {
            if (-not $CoreOnly -or $part.MovesWithCore) { $pinned += $part; continue }
            # Core only: a part that counts as a module (Dungeon Clear) stays where it is.
            if (-not $part.Item.Revision -and (Test-Path (Join-Path $part.Folder '.git'))) {
                $part.Item.Revision = Get-ProgramOutput $Git @('-C', $part.Folder, 'rev-parse', 'HEAD')
            }
            if (-not $part.Item.Revision) { throw (Tr 'The server has no source code yet; run a full update first.') }
        }
    }
    foreach ($entry in $pinned) {
        $latest = Get-RemoteHead $Git $entry.Item
        $current = if (Test-Path (Join-Path $entry.Folder '.git')) { Get-ProgramOutput $Git @('-C', $entry.Folder, 'rev-parse', 'HEAD') } else { $null }
        if ($current -eq $latest) {
            # Up to date still means "build this one": a part whose revision was never recorded (Dungeon Clear on
            # servers set up before it was a repository of its own) would otherwise be checked out at nothing.
            $entry.Item.Revision = $latest
            Write-Log "$($entry.Name) is up to date."
            continue
        }
        $from = if ($current) { $current.Substring(0, 8) } else { Tr 'none' }
        $changes.Add((Tr '{0}: {1} -> {2}' $entry.Name $from $latest.Substring(0, 8)))
        $entry.Item.Revision = $latest
    }
    $modules = Join-Path $Paths.Source 'modules'
    if ($CoreOnly) { Write-Log 'Core only: the modules stay at the versions the server has.' Cyan; return ,$changes }
    Reset-ModuleFixes $Git   # AFK's fixes are not local changes: they go in again after the update
    foreach ($dir in @(Get-ChildItem $modules -Directory -ErrorAction SilentlyContinue)) {
        if ($dir.FullName -eq $Paths.Playerbots -or $dir.FullName -eq $Paths.DungeonClear -or -not (Test-Path (Join-Path $dir.FullName '.git'))) { continue }
        $upstream = Get-ProgramOutput $Git @('-C', $dir.FullName, 'rev-parse', '--abbrev-ref', '@{u}')
        if (-not $upstream) { Write-Log "$($dir.Name): no tracking branch, skipped." Yellow; continue }
        if ($null -eq (Get-ProgramOutput $Git @('-C', $dir.FullName, 'fetch', '--quiet'))) { Write-Log "$($dir.Name): could not fetch, skipped." Yellow; continue }
        $behind = [int](Get-ProgramOutput $Git @('-C', $dir.FullName, 'rev-list', '--count', 'HEAD..@{u}'))
        if ($behind -eq 0) { Write-Log "$($dir.Name) is up to date."; continue }
        if (Get-ProgramOutput $Git @('-C', $dir.FullName, 'status', '--porcelain', '--untracked-files=no')) {
            # The working tree can already hold exactly what the new commit holds - the changes were applied by
            # hand, or the module was prepared before its commit was pushed. Then only the recorded HEAD is behind,
            # and a fast-forward loses nothing. Without this, the same local changes would keep the module "new"
            # forever: the update skips it every time, while the update check keeps announcing it.
            $aheadText = Get-ProgramOutput $Git @('-C', $dir.FullName, 'rev-list', '--count', '@{u}..HEAD')
            $ahead = if ($aheadText -match '^\d+$') { [int]$aheadText } else { -1 }
            # Compare only the files changed locally: the new commit may add files the old
            # checkout does not have yet, and those additions are not a local conflict.
            $changedText = Get-ProgramOutput $Git @('-C', $dir.FullName, 'diff', '--name-only', 'HEAD')
            $changedFiles = @($changedText -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
            $diffArgs = @('-C', $dir.FullName, 'diff', '--quiet', '@{u}', '--') + $changedFiles
            if ($ahead -eq 0 -and $changedFiles.Count -gt 0 -and (Invoke-Program $Git $diffArgs -AllowFailure) -eq 0) {
                Write-Log "$($dir.Name): the local changes are the new commit's contents already; only the recorded commit is behind, so it is moved forward." Gray
                if ((Invoke-Program $Git @('-C', $dir.FullName, 'reset', '--hard', '@{u}') -AllowFailure) -ne 0) {
                    Write-Log "$($dir.Name): $behind new commit(s), but its local changes could not be set aside; skipped." Yellow; continue
                }
            } else {
                Write-Log "$($dir.Name): $behind new commit(s), but it contains local changes; skipped." Yellow; continue
            }
        } elseif ($null -eq (Get-ProgramOutput $Git @('-C', $dir.FullName, 'merge', '--ff-only', '@{u}'))) {
            Write-Log "$($dir.Name): $behind new commit(s), but the history has diverged; skipped." Yellow; continue
        }
        $changes.Add((Tr '{0}: {1} new commit(s)' $dir.Name $behind))
    }
    return ,$changes
}

# =============================================================================
#  Compiling
# =============================================================================
# Linux: the same build with the compiler and libraries of the distribution. The programs go to Server/bin (where
# AzerothCore puts them on Linux), the config files to Server/configs as on Windows.
# The MySQL client library the build links: the system's when it is MySQL's, otherwise the one of the portable MySQL
# AFK Realm downloads for the database (with its headers and libmysqlclient.so; the server finds it by its rpath).
# MariaDB's library, which several distributions install under the name of MySQL's (Arch's mariadb-libs, Debian's
# default-libmysqlclient-dev, openSUSE's libmysqlclient-devel), lacks what the core uses (MYSQL_OPT_SSL_MODE,
# mysql_stmt_bind_named_param): the build failed with "use of undeclared identifier 'mysql_ssl_mode'".
function Resolve-LinuxMySqlClient {
    $header = Find-Header 'mysql/mysql.h'
    if ($header -and ([IO.File]::ReadAllText($header).Contains('MYSQL_OPT_SSL_MODE'))) { return $null }
    $portableHeader = Join-Path $Paths.MySql 'include/mysql.h'
    $portableLib = @(Get-ChildItem (Join-Path $Paths.MySql 'lib') -Filter 'libmysqlclient.so*' -File -ErrorAction SilentlyContinue | Sort-Object { $_.Name.Length }) | Select-Object -First 1
    if ((Test-Path $portableHeader) -and $portableLib -and ([IO.File]::ReadAllText($portableHeader).Contains('MYSQL_OPT_SSL_MODE'))) {
        Write-Log "The system's MySQL client library is MariaDB's, which cannot build the core; using the one of the portable MySQL ($($portableLib.FullName))." Yellow
        return [pscustomobject]@{ Include = (Join-Path $Paths.MySql 'include'); Library = $portableLib.FullName; LibDir = (Join-Path $Paths.MySql 'lib') }
    }
    throw (Tr "The MySQL client library installed is MariaDB's (or none), and the core cannot be built with it (it needs mysql_ssl_mode and mysql_stmt_bind_named_param of MySQL 8). Install MySQL's client library instead - Arch: yay -S libmysqlclient (AUR); Debian/Ubuntu: libmysqlclient-dev (on Debian from MySQL's APT repository); Fedora: community-mysql-devel; openSUSE: mysql-community-devel from MySQL's repository - then build again.")
}

function Invoke-ConfigureLinux([string]$CMake, $Toolchain, [switch]$Clean) {
    $cache = Join-Path $Paths.Build 'CMakeCache.txt'
    $samePlace = $true
    if (Test-Path $cache) {
        $text = [IO.File]::ReadAllText($cache)
        $m = [regex]::Match($text, '(?m)^CMAKE_CACHEFILE_DIR:INTERNAL=(.*?)\r?$')
        if ($m.Success -and $m.Groups[1].Value.Trim().TrimEnd('/') -ne $Paths.Build.TrimEnd('/')) {
            Write-Log "The build folder was made at $($m.Groups[1].Value.Trim()); the server folder was copied or moved, so the build starts afresh (this takes longer once)."
            $samePlace = $false
        }
        $g = [regex]::Match($text, '(?m)^CMAKE_GENERATOR:INTERNAL=(.*?)\r?$')
        if ($g.Success -and $g.Groups[1].Value.Trim() -ne $Toolchain.Generator) { $samePlace = $false }
        # a cache made with another compiler (clang before, g++ now) cannot be switched
        $c = [regex]::Match($text, '(?m)^CMAKE_CXX_COMPILER:\w+=(.*?)\r?$')
        if ($c.Success -and $c.Groups[1].Value.Trim() -ne $Toolchain.Compiler) { $samePlace = $false }
    }
    if ($Clean -or -not $samePlace) { Remove-Item $Paths.Build -Recurse -Force -ErrorAction SilentlyContinue }
    New-Item -ItemType Directory -Force -Path $Paths.Build, $Paths.Server | Out-Null
    $confDir = Join-Path $Paths.Source 'conf'
    New-Item -ItemType Directory -Force -Path $confDir | Out-Null
    [IO.File]::WriteAllText((Join-Path $confDir 'config.cmake'), "# Written by AFK Realm.`n")
    $cc = if ($Toolchain.Compiler -like '*clang++') { $Toolchain.Compiler -replace 'clang\+\+$', 'clang' } else { $Toolchain.Compiler -replace 'g\+\+$', 'gcc' }
    $arguments = @(
        '-S', $Paths.Source, '-B', $Paths.Build, '-G', $Toolchain.Generator,
        '-DCMAKE_BUILD_TYPE=RelWithDebInfo',
        "-DCMAKE_C_COMPILER=$cc", "-DCMAKE_CXX_COMPILER=$($Toolchain.Compiler)",
        "-DCMAKE_INSTALL_PREFIX=$($Paths.Server)",
        "-DCONF_DIR=$($Paths.Configs)",
        '-DTOOLS_BUILD=all', '-DSCRIPTS=static', '-DMODULES=static',
        "-DGIT_EXECUTABLE=$script:GitExe") + @(Get-ModuleLinkageArgs)
    if (-not $Toolchain.Jemalloc) { $arguments += '-DNOJEM=1' }
    # clang refuses a PCH built against an older /usr/include (a system update changes the header mtimes), and Ninja
    # does not track that. Disable precompiled headers on Linux; the build is a little slower but never stops there.
    $arguments += '-DCMAKE_DISABLE_PRECOMPILE_HEADERS=ON'
    # clang's GCC folder (Resolve-LinuxToolchain); empty again when it is no longer needed
    $gccFlag = if ($Toolchain.GccInstallDir) { "--gcc-install-dir=$($Toolchain.GccInstallDir)" } else { '' }
    $arguments += @("-DCMAKE_C_FLAGS=$gccFlag", "-DCMAKE_CXX_FLAGS=$gccFlag")
    $mysql = Resolve-LinuxMySqlClient
    if ($mysql) {
        $arguments += @('-U', 'MYSQL_*', "-DMYSQL_INCLUDE_DIR=$($mysql.Include)", "-DMYSQL_LIBRARY=$($mysql.Library)",
                        "-DCMAKE_BUILD_RPATH=$($mysql.LibDir)", "-DCMAKE_INSTALL_RPATH=$($mysql.LibDir)")
    }
    [void](Invoke-Program $CMake $arguments)
}

function Invoke-Configure([string]$CMake, $VisualStudio, [string]$OpenSsl, [string]$Boost, [switch]$Clean) {
    # A cache created for another Visual Studio instance cannot be switched, so it is started fresh.
    $cache = Join-Path $Paths.Build 'CMakeCache.txt'
    $instance = $VisualStudio.Path.Replace('\', '/')
    # CMake notes the instance as INTERNAL when it found it itself and as UNINITIALIZED when it was named on
    # the command line (as below), so the type is not looked at. Looking for INTERNAL only threw the build
    # folder away before every build, and every update compiled everything again.
    $sameInstance = (Test-Path $cache) -and [regex]::IsMatch([IO.File]::ReadAllText($cache), '(?m)^CMAKE_GENERATOR_INSTANCE:[A-Z]+=' + [regex]::Escape($instance) + '(,|\r?$)')
    # A server folder that was copied or moved (a test copy of the server, say) brings the cache of the old place,
    # which CMake refuses ("CMakeCache.txt directory ... is different"); the build starts afresh there.
    $samePlace = $true
    if (Test-Path $cache) {
        $m = [regex]::Match([IO.File]::ReadAllText($cache), '(?m)^CMAKE_CACHEFILE_DIR:INTERNAL=(.*?)\r?$')
        if ($m.Success) {
            $was = $m.Groups[1].Value.Trim().Replace('\', '/').TrimEnd('/')
            $now = $Paths.Build.Replace('\', '/').TrimEnd('/')
            $samePlace = [string]::Equals($was, $now, [StringComparison]::OrdinalIgnoreCase)
            if (-not $samePlace) { Write-Log "The build folder was made at $was; the server folder was copied or moved, so the build starts afresh (this takes longer once)." }
        }
    }
    if ($Clean -or ((Test-Path $cache) -and (-not $sameInstance -or -not $samePlace))) {
        Remove-Item $Paths.Build -Recurse -Force -ErrorAction SilentlyContinue
    }
    New-Item -ItemType Directory -Force -Path $Paths.Build, $Paths.Server | Out-Null

    # The core includes conf\config.cmake automatically. Defining the Windows version
    # for every file silences the Boost.Asio "_WIN32_WINNT" warnings in modules.
    $confDir = Join-Path $Paths.Source 'conf'
    New-Item -ItemType Directory -Force -Path $confDir | Out-Null
    [IO.File]::WriteAllText((Join-Path $confDir 'config.cmake'), "add_compile_definitions(_WIN32_WINNT=0x0A00 WINVER=0x0A00)`r`n")

    # CMake's own Visual Studio search skips instances that are incomplete or wait
    # for a restart; naming the verified instance (path and version) avoids that.
    if ($VisualStudio.Version) { $instance += ",version=$($VisualStudio.Version)" }
    $forward = { param($p) $p.Replace('\', '/') }
    [void](Invoke-Program $CMake (@(
        '-S', $Paths.Source, '-B', $Paths.Build, '-G', 'Visual Studio 17 2022', '-A', 'x64',
        "-DCMAKE_GENERATOR_INSTANCE=$instance",
        "-DCMAKE_INSTALL_PREFIX=$(& $forward $Paths.Server)",
        '-DTOOLS_BUILD=all', '-DSCRIPTS=static', '-DMODULES=static',
        # Boost found before (by a failed run, with another Boost) is looked for again
        '-U', 'Boost_*',
        "-DBOOST_ROOT=$(& $forward $Boost)", "-DBoost_ROOT=$(& $forward $Boost)",
        "-DOPENSSL_ROOT_DIR=$(& $forward $OpenSsl)", '-DOPENSSL_USE_STATIC_LIBS=FALSE',
        "-DMYSQL_INCLUDE_DIR=$(& $forward (Join-Path $Paths.MySql 'include'))",
        "-DMYSQL_LIBRARY=$(& $forward (Join-Path $Paths.MySql 'lib\mysqlclient.lib'))",
        "-DMYSQL_EXECUTABLE=$(& $forward (Get-MySqlTool 'mysql.exe'))",
        "-DGIT_EXECUTABLE=$(& $forward $script:GitExe)") + @(Get-ModuleLinkageArgs)))
}

# The Visual Studio project passes every C++ include directory of the linked targets to the resource compiler
# as well. On a large server (CoA + Playerbots + the modules) that is several hundred absolute paths and more than
# 32,000 characters, so Windows refuses to start rc.exe ("MSB6003: The filename or extension is too long") even
# though the individual paths are valid. The resource files only include their own resource.h, the generated
# revision.h and the Windows SDK headers; the C++ module directories are not needed. Replace the oversized list
# after CMake has written the projects, before MSBuild runs.
function Limit-ResourceCompilerIncludes {
    if (-not $OnWindows) { return }
    $limit = 16000
    $projects = @(Get-ChildItem -LiteralPath $Paths.Build -Recurse -Filter '*.vcxproj' -File -ErrorAction SilentlyContinue |
                  Where-Object { $_.BaseName -in @('authserver', 'worldserver') })
    foreach ($project in $projects) {
        $bytes = [IO.File]::ReadAllBytes($project.FullName)
        $hasBom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
        $text = [IO.File]::ReadAllText($project.FullName)
        if (-not $text.Contains('<ResourceCompile')) { continue }
        $state = @{ Changed = $false; Before = 0; After = 0 }
        $evaluator = {
            param($match)
            $before = $match.Groups[2].Value
            if ($before.Length -le $limit) { return $match.Value }
            $state.Changed = $true
            $state.Before = [Math]::Max($state.Before, $before.Length)
            $app = $project.BaseName
            $replacement = '$(ProjectDir)..\..\..;$(ProjectDir)..\..\..\..\Source\src\server\apps\' + $app
            $state.After = [Math]::Max($state.After, $replacement.Length)
            return $match.Groups[1].Value + $replacement + $match.Groups[3].Value
        }
        # Stay inside one ResourceCompile element: do not let the match run from the item to a later definition.
        $pattern = '(?s)(<ResourceCompile(?:\s[^>]*)?>(?:(?!</ResourceCompile>).)*?<AdditionalIncludeDirectories>)(.*?)(</AdditionalIncludeDirectories>)'
        $updated = [regex]::Replace($text, $pattern, $evaluator)
        if ($state.Changed) {
            [IO.File]::WriteAllText($project.FullName, $updated, (New-Object Text.UTF8Encoding($hasBom)))
            Write-Log ("Resource compiler: {0} include list shortened from {1} to {2} characters so rc.exe can start." -f $project.BaseName, $state.Before, $state.After)
        }
    }
}

function Invoke-Compile([string]$CMake) {
    # '--parallel' is the number of projects built at once; each project already
    # compiles on all cores. Too many at once exhausts memory (C1076/C3859), so the
    # count follows the free memory and a memory failure is retried one by one.
    if ($OnWindows) {
        $freeGB = [double](Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB
        $jobs = [int][math]::Max(1, [math]::Min(4, [math]::Floor($freeGB / 4)))
        Write-Log ('Free memory {0:N1} GB - building {1} project(s) at a time. This may take a long time.' -f $freeGB, $jobs)
    } else {
        # On Linux every job is one compiler; the big files of Playerbots need up to 2 GB each.
        $available = [regex]::Match([IO.File]::ReadAllText('/proc/meminfo'), '(?m)^MemAvailable:\s+(\d+)')
        $freeGB = if ($available.Success) { [double]$available.Groups[1].Value / 1MB } else { 4 }
        $jobs = [int][math]::Max(1, [math]::Min([Environment]::ProcessorCount, [math]::Floor($freeGB / 2)))
        Write-Log ('Free memory {0:N1} GB, {1} processor cores - compiling {2} file(s) at a time. This may take a long time.' -f $freeGB, [Environment]::ProcessorCount, $jobs)
    }
    $sources = @(Get-ChildItem $Paths.Source -Recurse -Filter '*.cpp' -File -ErrorAction SilentlyContinue |
                 Where-Object { $_.FullName -notmatch '[\\/](deps|test|tests)[\\/]' }).Count
    Send-Event 'SOURCES' "$sources"
    $target = if ($OnWindows) { 'INSTALL' } else { 'install' }
    $arguments = @('--build', $Paths.Build, '--config', 'RelWithDebInfo', '--target', $target, '--parallel')
    $code = Invoke-Program $CMake ($arguments + "$jobs") -AllowFailure
    if ($code -eq 0) { return }
    $tail = (Get-Content $Paths.Log -Tail 3000 -ErrorAction SilentlyContinue) -join "`n"
    # A system update rewrites /usr/include/*.h; clang then refuses the precompiled header built against the old
    # mtimes ("has been modified since the precompiled header ... was built"). Ninja does not track that, so drop
    # the stale PCH and build again instead of failing the install.
    if ($tail -match 'has been modified since the precompiled header') {
        $stale = @(Get-ChildItem -LiteralPath $Paths.Build -Recurse -Filter 'cmake_pch*' -File -ErrorAction SilentlyContinue)
        foreach ($p in $stale) { try { Remove-Item -LiteralPath $p.FullName -Force } catch { } }
        Write-Log ("The precompiled header is older than the system headers (a system update touched them); {0} stale file(s) removed, compiling again without PCH." -f $stale.Count) Yellow
        # Also turn PCH off in the existing cache: deleting the file alone can leave Ninja's deps believing it is current.
        [void](Invoke-Program $CMake @('-S', $Paths.Source, '-B', $Paths.Build, '-DCMAKE_DISABLE_PRECOMPILE_HEADERS=ON'))
        [void](Invoke-Program $CMake ($arguments + "$jobs"))
        return
    }
    # MSVC now and then breaks down by itself (C1001, D8040), mostly when memory is short; the same file compiles the next time.
    if ($tail -match 'C1001|D8040') {
        Write-Log 'The compiler itself crashed (C1001/D8040). Building once more, one project at a time (finished parts are kept).' Yellow
        [void](Invoke-Program $CMake ($arguments + '1'))
        return
    }
    if ($jobs -gt 1 -and $tail -match 'C1076|C3859|C1060|C1002|out of heap|heap limit|Heapgrenze|virtuellen Speichers|virtual memory exhausted|Killed signal terminated|cannot allocate memory|out of memory') {
        Write-Log 'The compiler ran out of memory. Retrying one project at a time (finished parts are kept). Closing games and browsers helps.' Yellow
        [void](Invoke-Program $CMake ($arguments + '1'))
        return
    }
    throw (Tr 'Compiling failed (exit code {0}). The first error is usually a few hundred lines above the end of logs\install.log.' $code)
}

function Copy-Runtime([string]$OpenSsl) {
    if (-not $OnWindows) { return }                         # Linux: the system's libraries
    Copy-Item (Join-Path $Paths.MySql 'lib\libmysql.dll') $Paths.Server -Force
    foreach ($dll in @(Get-ChildItem $OpenSsl -Recurse -Filter '*.dll' | Where-Object { $_.Name -match '^(libssl|libcrypto)-3' -or $_.Name -eq 'legacy.dll' })) {
        Copy-Item $dll.FullName $Paths.Server -Force
    }
    # vmap4_extractor needs z.dll; it is built into the build output and was not
    # copied into Server, so the CoA map extraction failed with a load error.
    $z = @(Get-ChildItem (Join-Path $Paths.Build 'bin') -Recurse -Filter 'z.dll' -ErrorAction SilentlyContinue | Select-Object -First 1)
    if ($z) { Copy-Item $z.FullName $Paths.Server -Force }
    if (-not (Get-ChildItem $Paths.Server -Filter 'libssl*.dll')) { throw (Tr 'The OpenSSL runtime DLLs were not found.') }
}

# =============================================================================
#  Server configuration
# =============================================================================
function Set-ConfigValue([string]$File, [string]$Key, [string]$Value) {
    $text = [IO.File]::ReadAllText($File)
    $pattern = '(?m)^[ \t]*' + [regex]::Escape($Key) + '[ \t]*=.*$'
    $line = "$Key = $Value"
    if ([regex]::IsMatch($text, $pattern)) { $text = ([regex]$pattern).Replace($text, $line.Replace('$', '$$'), 1) }
    else { $text = $text.TrimEnd("`r", "`n") + "`r`n$line`r`n" }
    [IO.File]::WriteAllText($File, $text, (New-Object Text.UTF8Encoding($false)))
}

# Activates every *.conf.dist that has no .conf yet and appends options that newer
# templates introduced, with their default values. Existing values are never changed.
$script:FreshConfigs = @{}
function Update-ConfigFiles {
    foreach ($template in @(Get-ChildItem $Paths.Configs -Recurse -Filter '*.conf.dist')) {
        $config = $template.FullName.Substring(0, $template.FullName.Length - 5)
        if (-not (Test-Path $config)) { Copy-Item $template.FullName $config; Write-Log "Created $(Split-Path $config -Leaf)"; $script:FreshConfigs[$config] = $true; continue }
        $text = [IO.File]::ReadAllText($config)
        $known = @{}
        foreach ($m in [regex]::Matches($text, '(?m)^[ \t]*([A-Za-z][\w.]*)[ \t]*=')) { $known[$m.Groups[1].Value] = $true }
        $added = New-Object Collections.Generic.List[string]
        foreach ($m in [regex]::Matches([IO.File]::ReadAllText($template.FullName), '(?m)^[ \t]*([A-Za-z][\w.]*)[ \t]*=.*$')) {
            if ($known.ContainsKey($m.Groups[1].Value)) { continue }
            $known[$m.Groups[1].Value] = $true
            $added.Add($m.Value.Trim())
        }
        if ($added.Count -eq 0) { continue }
        $block = "`r`n`r`n# New options from $($template.Name) (default values, added automatically)`r`n" + ($added -join "`r`n") + "`r`n"
        [IO.File]::WriteAllText($config, $text.TrimEnd("`r", "`n") + $block, (New-Object Text.UTF8Encoding($false)))
        Write-Log "Added $($added.Count) new option(s) to $(Split-Path $config -Leaf)"
    }
}

# EsteriaWoW keeps the configuration its realm runs with in env/dist/etc (which modules are on and how they are
# set). A new server starts from those files instead of the bare templates; a .conf the server has already is
# never replaced. The database lines, paths and the like are set by Set-ServerConfig afterwards, as on any server.
function Copy-EsteriaConfigs {
    if ($ServerKind -ne 'esteria') { return }
    $shipped = Join-Path $Paths.Source 'env\dist\etc'
    if (-not (Test-Path $shipped)) { return }
    $copied = 0
    foreach ($file in @(Get-ChildItem $shipped -Recurse -File -Filter '*.conf')) {
        $relative = $file.FullName.Substring($shipped.Length).TrimStart('\', '/')
        $target = Join-Path $Paths.Configs $relative
        if (Test-Path $target) { continue }
        # Only for what the build installed: a .conf whose module is not built would be a leftover.
        if (-not (Test-Path ($target + '.dist'))) { continue }
        Copy-Item $file.FullName $target
        $copied++
    }
    if ($copied -gt 0) { Write-Log "EsteriaWoW: $copied configuration file(s) taken from the realm's own settings (env/dist/etc)." }
}

function Set-ServerConfig([string]$Password) {
    Copy-EsteriaConfigs
    Update-ConfigFiles
    $auth = Join-Path $Paths.Configs 'authserver.conf'
    $world = Join-Path $Paths.Configs 'worldserver.conf'
    foreach ($file in $auth, $world) { if (-not (Test-Path $file)) { throw (Tr 'Missing configuration file {0}.' $file) } }
    $connection = { param($schema) '"127.0.0.1;{0};acore;{1};{2}"' -f $DatabasePort, $Password, $schema }
    $mysql = '"' + (Get-MySqlTool 'mysql.exe').Replace('\', '/') + '"'
    if (-not $OnWindows) {
        # The worldserver reads commands from its terminal and stops at the end of its input; started in the
        # background by AFK Realm it has none. Commands go through the remote service instead.
        Set-ConfigValue $world 'Console.Enable' '0'
    }
    Set-ConfigValue $auth 'LoginDatabaseInfo' (& $connection 'acore_auth')
    Set-ConfigValue $auth 'MySQLExecutable' $mysql
    # CoA's template enables HWID bans without a secret, so the authserver refuses to start.
    # A home server has no use for them; an admin who sets a secret keeps his choice.
    $secret = "$(Get-ConfigValue $auth 'HWID.Secret')".Trim('"', ' ')
    if ((Get-ConfigValue $auth 'HWID.Enabled') -eq '1' -and $secret.Length -lt 32) {
        Set-ConfigValue $auth 'HWID.Enabled' '0'
        if ((Get-ConfigValue $world 'HWID.Enabled') -eq '1') { Set-ConfigValue $world 'HWID.Enabled' '0' }
        Write-Log 'HWID bans switched off (HWID.Enabled = 0): CoA enables them without a secret, and the authserver would not start.'
    }
    Set-ConfigValue $world 'LoginDatabaseInfo' (& $connection 'acore_auth')
    Set-ConfigValue $world 'WorldDatabaseInfo' (& $connection 'acore_world')
    Set-ConfigValue $world 'CharacterDatabaseInfo' (& $connection 'acore_characters')
    Set-ConfigValue $world 'PlayerbotsDatabaseInfo' (& $connection 'acore_playerbots')
    Set-ConfigValue $world 'MySQLExecutable' $mysql
    Set-ConfigValue $world 'DataDir' ('"' + $Paths.Data.Replace('\', '/') + '"')
    if ($ServerKind -eq 'esteria') {
        # The Eluna scripts of EsteriaWoW (AIO and the race scripts) are read from the module that brings them.
        $lua = [IO.Path]::Combine($Paths.Source, 'modules', 'mod-worgoblin-high-elf', 'lua_scripts')
        if (Test-Path $lua) { Set-ConfigValue $world 'Eluna.ScriptPath' ('"' + $lua.Replace('\', '/') + '"') }
    }
    # Lets the worldserver apply the fork's later SQL updates from the source tree.
    Set-ConfigValue $world 'SourceDirectory' ('"' + $Paths.Source.Replace('\', '/') + '"')
    $import = Join-Path $Paths.Configs 'dbimport.conf'
    if (Test-Path $import) {
        Set-ConfigValue $import 'LoginDatabaseInfo' (& $connection 'acore_auth')
        Set-ConfigValue $import 'WorldDatabaseInfo' (& $connection 'acore_world')
        Set-ConfigValue $import 'CharacterDatabaseInfo' (& $connection 'acore_characters')
        Set-ConfigValue $import 'MySQLExecutable' $mysql
        Set-ConfigValue $import 'SourceDirectory' ('"' + $Paths.Source.Replace('\', '/') + '"')
    }
    $bots = @(Get-ChildItem $Paths.Configs -Recurse -Filter 'playerbots.conf') | Select-Object -First 1
    if ($bots) {
        Set-ConfigValue $bots.FullName 'PlayerbotsDatabaseInfo' (& $connection 'acore_playerbots')
        # AFK Realm's bot dashboard reads this snapshot: on from the first start, not after a manual click.
        # (Settings of the CoA fork of mod-playerbots only.)
        if ($IsCoa) {
            $status = Join-Path $Paths.Logs 'bot-status.json'
            [void][IO.Directory]::CreateDirectory($Paths.Logs)
            Set-ConfigValue $bots.FullName 'AiPlayerbot.CoaStatusFile' ('"' + $status.Replace('\', '/') + '"')
            Set-ConfigValue $bots.FullName 'AiPlayerbot.CoaStatusIntervalSeconds' '5'
        }
    }
    Write-Log 'Server configuration updated.'
}

# =============================================================================
#  CoA world data
# =============================================================================
function Resolve-Python {
    if (-not $OnWindows) {
        $python = Find-Program 'python3'
        if (-not $python) { throw (Tr '{0} is not installed. {1}' 'python3' (Get-LinuxPackageHint)) }
        if ((Invoke-Program $python @('-c', 'import sys, hashlib, zipfile; assert sys.version_info >= (3, 9)') -AllowFailure) -ne 0) {
            throw (Tr 'Python 3.9 or newer is needed. {0}' (Get-LinuxPackageHint))
        }
        return $python
    }
    $python = Join-Path $Paths.Deps 'Python\python.exe'
    if (-not (Test-Path $python)) {
        $zip = Save-Download $Downloads.Python.Url ('python-{0}-embed-amd64.zip' -f $Downloads.Python.Version) $Downloads.Python.Sha256 $Downloads.Python.MinBytes
        Expand-Download $zip (Join-Path $Paths.Deps 'Python')
    }
    [void](Invoke-Program $python @('-c', 'import sys, hashlib, zipfile; assert sys.version_info >= (3, 11)'))
    return $python
}

# The CoA core only starts with the CoA client's own DBC tables, which the stock
# map_extractor cannot read from the client's custom patch archives. The map data
# step of the GUI extracts them with the fork's client_dbc.py, Python and mpqcli.
function Resolve-DbcTools {
    $script = Join-Path $Paths.Source 'apps\coa-dbc\client_dbc.py'
    if (-not (Test-Path $script)) { return }
    [void](Resolve-Python)
    $mpq = if ($OnWindows) { $Downloads.MpqCli } else { $Downloads.MpqCliLinux }
    $tool = Join-Path $Paths.Deps ('Tools\' + (Exe 'mpqcli'))
    if (-not (Test-Path $tool) -or -not (Test-FileHash $tool $mpq.Sha256)) {
        $file = Save-Download $mpq.Url $(if ($OnWindows) { 'mpqcli-{0}.exe' -f $mpq.Version } else { 'mpqcli-{0}-linux' -f $mpq.Version }) $mpq.Sha256 $mpq.MinBytes
        New-Item -ItemType Directory -Force -Path (Split-Path $tool) | Out-Null
        Copy-Item $file $tool -Force
        if (-not $OnWindows) { [void](Invoke-Program 'chmod' @('755', $tool)) }
    }
    Write-Log 'Tools for the CoA client DBC extraction are ready.'
}

# The CoA world package is imported once, into an empty acore_world, before the
# worldserver starts for the first time. Later changes arrive as SQL updates.
function Import-WorldData([string]$Password) {
    $importer = Join-Path $Paths.Source $Project.WorldImporter
    if (-not (Test-Path $importer)) { Write-Log 'This core has no world data package; skipped.'; return }
    $options = New-ClientOptions 'acore' $Password
    try {
        $tables = [int](Get-SqlValue $options "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'acore_world';")
        if ($tables -gt 0) { Write-Log "The world database already contains $tables tables; the package is only imported into an empty database."; return }
        $python = Resolve-Python
        [void](Invoke-Program $python @($importer, 'verify'))
        Write-Log 'Importing about 500 MB of world data. This can take a while; progress is shown every 25 tables.'
        try {
            [void](Invoke-Program $python @($importer, 'bootstrap', '--mysql', (Get-MySqlTool 'mysql.exe'), '--defaults-file', $options, '--database', 'acore_world'))
        } catch {
            # A partial import has to be removed; the importer only accepts an empty database.
            Write-Log 'The world import failed; resetting acore_world so the next attempt starts clean.' Yellow
            [void](Invoke-Sql $options 'DROP DATABASE IF EXISTS acore_world; CREATE DATABASE acore_world CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;' -AllowFailure)
            throw
        }
        Write-Log 'World data imported and verified.'
    } finally { Remove-Item $options -Force -ErrorAction SilentlyContinue }
}

# =============================================================================
#  Launchers and checks
# =============================================================================
# Linux: start-server.sh does what START-SERVER.cmd does on Windows - for starting the server without AFK Realm.
function Write-LaunchersLinux([string]$Password) {
    $authPort = 3724
    $authConf = Join-Path $Paths.Configs 'authserver.conf'
    $worldConf = Join-Path $Paths.Configs 'worldserver.conf'
    $m = if (Test-Path $authConf) { Select-String -Path $authConf -Pattern '^\s*RealmServerPort\s*=\s*(\d+)' | Select-Object -First 1 } else { $null }
    if ($m) { $authPort = [int]$m.Matches[0].Groups[1].Value }
    $cnf = Join-Path $Paths.Db 'launcher.cnf'
    [IO.File]::WriteAllText($cnf, "[client]`nuser=acore`npassword=`"$Password`"`nhost=127.0.0.1`nport=$DatabasePort`nprotocol=tcp`n", (New-Object Text.UTF8Encoding($false)))
    [void](Invoke-Program 'chmod' @('600', $cnf))
    $q = { param($t) "'" + $t.Replace("'", "'\''") + "'" }
    $lines = @(
        '#!/bin/sh'
        '# Starts database, authserver and worldserver in the background. Created by AFK Realm.'
        "cd $(& $q $Paths.Server) || exit 1"
        'port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }'
        'wait_port() { i=0; while [ $i -lt "$2" ]; do port_open "$1" && return 0; sleep 1; i=$((i+1)); done; return 1; }'
        "if [ ! -d $(& $q (Join-Path $Paths.Data 'maps')) ]; then echo 'WARNING: map data is missing in Server/Data - create it first.'; exit 1; fi"
        "if ! port_open $DatabasePort; then"
        "  setsid -f $(& $q (Join-Path $Paths.Db 'mysqld.sh')) --defaults-file=$(& $q $Paths.MyIni) </dev/null >/dev/null 2>&1"
        "  wait_port $DatabasePort 90 || { echo 'The database did not start. See logs/mysql-error.log.'; exit 1; }"
        'fi'
        "pgrep -f $(& $q (Join-Path $Paths.ServerBin 'worldserver')) >/dev/null || $(& $q (Get-MySqlTool 'mysql')) --defaults-extra-file=$(& $q $cnf) -e 'UPDATE acore_auth.realmlist SET flag = flag & ~1' >/dev/null 2>&1"
        "setsid -f $(& $q (Join-Path $Paths.ServerBin 'authserver')) --config $(& $q $authConf) </dev/null >/dev/null 2>&1"
        "wait_port $authPort 120 || { echo 'The authserver did not become ready. See Server/Auth.log.'; exit 1; }"
        "setsid -f $(& $q (Join-Path $Paths.ServerBin 'worldserver')) --config $(& $q $worldConf) </dev/null >/dev/null 2>&1"
        "echo 'The worldserver is loading; its log is Server/Server.log.'"
    )
    $file = Join-Path $Paths.Root 'start-server.sh'
    [IO.File]::WriteAllText($file, ($lines -join "`n") + "`n")
    [void](Invoke-Program 'chmod' @('755', $file))
}

function Write-Launchers([string]$Password) {
    if (-not $OnWindows) { Write-LaunchersLinux $Password; return }
    $portCheck = { param($port, $seconds) "powershell -NoProfile -Command `"`$t=[DateTime]::Now.AddSeconds($seconds); while([DateTime]::Now -lt `$t){ try { (New-Object Net.Sockets.TcpClient('127.0.0.1',$port)).Close(); exit 0 } catch { Start-Sleep 1 } }; exit 1`" >nul 2>&1" }
    $mysqld = Join-Path $Paths.MySql 'bin\mysqld.exe'
    $authPort = 3724
    $authConf = Join-Path $Paths.Configs 'authserver.conf'
    $m = if (Test-Path $authConf) { Select-String -Path $authConf -Pattern '^\s*RealmServerPort\s*=\s*(\d+)' | Select-Object -First 1 } else { $null }
    if ($m) { $authPort = [int]$m.Matches[0].Groups[1].Value }
    # Login for the launcher's one maintenance query (same password as in worldserver.conf).
    $cnf = Join-Path $Paths.Db 'launcher.cnf'
    [IO.File]::WriteAllText($cnf, "[client]`r`nuser=acore`r`npassword=`"$Password`"`r`nhost=127.0.0.1`r`nport=$DatabasePort`r`nprotocol=tcp`r`n", (New-Object Text.UTF8Encoding($false)))
    $mysql = Get-MySqlTool 'mysql.exe'
    # Waits for a port, but gives up as soon as the server process has closed.
    $serverCheck = { param($port, $seconds, $exe) "powershell -NoProfile -Command `"`$t=[DateTime]::Now.AddSeconds($seconds); Start-Sleep 2; while([DateTime]::Now -lt `$t){ try { (New-Object Net.Sockets.TcpClient('127.0.0.1',$port)).Close(); exit 0 } catch { if (-not (Get-Process $exe -ErrorAction SilentlyContinue)) { exit 2 }; Start-Sleep 1 } }; exit 1`" >nul 2>&1" }
    $lines = @(
        '@echo off'
        'rem Starts database, authserver and worldserver. Created by AFK Realm.'
        'setlocal'
        "if not exist `"$($Paths.Data)\maps`" echo WARNING: map data is missing in Server\Data - create it first.& pause& exit /b 1"
        (& $portCheck $DatabasePort 1)
        'if errorlevel 1 ('
        "  start `"Database`" /min `"$mysqld`" --defaults-file=`"$($Paths.MyIni)`""
        "  $(& $portCheck $DatabasePort 90)"
        '  if errorlevel 1 echo The database did not start. See logs\mysql-error.log.& pause& exit /b 1'
        ')'
        'rem A worldserver that crashed while loading leaves its realm marked "not ready"; the authserver would refuse to start.'
        "tasklist /FI `"IMAGENAME eq worldserver.exe`" | find /I `"worldserver.exe`" >nul || `"$mysql`" --defaults-extra-file=`"$cnf`" -e `"UPDATE acore_auth.realmlist SET flag = flag & ~1`" >nul 2>&1"
        "start `"Authserver`" /D `"$($Paths.Server)`" `"$($Paths.Server)\authserver.exe`" --config `"$authConf`""
        'echo Waiting for the authserver ...'
        (& $serverCheck $authPort 120 'authserver')
        'if errorlevel 2 echo The authserver closed while starting. See Server\Auth.log.& pause& exit /b 1'
        'if errorlevel 1 echo The authserver did not become ready. Check its window.& pause& exit /b 1'
        "start `"Worldserver`" /D `"$($Paths.Server)`" `"$($Paths.Server)\worldserver.exe`" --config `"$(Join-Path $Paths.Configs 'worldserver.conf')`""
    )
    [IO.File]::WriteAllLines((Join-Path $Paths.Root 'START-SERVER.cmd'), $lines, [Text.Encoding]::ASCII)
}

function Test-Installation {
    if ($OnWindows) {
        $required = @('authserver.exe', 'worldserver.exe', 'libmysql.dll', 'configs\authserver.conf', 'configs\worldserver.conf')
    } else {
        $required = @('bin/authserver', 'bin/worldserver', 'configs/authserver.conf', 'configs/worldserver.conf')
    }
    foreach ($file in $required) { if (-not (Test-Path (Join-Path $Paths.Server $file))) { throw (Tr 'Check failed: Server\{0} is missing.' $file) } }
    foreach ($tool in @('map_extractor|mapextractor', 'vmap4_extractor|vmap4extractor', 'vmap4_assembler|vmap4assembler', 'mmaps_generator')) {
        if (-not ($tool.Split('|') | Where-Object { Test-Path (Join-Path $Paths.ServerBin (Exe $_)) })) { throw (Tr 'Check failed: Server\{0} is missing.' (Exe $tool.Split('|')[0])) }
    }
    if (-not (Get-ChildItem $Paths.Configs -Recurse -Filter 'playerbots.conf')) { throw (Tr 'Check failed: playerbots.conf is missing; the Playerbots module was not built.') }
    Write-Log 'All checks passed.'
}

# =============================================================================
#  Modules (added through AFK Realm, with a record of their database changes)
# =============================================================================
# A module's SQL files are not left to dbimport. AFK Realm applies them itself, copies
# the tables they name beforehand and keeps the differences in the schema afk_modules
# (see module-journal.sql), so removing the module can undo them. The files are entered
# into the core's `updates` tables with the core's own hash, so neither dbimport nor the
# worldserver applies them a second time.

function Install-ModuleJournal([string]$Root) {
    if (-not (Test-Path $JournalSql)) { throw (Tr 'module-journal.sql is missing next to the engine script.') }
    Invoke-Stream (Get-MySqlTool 'mysql.exe') @("--defaults-extra-file=$Root", '--default-character-set=utf8mb4') -InFile $JournalSql
}

function Test-ModuleJournal([string]$Root) {
    return ([int](Get-SqlValue $Root "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'afk_modules' AND table_name = 'modules';")) -gt 0
}

# Modules installed through AFK Realm: name, repo, branch, revision, status.
function Get-ManagedModules([string]$Root) {
    if (-not (Test-ModuleJournal $Root)) { return @() }
    $rows = @(Invoke-Sql $Root 'SELECT name, repo, branch, revision, status FROM afk_modules.modules ORDER BY name;')
    return @($rows | Where-Object { $_ } | ForEach-Object {
        $f = "$_".Split("`t")
        [pscustomobject]@{ Name = $f[0]; Repo = $f[1]; Branch = $f[2]; Revision = $f[3]; Status = $f[4]; Folder = (Join-Path $Paths.Modules $f[0]) }
    })
}

function ConvertTo-SqlString([string]$Text) { return "'" + $Text.Replace('\', '\\').Replace("'", "''") + "'" }

# The database a module SQL folder belongs to, matched by folder name like the core does.
function Get-ModuleSqlDatabase([string]$FolderName) {
    $n = $FolderName.ToLowerInvariant()
    if ($n.Contains('playerbot')) { return $null }
    if ($n.Contains('world')) { return 'acore_world' }
    if ($n.Contains('characters')) { return 'acore_characters' }
    if ($n.Contains('auth')) { return 'acore_auth' }
    return $null
}

# All SQL files of a module per database, in the order the core applies them (by file name).
function Get-ModuleSqlFiles([string]$Folder) {
    $result = @()
    $sql = [IO.Path]::Combine($Folder, 'data', 'sql')
    if (-not (Test-Path $sql)) { return $result }
    foreach ($dir in @(Get-ChildItem $sql -Directory)) {
        $db = Get-ModuleSqlDatabase $dir.Name
        if (-not $db) { continue }
        foreach ($file in @(Get-ChildItem $dir.FullName -Recurse -File -Filter '*.sql')) {
            $result += [pscustomobject]@{ Db = $db; Name = $file.Name; Path = $file.FullName }
        }
    }
    # The core sorts by file name, byte by byte.
    if ($result.Count -lt 2) { return @($result) }
    $byKey = @{}
    foreach ($r in $result) { $byKey[$r.Db + [char]1 + $r.Path] = $r }
    [string[]]$keys = @($result | ForEach-Object { $_.Db + [char]1 + $_.Name + [char]1 + $_.Path })
    [Array]::Sort($keys, [StringComparer]::Ordinal)
    return @($keys | ForEach-Object { $f = $_.Split([char]1); $byKey[$f[0] + [char]1 + $f[2]] })
}

# SHA1 like the core computes it: the file is read in text mode, so on Windows CRLF
# becomes LF and a Ctrl+Z ends the text.
function Get-UpdateHash([string]$File) {
    # Latin-1 maps every byte to one character and back, so the bytes stay exactly as they are.
    $latin1 = [Text.Encoding]::GetEncoding(28591)
    $text = $latin1.GetString([IO.File]::ReadAllBytes($File))
    $end = $text.IndexOf([char]0x1A)
    if ($end -ge 0) { $text = $text.Substring(0, $end) }
    $sha = [Security.Cryptography.SHA1]::Create()
    try { return [BitConverter]::ToString($sha.ComputeHash($latin1.GetBytes($text.Replace("`r`n", "`n")))).Replace('-', '') } finally { $sha.Dispose() }
}

# Table names an SQL text writes to (INSERT, REPLACE, UPDATE, DELETE, CREATE/ALTER/DROP/
# TRUNCATE/RENAME TABLE). Tables it changes some other way are found afterwards by their
# update time and reported as not undoable.
function Get-SqlTables([string]$Text, [string]$DefaultDb) {
    # Strings, comments and quoted names in one pass, so a '#' or '--' inside a string does not count as a comment.
    $token = '''(?:[^''\\]|\\.|'''')*''|"(?:[^"\\]|\\.|"")*"|`[^`]*`|/\*(?!!)[\s\S]*?\*/|(?:--[ \t]|#)[^\n]*'
    $t = [regex]::Replace($Text, $token, [Text.RegularExpressions.MatchEvaluator]{ param($m)
        $v = $m.Value
        if ($v.StartsWith('`')) { return $v }
        if ($v.StartsWith("'") -or $v.StartsWith('"')) { return "''" }
        return ' ' })
    $name = '(?:`?(\w+)`?\s*\.\s*)?`?([\w$]+)`?'
    $patterns = @(
        "\b(?:INSERT|REPLACE)\s+(?:(?:LOW_PRIORITY|DELAYED|HIGH_PRIORITY|IGNORE)\s+)*(?:INTO\s+)?$name",
        "\bUPDATE\s+(?:(?:LOW_PRIORITY|IGNORE)\s+)*$name",
        "\bDELETE\s+(?:(?:LOW_PRIORITY|QUICK|IGNORE)\s+)*(?:\w+\s+)?FROM\s+$name",
        "\b(?:CREATE|ALTER|DROP|TRUNCATE)\s+TABLE\s+(?:IF\s+(?:NOT\s+)?EXISTS\s+)?$name",
        "\bTRUNCATE\s+(?!TABLE\b)$name",
        "\bRENAME\s+TABLE\s+$name",
        "\bTO\s+$name",
        "\bJOIN\s+$name"
    )
    $found = @{}
    foreach ($p in $patterns) {
        foreach ($m in [regex]::Matches($t, $p, 'IgnoreCase')) {
            $db = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $DefaultDb }
            $tbl = $m.Groups[2].Value
            if ($db -notin 'acore_auth', 'acore_characters', 'acore_world', 'acore_playerbots') { continue }
            if ($tbl -match '^(SELECT|SET|VALUES|WHERE|LIKE)$') { continue }
            $found["$db.$tbl".ToLowerInvariant()] = [pscustomobject]@{ Db = $db; Table = $tbl }
        }
    }
    return @($found.Values)
}

# Applies the module's SQL files that are new or changed since they were last applied,
# with a record of every change. Returns nothing; throws when a file fails (the changes up
# to that point are recorded, so removing the module still undoes them).
function Invoke-ModuleSql([string]$Root, $Module) {
    $files = @(Get-ModuleSqlFiles $Module.Folder)
    foreach ($group in @($files | Group-Object Db)) {
        $db = $group.Name
        $applied = @{}
        foreach ($row in @(Invoke-Sql $Root "SELECT name, hash FROM ``$db``.updates;")) {
            if (-not $row) { continue }
            $f = "$row".Split("`t"); $applied[$f[0]] = if ($f.Count -gt 1) { $f[1] } else { '' }
        }
        $pending = @($group.Group | ForEach-Object {
            $hash = Get-UpdateHash $_.Path
            if (-not $applied.ContainsKey($_.Name) -or ($applied[$_.Name] -and $applied[$_.Name] -ne $hash)) {
                [pscustomobject]@{ Name = $_.Name; Path = $_.Path; Hash = $hash }
            }
        })
        if ($pending.Count -eq 0) { continue }

        Write-Log ('{0}: applying {1} database file(s) to {2} and recording the changes ...' -f $Module.Name, $pending.Count, $db)
        $tables = @{}
        foreach ($p in $pending) {
            foreach ($t in @(Get-SqlTables ([IO.File]::ReadAllText($p.Path)) $db)) { $tables["$($t.Db).$($t.Table)".ToLowerInvariant()] = $t }
        }
        $sql = New-Object Text.StringBuilder
        [void]$sql.AppendLine('DELETE FROM afk_modules.watch;')
        [void]$sql.AppendLine(('INSERT INTO afk_modules.batches (module, db, created, files) VALUES ({0}, {1}, NOW(), {2});' -f
            (ConvertTo-SqlString $Module.Name), (ConvertTo-SqlString $db), (ConvertTo-SqlString ((@($pending | ForEach-Object { $_.Name.Replace(',', '') })) -join ','))))
        [void]$sql.AppendLine('SET @afk_batch = LAST_INSERT_ID();')
        foreach ($t in $tables.Values) {
            [void]$sql.AppendLine(('INSERT IGNORE INTO afk_modules.watch (db, tbl) VALUES ({0}, {1});' -f (ConvertTo-SqlString $t.Db), (ConvertTo-SqlString $t.Table)))
        }
        [void]$sql.AppendLine('CALL afk_modules.afk_begin(@afk_batch);')
        [void]$sql.AppendLine('SELECT @afk_batch;')
        $batch = [int](@(Invoke-Sql $Root $sql.ToString()) | Where-Object { $_ } | Select-Object -Last 1)

        $failure = $null
        foreach ($p in $pending) {
            Write-Log "  $($p.Name)"
            $watch = [Diagnostics.Stopwatch]::StartNew()
            try {
                Invoke-Stream (Get-MySqlTool 'mysql.exe') @("--defaults-extra-file=$Root", '--default-character-set=utf8', '--max-allowed-packet=1GB', $db) -InFile $p.Path
            } catch { $failure = "$($p.Name): $($_.Exception.Message)"; break }
            [void](Invoke-Sql $Root ('REPLACE INTO `{0}`.updates (name, hash, state, speed) VALUES ({1}, {2}, ''MODULE'', {3});' -f $db, (ConvertTo-SqlString $p.Name), (ConvertTo-SqlString $p.Hash), [int]$watch.ElapsedMilliseconds))
        }
        [void](Invoke-Sql $Root "CALL afk_modules.afk_finish($batch);")
        $summary = @(Invoke-Sql $Root "SELECT kind, COUNT(*), SUM(old_rows), SUM(new_rows) FROM afk_modules.entries WHERE batch = $batch GROUP BY kind;")
        foreach ($line in $summary | Where-Object { $_ }) {
            $f = "$line".Split("`t")
            switch ($f[0]) {
                'rows'      { Write-Log ('  recorded: {0} table(s), {1} row(s) added or changed, {2} row(s) replaced or removed' -f $f[1], $f[3], $f[2]) }
                'created'   { Write-Log "  recorded: $($f[1]) new table(s)" }
                'dropped'   { Write-Log "  recorded: $($f[1]) deleted table(s) (kept as a copy)" }
                'altered'   { Send-Event 'NOTE' (Tr '{0} changed the structure of {1} existing table(s). Removing the module cannot undo that; use a backup if needed.' $Module.Name $f[1]); Write-Log "  $($f[1]) table structure change(s) - not undoable" Yellow }
                'untracked' { Send-Event 'NOTE' (Tr '{0} changed {1} table(s) in a way that could not be recorded. Removing the module cannot undo that; use a backup if needed.' $Module.Name $f[1]); Write-Log "  $($f[1]) unrecorded table change(s) - not undoable" Yellow }
            }
        }
        if ($failure) {
            [void](Invoke-Sql $Root ('UPDATE afk_modules.modules SET status = ''sql-failed'', note = {0} WHERE name = {1};' -f (ConvertTo-SqlString $failure), (ConvertTo-SqlString $Module.Name)))
            throw (Tr 'A database file of the module {0} failed ({1}). The changes made so far were recorded, so removing the module undoes them.' $Module.Name $failure)
        }
    }
    [void](Invoke-Sql $Root ('UPDATE afk_modules.modules SET status = ''ok'', note = NULL WHERE name = {0} AND status = ''sql-failed'';' -f (ConvertTo-SqlString $Module.Name)))
}

# A record that was interrupted (cancelled, PC switched off) is completed from the copies
# that are still there, so the changes made until then can be undone later.
function Repair-ModuleJournal([string]$Root) {
    foreach ($row in @(Invoke-Sql $Root 'SELECT id, module FROM afk_modules.batches WHERE done = 0 ORDER BY id;')) {
        if (-not $row) { continue }
        $f = "$row".Split("`t")
        $watched = [int](Get-SqlValue $Root 'SELECT COUNT(*) FROM afk_modules.watch;')
        if ($watched -gt 0) {
            Write-Log "$($f[1]): completing the record of a database step that was interrupted ..." Yellow
            [void](Invoke-Sql $Root "CALL afk_modules.afk_finish($([int]$f[0]));")
        } else {
            [void](Invoke-Sql $Root "UPDATE afk_modules.batches SET done = 1 WHERE id = $([int]$f[0]);")
        }
        [void](Invoke-Sql $Root ('UPDATE afk_modules.modules SET status = ''sql-failed'', note = ''A database step was interrupted.'' WHERE name = {0};' -f (ConvertTo-SqlString $f[1])))
    }
    # Copies left behind by an interrupted record.
    foreach ($copy in @(Invoke-Sql $Root "SELECT table_name FROM information_schema.tables WHERE table_schema = 'afk_modules' AND table_name REGEXP '^c[0-9]+_[0-9]+$';")) {
        if ($copy) { [void](Invoke-Sql $Root "DROP TABLE IF EXISTS afk_modules.``$copy``;") }
    }
}

# A module that writes rows at run time (which the record cannot see) brings SQL that takes them back:
# data/sql/remove/<db-world|db-characters|db-auth>/*.sql, run when the module is removed, before its
# recorded changes are undone.
function Invoke-ModuleRemoveSql([string]$Root, [string]$Name, [string]$Folder) {
    $dir = [IO.Path]::Combine($Folder, 'data', 'sql', 'remove')
    if (-not (Test-Path $dir)) { return }
    $files = @(foreach ($d in @(Get-ChildItem $dir -Directory)) {
        $db = Get-ModuleSqlDatabase $d.Name
        if ($db) { Get-ChildItem $d.FullName -File -Filter '*.sql' | Sort-Object Name | ForEach-Object { [pscustomobject]@{ Db = $db; Name = $_.Name; Path = $_.FullName } } }
    })
    foreach ($f in $files) {
        Write-Log "$($Name): taking back what it wrote while running ($($f.Name)) ..."
        try { Invoke-Stream (Get-MySqlTool 'mysql.exe') @("--defaults-extra-file=$Root", '--default-character-set=utf8', '--max-allowed-packet=1GB', $f.Db) -InFile $f.Path }
        catch { Send-Event 'NOTE' (Tr '{0}: {1} could not be run: {2}' $Name $f.Name $_.Exception.Message) }
    }
}

# Undoes the recorded database changes of a module and removes it from the registry.
function Undo-ModuleSql([string]$Root, [string]$Name) {
    Write-Log "$($Name): undoing its database changes ..."
    $kept = 0; $manual = New-Object Collections.Generic.List[string]
    foreach ($line in @(Invoke-Sql $Root ("CALL afk_modules.afk_undo({0});" -f (ConvertTo-SqlString $Name)))) {
        $f = "$line".Split("`t")
        if ($f.Count -lt 4 -or $f[0] -ne 'REPORT') { continue }
        Write-Log ('  {0}: {1}' -f $f[2], $f[3])
        if ($f[1] -eq 'kept') { $kept++ }
        if ($f[1] -eq 'manual' -or $f[1] -eq 'skipped') { $manual.Add($f[2]) }
    }
    if ($kept -gt 0) { Send-Event 'NOTE' (Tr '{0}: some rows were changed again after the module was installed (for example by a server update) and were left as they are. Details are in the log.' $Name) }
    if ($manual.Count -gt 0) { Send-Event 'NOTE' (Tr '{0}: these tables could not be put back automatically: {1}. A backup from before the module was installed restores them.' $Name (($manual | Select-Object -Unique) -join ', ')) }
    Send-Event 'NOTE' (Tr '{0} was removed and its database changes were undone.' $Name)
}

# The list the GUI reads: name|repo|branch|revision|status|installed|created tables|not undoable tables
function Save-ModuleList([string]$Root) {
    $lines = @()
    if (Test-ModuleJournal $Root) {
        $sql = "SELECT m.name, m.repo, m.branch, m.revision, m.status, IFNULL(DATE_FORMAT(m.installed, '%Y-%m-%d'), ''), " +
               "IFNULL((SELECT GROUP_CONCAT(DISTINCT CONCAT(e.db, '.', e.tbl) SEPARATOR ',') FROM afk_modules.entries e JOIN afk_modules.batches b ON b.id = e.batch WHERE b.module = m.name AND e.kind = 'created'), ''), " +
               "IFNULL((SELECT GROUP_CONCAT(DISTINCT CONCAT(e.db, '.', e.tbl) SEPARATOR ',') FROM afk_modules.entries e JOIN afk_modules.batches b ON b.id = e.batch WHERE b.module = m.name AND e.kind IN ('altered', 'untracked')), '') " +
               "FROM afk_modules.modules m ORDER BY m.name;"
        $lines = @(Invoke-Sql $Root ('SET SESSION group_concat_max_len = 1000000; ' + $sql) | Where-Object { $_ } | ForEach-Object { "$_".Replace("`t", '|') })
    }
    [IO.File]::WriteAllLines($Paths.ModuleList, [string[]]$lines, (New-Object Text.UTF8Encoding($false)))
}

function Get-ModuleName([string]$Url) {
    $name = ($Url.Trim().TrimEnd('/') -split '[/:]')[-1]
    if ($name.EndsWith('.git')) { $name = $name.Substring(0, $name.Length - 4) }
    if ($name -notmatch '^[\w.\-]+$' -or $name -in '.', '..') { throw (Tr 'This is not a valid module address: {0}' $Url) }
    return $name
}

# AzerothCore calls a module's loader by its folder name: modules\mod-foo-bar must have Addmod_foo_barScripts(). Some
# repositories are named differently from their loader (ilusixn-dev-menu has Addmod_ilusixn_devmenuScripts), and the
# build then fails at link time. The folder name the loader asks for, or '' when it fits or cannot be told.
function Get-ModuleLoaderName([string]$Folder, [string]$Name) {
    $found = @{}
    foreach ($file in @(Get-ChildItem $Folder -Recurse -File -Filter '*.cpp' -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' })) {
        foreach ($m in [regex]::Matches([IO.File]::ReadAllText($file.FullName), '\bvoid\s+Add(mod_\w+)Scripts\s*\(\s*\)\s*\{')) { $found[$m.Groups[1].Value] = $true }
    }
    $wanted = $Name.Replace('-', '_')
    if ($found.Count -ne 1 -or $found.ContainsKey($wanted)) { return '' }
    return (@($found.Keys)[0]).Replace('_', '-')
}

# Downloads new modules and sets removed ones aside. Returns what to undo if the build fails.
function Edit-ModuleFolders([string]$Git, [string[]]$Add, [string[]]$Remove) {
    $state = @{ Added = New-Object Collections.Generic.List[string]; Removed = New-Object Collections.Generic.List[object]; Urls = @{} }
    New-Item -ItemType Directory -Force -Path $Paths.Modules | Out-Null
    try {
    foreach ($name in $Remove) {
        if ($name -notmatch '^[\w.\-]+$' -or ($Project.Playerbots.Separate -and $name -eq $Project.Playerbots.Folder) -or ($Project.DungeonClear.Separate -and $name -eq $Project.DungeonClear.Folder)) { throw (Tr 'The module {0} cannot be removed.' $name) }
        $folder = Join-Path $Paths.Modules $name
        if (-not (Test-Path $folder)) { Write-Log "$($name): the folder is already gone."; $state.Removed.Add(@{ Name = $name; Folder = $folder; Aside = $null }); continue }
        if (Get-ProgramOutput $Git @('-C', $Paths.Source, 'ls-files', "modules/$name")) { throw $(if ($IsCoa) { Tr '{0} is part of the CoA core and cannot be removed.' $name } else { Tr '{0} is part of the core and cannot be removed.' $name }) }
        New-Item -ItemType Directory -Force -Path $Paths.ModuleTrash | Out-Null
        $aside = Join-Path $Paths.ModuleTrash ("{0}-{1:yyyyMMddHHmmss}" -f $name, (Get-Date))
        Move-Item $folder $aside
        $state.Removed.Add(@{ Name = $name; Folder = $folder; Aside = $aside })
        Write-Log "Removed the module folder $name (kept aside until the build has finished)."
    }
    foreach ($url in $Add) {
        $name = Get-ModuleName $url
        $folder = Join-Path $Paths.Modules $name
        if (Test-Path $folder) {
            # Left from an earlier attempt that stopped after downloading ("Try again").
            $origin = Get-ProgramOutput $Git @('-C', $folder, 'remote', 'get-url', 'origin')
            if (-not $origin -or ($origin.TrimEnd('/') -replace '\.git$', '') -ne ($url.Trim().TrimEnd('/') -replace '\.git$', '')) { throw (Tr 'A module named {0} is already installed.' $name) }
            Write-Log "$($name): already downloaded, using it."
            $state.Added.Add($folder)
        } else {
            $state.Added.Add($folder)
            [void](Invoke-Program $Git @('clone', '--recurse-submodules', $url.Trim(), $folder))
            $loaderName = Get-ModuleLoaderName $folder $name
            if ($loaderName) {
                $renamed = Join-Path $Paths.Modules $loaderName
                $state.Added.Remove($folder) | Out-Null
                if (Test-Path $renamed) {
                    $origin = Get-ProgramOutput $Git @('-C', $renamed, 'remote', 'get-url', 'origin')
                    Remove-Item $folder -Recurse -Force
                    if (-not $origin -or ($origin.TrimEnd('/') -replace '\.git$', '') -ne ($url.Trim().TrimEnd('/') -replace '\.git$', '')) { throw (Tr 'A module named {0} is already installed.' $loaderName) }
                    Write-Log "$($loaderName): already downloaded, using it."
                } else {
                    Move-Item $folder $renamed
                    Write-Log "$($name): its loader needs the folder name $loaderName; the module is in modules\$loaderName." Cyan
                }
                $name = $loaderName; $folder = $renamed
                $state.Added.Add($folder)
            }
        }
        $hasCode = @(Get-ChildItem $folder -Recurse -File -Include '*.cpp', '*.h' -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' }).Count -gt 0
        $hasSql = Test-Path ([IO.Path]::Combine($folder, 'data', 'sql'))
        if (-not $hasCode -and -not $hasSql) { throw (Tr '{0} does not look like an AzerothCore module (no source code and no SQL files).' $name) }
        $state.Urls[$folder] = $url.Trim()
    }
    } catch { Undo-ModuleFolders $state; throw }
    return $state
}

# After a successful build: undoes the database changes of removed modules and registers
# the new ones (their SQL files are applied by Update-Databases right after).
function Complete-ModuleChange([string]$Password, $State) {
    $root = New-ClientOptions 'root' $Password
    try {
        Install-ModuleJournal $root
        $managed = @(Get-ManagedModules $root | ForEach-Object { $_.Name })
        foreach ($r in $State.Removed) {
            # What it changed while the server ran goes back first (its folder is set aside, so this forgets it as well).
            $manifest = if ($r.Aside) { Join-Path $r.Aside $ModuleManifestName } else { $null }
            if ($manifest -and (Test-Path $manifest)) {
                try { Save-ModuleLedgers $root $r.Name ([IO.File]::ReadAllText($manifest) | ConvertFrom-Json) } catch { Write-Log "$($r.Name): $ModuleManifestName could not be read ($($_.Exception.Message))." Yellow }
            }
        }
        Restore-ModuleLedgers $root
        foreach ($r in $State.Removed) {
            if ($r.Aside) { Invoke-ModuleRemoveSql $root $r.Name $r.Aside }
            if ($managed -contains $r.Name) { Undo-ModuleSql $root $r.Name }
            else { Send-Event 'NOTE' (Tr '{0} was removed. It was not installed through AFK Realm, so its database changes (if any) stay in place.' $r.Name) }
            if ($r.Aside) { Remove-ModuleConfigs $r.Aside }
        }
        foreach ($folder in $State.Added) {
            $name = Split-Path $folder -Leaf
            $branch = Get-ProgramOutput $script:GitExe @('-C', $folder, 'rev-parse', '--abbrev-ref', 'HEAD')
            $revision = Get-ProgramOutput $script:GitExe @('-C', $folder, 'rev-parse', 'HEAD')
            [void](Invoke-Sql $root ('REPLACE INTO afk_modules.modules (name, repo, branch, revision, installed, status) VALUES ({0}, {1}, {2}, {3}, NOW(), ''ok'');' -f
                (ConvertTo-SqlString $name), (ConvertTo-SqlString $State.Urls[$folder]), (ConvertTo-SqlString "$branch"), (ConvertTo-SqlString "$revision")))
            $hasConf = @(Get-ChildItem (Join-Path $folder 'conf') -Filter '*.conf.dist' -ErrorAction SilentlyContinue).Count -gt 0
            Send-Event 'NOTE' $(if ($hasConf) { Tr '{0} was installed. Its options are in the server settings.' $name } else { Tr '{0} was installed.' $name })
        }
        Save-ModuleList $root
    } finally { Remove-Item $root -Force -ErrorAction SilentlyContinue }
}

function Undo-ModuleFolders($State) {
    foreach ($folder in $State.Added) { Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue }
    foreach ($r in $State.Removed) { if ($r.Aside -and -not (Test-Path $r.Folder) -and (Test-Path $r.Aside)) { Move-Item $r.Aside $r.Folder } }
}

# Config files of a removed module, so the settings window no longer shows them.
function Remove-ModuleConfigs([string]$ModuleFolder) {
    foreach ($dist in @(Get-ChildItem (Join-Path $ModuleFolder 'conf') -Filter '*.conf.dist' -ErrorAction SilentlyContinue)) {
        foreach ($file in @(Get-ChildItem $Paths.Configs -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq $dist.Name -or $_.Name -eq ($dist.Name -replace '\.dist$', '') })) {
            Remove-Item $file.FullName -Force -ErrorAction SilentlyContinue
        }
    }
}

# After a restore, the module folders follow the restored registry: modules installed after
# the backup are taken out, modules that existed then come back at their old version.
function Sync-ModuleFolders([string]$Git, [string]$Root, [string[]]$Before) {
    $now = @(Get-ManagedModules $Root)
    foreach ($name in $Before) {
        if ($now | Where-Object { $_.Name -eq $name }) { continue }
        $folder = Join-Path $Paths.Modules $name
        if (Test-Path $folder) {
            Remove-ModuleConfigs $folder
            Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue
            Write-Log "Removed the module $name (installed after this backup)."
        }
    }
    foreach ($m in $now) {
        if (-not (Test-Path (Join-Path $m.Folder '.git'))) {
            Remove-Item $m.Folder -Recurse -Force -ErrorAction SilentlyContinue
            if ((Invoke-Program $Git @('clone', '--recurse-submodules', $m.Repo, $m.Folder) -AllowFailure) -ne 0) { Write-Log "Could not download the module $($m.Name) again." Yellow; continue }
        }
        if ($m.Revision -match '^[0-9a-f]{40}$') {
            if ((Invoke-Program $Git @('-C', $m.Folder, 'checkout', '--force', $m.Revision) -AllowFailure) -ne 0) {
                [void](Invoke-Program $Git @('-C', $m.Folder, 'fetch', '--no-tags', 'origin') -AllowFailure)
                [void](Invoke-Program $Git @('-C', $m.Folder, 'checkout', '--force', $m.Revision) -AllowFailure)
            }
            if ($m.Branch -and $m.Branch -ne 'HEAD') { [void](Invoke-Program $Git @('-C', $m.Folder, 'checkout', '-B', $m.Branch, $m.Revision) -AllowFailure); [void](Invoke-Program $Git @('-C', $m.Folder, 'branch', '--set-upstream-to', "origin/$($m.Branch)") -AllowFailure) }
        }
    }
}

# =============================================================================
#  What a module brings along for the core, Playerbots and other config files
# =============================================================================
# A module can carry a file afk-realm.json. It names patches for the CoA core or for
# Playerbots - the two source trees AFK Realm downloads itself and resets with every
# update - and settings the module needs in other config files:
#
#   { "patches":  [ { "name": "...", "target": "mod-playerbots" | "core", "file": "patches/x.patch", "why": "..." } ],
#     (optional per patch: "notNeededWhen": "path/in/target|text" - left out quietly once the target contains the text)
#     "settings": [ { "file": "playerbots.conf", "key": "...", "value": "...", "why": "..." } ] }
#
# Patches are applied to the fresh source before every build. One that no longer fits
# (the code it changes has changed) or is no longer needed (the change is in the source
# already) is left out, and the server is built without it.
$ModuleManifestName = 'afk-realm.json'

function Get-ModuleManifests {
    foreach ($dir in @(Get-ChildItem $Paths.Modules -Directory -ErrorAction SilentlyContinue)) {
        $file = Join-Path $dir.FullName $ModuleManifestName
        if (-not (Test-Path $file)) { continue }
        try { $data = [IO.File]::ReadAllText($file) | ConvertFrom-Json }
        catch { Write-Log "$($dir.Name): $ModuleManifestName could not be read ($($_.Exception.Message)); ignored." Yellow; continue }
        if ($data) { @{ Name = $dir.Name; Folder = $dir.FullName; Data = $data } }
    }
}

# A property of a manifest entry as text, or '' when it is not there.
function Get-ManifestText($Entry, [string]$Name) {
    if ($null -eq $Entry) { return '' }
    $property = $Entry.PSObject.Properties[$Name]
    # One line only: these texts go into the log, and the window reads the log line by line.
    if ($property -and $null -ne $property.Value) { return ("$($property.Value)" -replace '[\r\n]+', ' ').Trim() }
    return ''
}
function Get-ManifestList($Data, [string]$Name) {
    $property = $Data.PSObject.Properties[$Name]
    if ($property -and $property.Value) { return ,@($property.Value | Where-Object { $_ -is [psobject] }) }
    return ,@()
}

# A module that changes rows of the world database while the server runs (World Journey: the levels of creatures,
# quests and items) keeps their originals in tables of its own and names them in its manifest:
#
#   "ledgers": [ { "backup": "journey_item", "source": "item_template" }, ... ]
#
# A backup table has the keys of its source and, per column it changes, orig_<column> and applied_<column>. Before the
# database updates the originals go back - only where a value is still the one the module gave it - so the updates of
# the core see the stock rows they were written for. The module takes its changes up again at the next start.
#
# The ledgers are remembered in afk_modules.ledgers. A module whose folder is gone - removed through AFK Realm, or by
# hand - has its originals put back for good from there, and is then forgotten.
function Save-ModuleLedgers([string]$Root, [string]$Name, $Data) {
    $sql = 'DELETE FROM afk_modules.ledgers WHERE module = {0};' -f (ConvertTo-SqlString $Name)
    foreach ($ledger in (Get-ManifestList $Data 'ledgers')) {
        $backup = Get-ManifestText $ledger 'backup'; $source = Get-ManifestText $ledger 'source'
        if ($backup -notmatch '^\w+$' -or $source -notmatch '^\w+$') { continue }
        $sql += ' REPLACE INTO afk_modules.ledgers (module, backup, source) VALUES ({0}, {1}, {2});' -f (ConvertTo-SqlString $Name), (ConvertTo-SqlString $backup), (ConvertTo-SqlString $source)
    }
    [void](Invoke-Sql $Root $sql)
}

# Puts the originals of one backup table back into its source. $true when it did.
function Restore-Ledger([string]$Root, [string]$Backup, [string]$Source) {
    if ($Backup -notmatch '^\w+$' -or $Source -notmatch '^\w+$') { return $false }
    $columns = @(Invoke-Sql $Root ("SELECT COLUMN_NAME, COLUMN_KEY FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'acore_world' AND TABLE_NAME = '{0}';" -f $Backup) |
        Where-Object { $_ } | ForEach-Object { $f = "$_".Split("`t"); [pscustomobject]@{ Name = $f[0]; Key = $(if ($f.Count -gt 1) { $f[1] } else { '' }) } })
    if ($columns.Count -eq 0) { return $false }                                     # the module has not run yet
    $own = @(Invoke-Sql $Root ("SELECT COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = 'acore_world' AND TABLE_NAME = '{0}';" -f $Source) | Where-Object { $_ })
    $names = @($columns | ForEach-Object { $_.Name })
    $keys = @($columns | Where-Object { $_.Key -eq 'PRI' } | ForEach-Object { $_.Name })
    $changed = @($names | Where-Object { $_ -like 'orig_*' } | ForEach-Object { $_.Substring(5) } | Where-Object { ($names -contains ('applied_' + $_)) -and ($own -contains $_) })
    if ($keys.Count -eq 0 -or $changed.Count -eq 0 -or @($keys | Where-Object { $own -notcontains $_ }).Count -gt 0) { return $false }
    $join = ($keys | ForEach-Object { 's.`{0}` = b.`{0}`' -f $_ }) -join ' AND '
    $set = ($changed | ForEach-Object { 's.`{0}` = IF(s.`{0}` <=> b.`applied_{0}`, b.`orig_{0}`, s.`{0}`)' -f $_ }) -join ', '
    [void](Invoke-Sql $Root ('UPDATE acore_world.`{0}` s JOIN acore_world.`{1}` b ON {2} SET {3};' -f $Source, $Backup, $join, $set))
    return $true
}

function Restore-ModuleLedgers([string]$Root) {
    foreach ($m in @(Get-ModuleManifests)) { Save-ModuleLedgers $Root $m.Name $m.Data }
    $rows = @(Invoke-Sql $Root 'SELECT module, backup, source FROM afk_modules.ledgers ORDER BY module, backup;' | Where-Object { $_ } | ForEach-Object {
        $f = "$_".Split("`t"); [pscustomobject]@{ Module = $f[0]; Backup = $f[1]; Source = $f[2] } })
    foreach ($group in @($rows | Group-Object Module)) {
        $restored = 0
        foreach ($ledger in $group.Group) { if (Restore-Ledger $Root $ledger.Backup $ledger.Source) { $restored++ } }
        if (Test-Path (Join-Path $Paths.Modules $group.Name)) {
            if ($restored -gt 0) { Write-Log (Tr '{0}: its changes to the world database are put back for the database updates; it takes them up again at the next start.' $group.Name) }
        } else {
            if ($restored -gt 0) { Write-Log (Tr '{0} is no longer installed: its changes to the world database were put back.' $group.Name) }
            [void](Invoke-Sql $Root ('DELETE FROM afk_modules.ledgers WHERE module = {0};' -f (ConvertTo-SqlString $group.Name)))
        }
    }
}

# Fixes for modules of other authors that broke on the CoA core (patches-modules\<module>--<what>.patch, e.g.
# mod-aoe-loot after an upstream change for stock AzerothCore). The module folder is reset before each update and
# each build, so its own updates still come in; a fix that no longer fits or is upstream already is left out.
function Get-ModuleFixes {
    $folder = Join-Path $PSScriptRoot 'patches-modules'
    if (-not $IsCoa -or -not (Test-Path -LiteralPath $folder)) { return @() }
    foreach ($f in @(Get-ChildItem -LiteralPath $folder -Filter '*--*.patch' | Sort-Object Name)) {
        $name = $f.Name.Substring(0, $f.Name.IndexOf('--'))
        $dir = Join-Path $Paths.Modules $name
        if (Test-Path (Join-Path $dir '.git')) { [pscustomobject]@{ Module = $name; Folder = $dir; File = $f.FullName } }
    }
}
function Reset-ModuleFixes([string]$Git) {
    foreach ($dir in @(Get-ModuleFixes | Select-Object -ExpandProperty Folder -Unique)) {
        [void](Invoke-Program $Git @('-C', $dir, 'reset', '--hard', '--quiet', 'HEAD') -AllowFailure)
    }
}
function Invoke-ModuleFixes([string]$Git) {
    foreach ($fix in @(Get-ModuleFixes)) {
        $label = 'AFK Realm: ' + [IO.Path]::GetFileName($fix.File)
        $tempPatch = Join-Path ([IO.Path]::GetTempPath()) ('afk-module-fix-' + [guid]::NewGuid().ToString('N') + '.patch')
        try {
            $text = [IO.File]::ReadAllText($fix.File).Replace("`r`n", "`n")
            [IO.File]::WriteAllText($tempPatch, $text, (New-Object Text.UTF8Encoding($false)))
            $apply = @('-C', $fix.Folder, 'apply', '--ignore-whitespace', '--whitespace=nowarn')
            if ((Invoke-Program $Git ($apply + @('--check', $tempPatch)) -AllowFailure) -eq 0 -and (Invoke-Program $Git ($apply + @($tempPatch)) -AllowFailure) -eq 0) {
                Write-Log "$label - applied to $($fix.Module) so it builds on the CoA core." Green
            } elseif ((Invoke-Program $Git ($apply + @('--reverse', '--check', '--quiet', $tempPatch)) -AllowFailure) -eq 0) {
                Write-Log "$label - $($fix.Module) does this itself now, not needed any more."
            } else {
                Write-Log "$label - $($fix.Module) has changed, the fix does not fit any more; built as it is." Yellow
            }
        } finally { Remove-Item $tempPatch -Force -ErrorAction SilentlyContinue }
    }
}

function Get-PatchTarget([string]$Target) {
    switch ($Target) {
        'core' { return $Paths.Source }
        'mod-playerbots' { return $Paths.Playerbots }
        default { return $null }
    }
}

# =============================================================================
#  The EsteriaWoW game client (wowdecomp)
# =============================================================================
# EsteriaWoW's realm needs its own client program, WowClient64.exe, built from wowdecomp. With every update the
# engine builds it next to the server (Dependencies\ClientSource -> Dependencies\ClientBuild) and leaves the result in
# Dependencies\ClientExe; AFK Realm puts it into the owner's game and into the players' client pack. A client that
# does not build never stops the server's update.
function Get-ClientPatchFolder { return (Join-Path $PSScriptRoot 'patches-wowdecomp') }
function Get-ClientStamp {
    $parts = @([string]$Project.Client.Revision)
    $folder = Get-ClientPatchFolder
    if (Test-Path -LiteralPath $folder) {
        foreach ($file in @(Get-ChildItem -LiteralPath $folder -Filter '*.patch' | Sort-Object Name)) {
            $parts += '{0}:{1}' -f $file.Name, (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        }
    }
    return ($parts -join '|')
}
function Test-ClientCurrent {
    if ($ServerKind -ne 'esteria' -or -not $OnWindows) { return $true }
    $stamp = Join-Path $Paths.Deps 'client-build.txt'
    return (Test-Path (Join-Path $Paths.ClientExe 'WowClient64.exe')) -and (Test-Path $stamp) -and
           ([IO.File]::ReadAllText($stamp).Trim() -eq (Get-ClientStamp))
}

# wowdecomp's CMake stops when a checked-in generated file does not carry the SHA-256 of its input ("M3 semantic
# metadata is stale"). Its author computed some of those sums on files with CRLF line ends and some on LF, so no
# checkout fits all of them. A sum that matches the input with the other line ends is set to the input as it is
# here; one that matches neither is left alone (the input really changed, and the build says so).
function Repair-ClientGeneratedHashes {
    $root = Join-Path $Paths.ClientSource 'Extensions\ASECM3'
    if (-not (Test-Path $root)) { return }
    $latin = [Text.Encoding]::GetEncoding(28591)
    $sha = [Security.Cryptography.SHA256]::Create()
    $sum = { param([string]$t) -join ($sha.ComputeHash($latin.GetBytes($t)) | ForEach-Object { $_.ToString('x2') }) }
    $checks = @(
        @{ Generated = 'src\Semantics.generated.inc'; Prefix = '// Input SHA256: animation_data.csv '; Input = 'data\animation_data.csv' },
        @{ Generated = 'src\Semantics.generated.inc'; Prefix = '// Input SHA256: animation_id_overrides.json '; Input = 'data\animation_id_overrides.json' },
        @{ Generated = 'src\Semantics.generated.inc'; Prefix = '// Input SHA256: hots_animation_contexts.json '; Input = 'data\hots_animation_contexts.json' },
        @{ Generated = 'src\Schema.generated.inc'; Prefix = '// Schema SHA256: '; Input = 'schema\structures.xml' },
        @{ Generated = 'src\BufferInputs.generated.inc'; Prefix = '// Input SHA256: madd_shader_inputs.json '; Input = 'data\madd_shader_inputs.json' },
        @{ Generated = 'client\SurfaceShaders.generated.inc'; Prefix = '// HLSL SHA256: '; Input = 'shaders\StandardSurface.hlsl' })
    foreach ($c in $checks) {
        $generated = Join-Path $root $c.Generated; $source = Join-Path $root $c.Input
        if (-not (Test-Path $generated) -or -not (Test-Path $source)) { continue }
        $text = $latin.GetString([IO.File]::ReadAllBytes($source))
        $actual = & $sum $text
        $lf = $text.Replace("`r`n", "`n")
        $content = $latin.GetString([IO.File]::ReadAllBytes($generated))
        $m = [regex]::Match($content, '(?m)^' + [regex]::Escape($c.Prefix) + '([0-9a-f]{64})')
        if (-not $m.Success -or $m.Groups[1].Value -eq $actual) { continue }
        if ($m.Groups[1].Value -eq (& $sum $lf) -or $m.Groups[1].Value -eq (& $sum $lf.Replace("`n", "`r`n"))) {
            $content = $content.Remove($m.Groups[1].Index, 64).Insert($m.Groups[1].Index, $actual)
            [IO.File]::WriteAllBytes($generated, $latin.GetBytes($content))
            Write-Log "Client: the recorded sum of $($c.Input) in $($c.Generated) only differed by line ends; corrected."
        } else {
            Write-Log "Client: $($c.Generated) is older than $($c.Input); the client's build will say so." Yellow
        }
    }
}

function Invoke-ClientBuild([string]$Git, [string]$CMake, $VisualStudio) {
    if ($ServerKind -ne 'esteria') { return }
    if (-not $OnWindows) { Write-Log 'The EsteriaWoW game client is built on Windows only; skipped.'; return }
    if (-not (Test-Path (Join-Path $Paths.ClientSource '.git'))) { Write-Log 'The EsteriaWoW game client has not been downloaded; skipped.' Yellow; return }
    if (Test-ClientCurrent) { Write-Log 'The EsteriaWoW game client is up to date.'; return }
    Enter-Phase 'client' 'Building the game client'
    try {
        # Back to the downloaded revision (the folder bin\ keeps the last programs, so only what changed is linked
        # again), then AFK Realm's fixes for the client.
        [void](Invoke-Program $Git @('-C', $Paths.ClientSource, 'reset', '--hard', '--quiet', 'HEAD'))
        [void](Invoke-Program $Git @('-C', $Paths.ClientSource, 'clean', '-ffd', '--quiet', '-e', 'bin/'))
        $folder = Get-ClientPatchFolder
        foreach ($file in @(Get-ChildItem -LiteralPath $folder -Filter '*.patch' -ErrorAction SilentlyContinue | Sort-Object Name)) {
            $text = [IO.File]::ReadAllText($file.FullName).Replace("`r`n", "`n")
            $temp = Join-Path ([IO.Path]::GetTempPath()) ('afk-client-' + [guid]::NewGuid().ToString('N') + '.patch')
            try {
                [IO.File]::WriteAllText($temp, $text, (New-Object Text.UTF8Encoding($false)))
                $apply = @('-C', $Paths.ClientSource, 'apply', '--ignore-whitespace', '--whitespace=nowarn')
                if ((Invoke-Program $Git ($apply + @('--check', $temp)) -AllowFailure) -eq 0 -and (Invoke-Program $Git ($apply + @($temp)) -AllowFailure) -eq 0) {
                    Write-Log "Client: $($file.Name) applied." Green
                } elseif ((Invoke-Program $Git ($apply + @('--reverse', '--check', '--quiet', $temp)) -AllowFailure) -eq 0) {
                    Write-Log "Client: $($file.Name) is part of wowdecomp now, not needed any more."
                } elseif (Invoke-ThreeWayPatch $Git $Paths.ClientSource $apply $temp $text) {
                    Write-Log "Client: $($file.Name) applied with a three-way merge." Green
                } else {
                    Write-Log "Client: $($file.Name) does not fit wowdecomp any more; the client is built without it." Yellow
                    Send-Event 'NOTE' (Tr 'An AFK Realm fix for the EsteriaWoW game client ({0}) does not fit its current code any more; the client is built without it.' $file.Name)
                }
            } finally { Remove-Item $temp -Force -ErrorAction SilentlyContinue }
        }
        Repair-ClientGeneratedHashes

        # The same Visual Studio as the server; a build folder of another instance or place starts afresh.
        $cache = Join-Path $Paths.ClientBuild 'CMakeCache.txt'
        $instance = $VisualStudio.Path.Replace('\', '/')
        if (Test-Path $cache) {
            $cacheText = [IO.File]::ReadAllText($cache)
            $place = [regex]::Match($cacheText, '(?m)^CMAKE_CACHEFILE_DIR:INTERNAL=(.*?)\r?$')
            $samePlace = -not $place.Success -or [string]::Equals($place.Groups[1].Value.Trim().Replace('\', '/').TrimEnd('/'), $Paths.ClientBuild.Replace('\', '/').TrimEnd('/'), [StringComparison]::OrdinalIgnoreCase)
            $sameInstance = [regex]::IsMatch($cacheText, '(?m)^CMAKE_GENERATOR_INSTANCE:[A-Z]+=' + [regex]::Escape($instance) + '(,|\r?$)')
            if (-not $samePlace -or -not $sameInstance) { Remove-Item $Paths.ClientBuild -Recurse -Force -ErrorAction SilentlyContinue }
        }
        New-Item -ItemType Directory -Force -Path $Paths.ClientBuild | Out-Null
        if ($VisualStudio.Version) { $instance += ",version=$($VisualStudio.Version)" }
        [void](Invoke-Program $CMake @('-S', $Paths.ClientSource, '-B', $Paths.ClientBuild, '-G', 'Visual Studio 17 2022', '-A', 'x64',
            "-DCMAKE_GENERATOR_INSTANCE=$instance",
            # the client loads the EsteriaWoW archives and interface files, which are not signed by Blizzard
            '-DWOWDECOMP_DISABLE_SIGNATURE_CHECKS=ON',
            # EsteriaWoW's races, mounts and housing come as Retail models
            '-DWOWDECOMP_RETAIL_ASSETS=ON'))
        $freeGB = [double](Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB
        $jobs = [int][math]::Max(1, [math]::Min(4, [math]::Floor($freeGB / 4)))
        [void](Invoke-Program $CMake @('--build', $Paths.ClientBuild, '--config', 'RelWithDebInfo', '--target', 'WowClient', '--parallel', "$jobs"))

        $bin = Join-Path $Paths.ClientSource 'bin\Win'
        if (-not (Test-Path (Join-Path $bin 'WowClient64.exe'))) { throw (Tr 'The build finished, but {0} is missing.' (Join-Path $bin 'WowClient64.exe')) }
        New-Item -ItemType Directory -Force -Path $Paths.ClientExe | Out-Null
        foreach ($name in @('WowClient64.exe', 'WowClient64.pdb', 'XvidDecoder.dll')) {
            $from = Join-Path $bin $name
            if (Test-Path $from) { Copy-Item -LiteralPath $from (Join-Path $Paths.ClientExe $name) -Force }
        }
        [IO.File]::WriteAllText((Join-Path $Paths.Deps 'client-build.txt'), (Get-ClientStamp))
        Write-Log "The EsteriaWoW game client was built: $(Join-Path $Paths.ClientExe 'WowClient64.exe')" Green
        Send-Event 'NOTE' (Tr 'The EsteriaWoW game client (WowClient64.exe) was built anew. AFK Realm puts it into your game; give your players the new client pack.')
    } catch {
        Write-Log "The EsteriaWoW game client could not be built: $($_.Exception.Message)" Yellow
        Send-Event 'NOTE' (Tr 'The EsteriaWoW game client could not be built; the server is not affected, and your game keeps its client. The first error is in logs\install.log. ({0})' (Plain $_.Exception.Message))
    }
}

# Changes the owner made by hand in the source code (Dependencies\Source, mod-playerbots) would be lost by the next
# build, which puts the source back to the downloaded version. After the patches went in, the state of the tracked
# files is recorded (Dependencies\source-baseline.txt: target|tree|HEAD); before the source is reset, whatever differs
# from it is saved as a patch of its own in Patches\<target>, which then goes into every build. New files are not
# tracked by Git and are not saved this way.
function Get-SourceTargets {
    @(@{ Name = 'core'; Folder = $Paths.Source }, @{ Name = 'mod-playerbots'; Folder = $Paths.Playerbots }) |
        Where-Object { Test-Path (Join-Path $_.Folder '.git') }
}
function Get-WorkingTree([string]$Git, [string]$Folder, [switch]$NewFiles) {
    $index = Join-Path ([IO.Path]::GetTempPath()) ('afk-index-' + [guid]::NewGuid().ToString('N'))
    $previous = $env:GIT_INDEX_FILE
    try {
        # A copy of the repository's own index knows the files' times, so only changed files are read again.
        $own = Join-Path $Folder '.git\index'
        if (Test-Path -LiteralPath $own) { Copy-Item -LiteralPath $own $index -Force }
        $env:GIT_INDEX_FILE = $index
        if (-not (Test-Path -LiteralPath $index) -and (Invoke-Program $Git @('-C', $Folder, 'read-tree', 'HEAD') -AllowFailure) -ne 0) { return $null }
        # -A takes files that were not there before as well (a new source file of the user's), -u only changed ones.
        # The modules folder of the core is left out: its modules are repositories of their own.
        $add = if ($NewFiles) { @('-C', $Folder, 'add', '-A', '--', '.', ':(exclude)modules') } else { @('-C', $Folder, 'add', '-u') }
        if ((Invoke-Program $Git $add -AllowFailure) -ne 0) { return $null }
        return (Get-ProgramOutput $Git @('-C', $Folder, 'write-tree'))
    } finally {
        $env:GIT_INDEX_FILE = $previous
        Remove-Item $index -Force -ErrorAction SilentlyContinue
    }
}
function Save-SourceBaseline([string]$Git) {
    $lines = @()
    foreach ($t in @(Get-SourceTargets)) {
        $tree = Get-WorkingTree $Git $t.Folder -NewFiles
        $head = Get-ProgramOutput $Git @('-C', $t.Folder, 'rev-parse', 'HEAD')
        # "|A": recorded with new files (1.3.32 and later).
        if ($tree -and $head) { $lines += '{0}|{1}|{2}|A' -f $t.Name, ([string]$tree).Trim(), ([string]$head).Trim() }
    }
    try { [IO.File]::WriteAllLines((Join-Path $Paths.Deps 'source-baseline.txt'), [string[]]$lines) } catch { }
}
function Save-HandChanges([string]$Git) {
    $file = Join-Path $Paths.Deps 'source-baseline.txt'
    if (-not (Test-Path $file)) { return }
    $baseline = @{}
    foreach ($line in [IO.File]::ReadAllLines($file)) {
        $f = $line.Split('|')
        if ($f.Count -ge 3) { $baseline[$f[0]] = @{ Tree = $f[1]; Head = $f[2]; NewFiles = ($f.Count -ge 4 -and $f[3] -eq 'A') } }
    }
    foreach ($t in @(Get-SourceTargets)) {
        if (-not $baseline.ContainsKey($t.Name)) { continue }
        $head = Get-ProgramOutput $Git @('-C', $t.Folder, 'rev-parse', 'HEAD')
        if (-not $head -or ([string]$head).Trim() -ne $baseline[$t.Name].Head) { continue }
        # Compared the way the state was recorded: one recorded without new files (before 1.3.32) would otherwise show
        # every file a patch added as a change of the user's.
        $tree = if ($baseline[$t.Name].NewFiles) { Get-WorkingTree $Git $t.Folder -NewFiles } else { Get-WorkingTree $Git $t.Folder }
        if (-not $tree -or ([string]$tree).Trim() -eq $baseline[$t.Name].Tree) { continue }
        # The source back at the downloaded version is no hand change: the patches were taken out (an update or a
        # broken build reset it without recording that), and the difference would be every patch reversed.
        $pristine = Get-ProgramOutput $Git @('-C', $t.Folder, 'rev-parse', 'HEAD^{tree}')
        if ($pristine -and ([string]$tree).Trim() -eq ([string]$pristine).Trim()) { continue }
        $folder = Join-Path $Paths.OwnPatches $t.Name
        [void](New-Item -ItemType Directory -Force -Path $folder)
        $target = Join-Path $folder ('{0}-hand-changes.patch' -f (Get-Date -Format 'yyyy-MM-dd-HHmmss'))
        if ((Invoke-Program $Git @('-C', $t.Folder, 'diff', '--binary', ('--output=' + $target), $baseline[$t.Name].Tree, ([string]$tree).Trim()) -AllowFailure) -eq 0 -and
            (Test-Path $target) -and (Get-Item $target).Length -gt 0) {
            $label = 'Patches\{0}\{1}' -f $t.Name, (Split-Path $target -Leaf)
            Write-Log "Your changes to the source code of $($t.Name) were saved as $label; they go into every build from now on." Green
            Send-Event 'NOTE' (Tr 'Your changes to the source code of {0} were saved as {1}. They go into every build from now on; delete the file to take them out again.' $t.Name $label)
        } else {
            Remove-Item $target -Force -ErrorAction SilentlyContinue
        }
    }
    # The recorded state belongs to this source; after the reset it would make everything the patches change look like
    # a hand change. It is recorded anew when the patches are in again.
    Remove-Item $file -Force -ErrorAction SilentlyContinue
}

# Takes earlier patches out again: both trees go back to the revision they were downloaded at.
# Module folders inside the core tree are not tracked by it and stay as they are.
function Reset-PatchedSources([string]$Git) {
    Save-HandChanges $Git
    Reset-ModuleFixes $Git
    foreach ($folder in @($Paths.Source, $Paths.Playerbots)) {
        if (-not (Test-Path (Join-Path $folder '.git'))) { continue }
        [void](Invoke-Program $Git @('-C', $folder, 'reset', '--hard', '--quiet', 'HEAD') -AllowFailure)
        # Files a patch added are not tracked, so the reset leaves them: they are cleaned out as well.
        $clean = @('-C', $folder, 'clean', '-ffd', '--quiet')
        if ($folder -eq $Paths.Source) { $clean += @('-e', 'modules/') }
        [void](Invoke-Program $Git $clean -AllowFailure)
    }
}

# Taking the patches out and putting them in again gives every patched file a new time, and the compiler
# then builds everything that includes one of them again - with patched headers of the core that is nearly
# the whole server, even when nothing changed. A patched file whose content is the same as at the last build
# gets its time from then back. Dependencies\patched-files.txt: path TAB SHA1 TAB time (UTC ticks).
function Restore-PatchedTimes([string]$Git) {
    $record = Join-Path $Paths.Deps 'patched-files.txt'
    $before = @{}
    if (Test-Path $record) {
        foreach ($line in [IO.File]::ReadAllLines($record)) {
            $f = $line.Split("`t")
            $ticks = 0L
            if ($f.Count -eq 3 -and [long]::TryParse($f[2], [ref]$ticks)) { $before[$f[0]] = @{ Hash = $f[1]; Ticks = $ticks } }
        }
    }
    $now = New-Object Collections.Generic.List[string]
    $kept = 0
    foreach ($folder in @($Paths.Source, $Paths.Playerbots)) {
        if (-not (Test-Path (Join-Path $folder '.git'))) { continue }
        $names = @()
        $names += "$(Get-ProgramOutput $Git @('-C', $folder, '-c', 'core.quotepath=off', 'diff', '--name-only', 'HEAD'))".Split("`n")
        # files a patch added (the module folders of the core are not the core's)
        $others = @('-C', $folder, '-c', 'core.quotepath=off', 'ls-files', '--others', '--exclude-standard')
        if ($folder -eq $Paths.Source) { $others += @('--', '.', ':!modules/*/') }
        $names += "$(Get-ProgramOutput $Git $others)".Split("`n")
        foreach ($name in ($names | Where-Object { $_ } | Select-Object -Unique)) {
            $full = Join-Path $folder $name.Trim().Replace('/', '\')
            if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
            $hash = (Get-FileHash -LiteralPath $full -Algorithm SHA1).Hash
            $old = $before[$full]
            if ($old -and $old.Hash -eq $hash) {
                [IO.File]::SetLastWriteTimeUtc($full, (New-Object DateTime ($old.Ticks, [DateTimeKind]::Utc)))
                $ticks = $old.Ticks
                $kept++
            } else { $ticks = [IO.File]::GetLastWriteTimeUtc($full).Ticks }
            $now.Add("$full`t$hash`t$ticks")
        }
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $record) | Out-Null
    [IO.File]::WriteAllLines($record, $now)
    if ($kept -gt 0) { Write-Log "$kept patched source file(s) are unchanged and keep their time, so they are not compiled again." }
}

# A patch by three-way merge. git apply --3way --check passes even when the merge ends in conflicts, and the merge
# itself then leaves conflict markers (<<<<<<<) and half of the patch in the files - which the compiler stops on, while
# the log says the server is built without the patch. So the files the patch touches are kept beforehand and put back,
# new ones taken away, when the merge does not go through cleanly.
function Invoke-ThreeWayPatch([string]$Git, [string]$Target, [object[]]$Apply, [string]$TempPatch, [string]$Text) {
    # Not $paths: PowerShell names are case-insensitive, and a local $paths would hide the global $Paths
    # (and with it $Paths.Log) from Invoke-Program and Write-Log while this patch is applied.
    $patchPaths = @([regex]::Matches($Text, '(?m)^diff --git a/(\S+) b/(\S+)') | ForEach-Object { $_.Groups[2].Value } | Select-Object -Unique)
    $kept = @{}
    foreach ($p in $patchPaths) {
        $full = Join-Path $Target $p.Replace('/', '\')
        $kept[$p] = $(if (Test-Path -LiteralPath $full) { [IO.File]::ReadAllBytes($full) } else { $null })
    }
    if ((Invoke-Program $Git ($Apply + @('--3way', '--check', $TempPatch)) -AllowFailure) -eq 0 -and (Invoke-Program $Git ($Apply + @('--3way', $TempPatch)) -AllowFailure) -eq 0) {
        $markers = @($patchPaths | Where-Object { $f = Join-Path $Target $_.Replace('/', '\'); (Test-Path -LiteralPath $f) -and (Select-String -LiteralPath $f -Pattern '^(<<<<<<<|>>>>>>>) ' -Quiet) })
        if ($markers.Count -eq 0) { return $true }
    }
    foreach ($p in $patchPaths) {
        $full = Join-Path $Target $p.Replace('/', '\')
        if ($null -eq $kept[$p]) { if (Test-Path -LiteralPath $full) { Remove-Item -LiteralPath $full -Force } }
        else { [IO.File]::WriteAllBytes($full, $kept[$p]) }
    }
    # the merge leaves the files unmerged in the index as well
    if ($patchPaths.Count -gt 0) { [void](Invoke-Program $Git (@('-C', $Target, 'reset', '--quiet', '--') + $patchPaths) -AllowFailure) }
    return $false
}

# A module whose patch is marked "required": true cannot be built without it (mod-subclass: its core hooks). When such a
# patch does not fit the current core, the module is left out of this build (CMake MODULE_<NAME>=disabled) instead of
# making the whole server build fail; it comes back by itself once the patch fits again. Name -> 'static' or 'disabled'.
$script:ModuleLinkage = @{}

function Get-ModuleLinkageArgs {
    foreach ($name in $script:ModuleLinkage.Keys) { "-DMODULE_$($name.ToUpperInvariant())=$($script:ModuleLinkage[$name])" }
    if ($Project.Core.ContainsKey('NotBuilt')) {
        foreach ($name in @($Project.Core.NotBuilt)) {
            if (-not $script:ModuleLinkage.ContainsKey($name)) { "-DMODULE_$($name.ToUpperInvariant())=disabled" }
        }
    }
}

# AFK's own core patches (Builder\patches next to the engine, written from the copies embedded in AFK Realm).
# They are applied after Reset-PatchedSources and before the module patches; one that no longer fits the CoA core is
# left out with a notice instead of stopping the build, and comes back by itself once it fits again.
# The racial patch is different: without it Kyrian, Venthyr and the other 1.9.8 races lose their abilities, so a build
# that cannot apply it must stop instead of producing a worldserver that looks complete but has no racial scripts.
$script:RequiredBuiltInPatches = @('afk-1.9.8-racials.patch')
function Invoke-BuiltInPatches([string]$Git, [switch]$Quiet) {
    $folder = Get-BuiltInPatchFolder
    $coreName = if ($IsCoa) { 'the CoA core' } else { $Project.Name }
    foreach ($required in $(if ($IsCoa) { $script:RequiredBuiltInPatches } else { @() })) {
        if (-not (Test-Path -LiteralPath (Join-Path $folder $required))) {
            throw (Tr 'The server was not built: the racial patch {0} is missing. Update AFK Realm.' $required)
        }
    }
    if (-not (Test-Path -LiteralPath $folder) -or -not (Test-Path (Join-Path $Paths.Source '.git'))) { return }
    foreach ($patch in @(Get-ChildItem -LiteralPath $folder -Filter '*.patch' | Sort-Object Name)) {
        $label = 'AFK Realm: ' + $patch.Name
        $tempPatch = $null
        try {
            $text = [IO.File]::ReadAllText($patch.FullName)
            if ($text.Length -gt 0 -and [int]$text[0] -eq 0xFEFF) { $text = $text.Substring(1) }
            $text = $text.Replace("`r`n", "`n").Replace("`r", "`n")
            # A patch that only adds files - a stand-in for a header a module needs before the CoA core has it - is left
            # out quietly once the core brings those files itself (the reset above took out what a patch added before).
            $added = @([regex]::Matches($text, '(?m)^--- /dev/null\n\+\+\+ b/(\S+)') | ForEach-Object { $_.Groups[1].Value })
            if ($added.Count -gt 0 -and $text -notmatch '(?m)^--- a/' -and
                @($added | Where-Object { -not (Test-Path -LiteralPath ([IO.Path]::Combine($Paths.Source, $_))) }).Count -eq 0) {
                Write-Log "$label - $coreName brings this itself now, not needed any more."
                continue
            }
            $tempPatch = Join-Path ([IO.Path]::GetTempPath()) ('afk-core-patch-' + [guid]::NewGuid().ToString('N') + '.patch')
            [IO.File]::WriteAllText($tempPatch, $text, (New-Object Text.UTF8Encoding($false)))
            $apply = @('-C', $Paths.Source, 'apply', '--ignore-whitespace', '--whitespace=nowarn')
            if ((Invoke-Program $Git ($apply + @('--check', $tempPatch)) -AllowFailure) -eq 0 -and (Invoke-Program $Git ($apply + @($tempPatch)) -AllowFailure) -eq 0) {
                Write-Log "$label - applied to $coreName." Green
            } elseif ((Invoke-Program $Git ($apply + @('--reverse', '--check', '--quiet', $tempPatch)) -AllowFailure) -eq 0) {
                Write-Log "$label - already part of $coreName, not needed any more."
            } elseif (Invoke-ThreeWayPatch $Git $Paths.Source $apply $tempPatch $text) {
                Write-Log "$label - applied to $coreName with a three-way merge." Green
            } else {
                if ($script:RequiredBuiltInPatches -contains $patch.Name) {
                    throw (Tr 'The server was not built: {0} could not be applied to the current CoA core. AFK Realm needs this change for the racial abilities. Update AFK Realm, or report this CoA version.' $label)
                }
                Write-Log "$label - does not fit the current $coreName any more; the server is built without it." Yellow
                if (-not $Quiet) { Send-Event 'NOTE' (Tr '{0} could not be applied: the code it changes has changed. The server is built without it.' (Tr $label)) }
            }
        } finally {
            if ($tempPatch) { Remove-Item $tempPatch -Force -ErrorAction SilentlyContinue }
        }
    }
}

function Invoke-ModulePatches([string]$Git, [switch]$Quiet) {
    Reset-PatchedSources $Git
    Invoke-BuiltInPatches $Git -Quiet:$Quiet
    Invoke-ModuleFixes $Git
    $script:ModuleLinkage = @{}
    foreach ($manifest in @(Get-ModuleManifests)) {
        foreach ($patch in (Get-ManifestList $manifest.Data 'patches')) {
            $required = (Get-ManifestText $patch 'required') -eq 'True'
            if ($required -and -not $script:ModuleLinkage.ContainsKey($manifest.Name)) { $script:ModuleLinkage[$manifest.Name] = 'static' }
            $relative = (Get-ManifestText $patch 'file').Replace('\', '/')
            $targetName = Get-ManifestText $patch 'target'
            $why = Get-ManifestText $patch 'why'
            $label = '{0}: {1}' -f $manifest.Name, $(if (Get-ManifestText $patch 'name') { Get-ManifestText $patch 'name' } else { $relative })
            $target = Get-PatchTarget $targetName
            if ($relative -notmatch '^[\w.\-]+(/[\w.\-]+)*\.(patch|diff)\z' -or $relative -match '(^|/)\.\.(/|$)' -or -not $target) {
                Write-Log "$label - not a valid patch entry (file inside the module, target core or mod-playerbots); ignored." Yellow; continue
            }
            $file = Join-Path $manifest.Folder $relative.Replace('/', '\')
            if (-not (Test-Path $file) -or -not (Test-Path (Join-Path $target '.git'))) {
                Write-Log "$label - the patch file or its target is missing; ignored." Yellow
                if ($required) { $script:ModuleLinkage[$manifest.Name] = 'disabled' }
                continue
            }
            # "notNeededWhen": "path/in/target|text" - the target does the same thing itself now (an upstream change made
            # the patch unnecessary): left out without the notice that a patch could not be applied.
            $notNeeded = Get-ManifestText $patch 'notNeededWhen'
            if ($notNeeded -and $notNeeded.Contains('|')) {
                $probe = $notNeeded.Substring(0, $notNeeded.IndexOf('|')).Replace('/', '\'); $needle = $notNeeded.Substring($notNeeded.IndexOf('|') + 1)
                $probeFile = Join-Path $target $probe
                if ($probe -notmatch '\.\.' -and $needle.Length -gt 0 -and (Test-Path $probeFile) -and ([IO.File]::ReadAllText($probeFile).Contains($needle))) {
                    Write-Log "$label - $targetName does this itself now, not needed any more."
                    continue
                }
            }
            $tempPatch = $null
            try {
                # A Git checkout with core.autocrlf can turn a patch into CRLF, which git apply
                # reads as a corrupt patch. Apply a normalized copy, whatever the checkout did.
                $text = [IO.File]::ReadAllText($file)
                if ($text.Length -gt 0 -and [int]$text[0] -eq 0xFEFF) { $text = $text.Substring(1) }
                $text = $text.Replace("`r`n", "`n").Replace("`r", "`n")
                $tempPatch = Join-Path ([IO.Path]::GetTempPath()) ('afk-patch-' + [guid]::NewGuid().ToString('N') + '.patch')
                [IO.File]::WriteAllText($tempPatch, $text, (New-Object Text.UTF8Encoding($false)))
                $apply = @('-C', $target, 'apply', '--ignore-whitespace', '--whitespace=nowarn')
                if ((Invoke-Program $Git ($apply + @('--check', $tempPatch)) -AllowFailure) -eq 0 -and (Invoke-Program $Git ($apply + @($tempPatch)) -AllowFailure) -eq 0) {
                    Write-Log "$label - applied to $targetName." Green
                } elseif ((Invoke-Program $Git ($apply + @('--reverse', '--check', '--quiet', $tempPatch)) -AllowFailure) -eq 0) {
                    Write-Log "$label - already part of $targetName, not needed any more."
                } elseif (Invoke-ThreeWayPatch $Git $target $apply $tempPatch $text) {
                    # The code still matches, but the surrounding lines moved (for example after a module update).
                    # A three-way merge uses the blobs Git already knows and keeps the change instead of dropping it.
                    Write-Log "$label - applied to $targetName with a three-way merge." Green
                } elseif ($required) {
                    # the module does not compile without this patch: it is left out of this build, the server builds
                    $script:ModuleLinkage[$manifest.Name] = 'disabled'
                    Write-Log "$label - does not fit the current $targetName any more; $($manifest.Name) needs it and is left out of this build." Yellow
                    if (-not $Quiet) { Send-Event 'NOTE' (Tr '{0} could not be applied: the code it changes has changed. {1} needs it and is left out of this build; the server works without it, and the module comes back once it is adapted.' (Tr $label) $manifest.Name) }
                } else {
                    Write-Log "$label - does not fit the current $targetName any more; the server is built without it." Yellow
                    if (-not $Quiet) { Send-Event 'NOTE' $(if ($why) { Tr '{0} could not be applied: the code it changes has changed. The server is built without it. ({1})' (Tr $label) (Tr $why) } else { Tr '{0} could not be applied: the code it changes has changed. The server is built without it.' (Tr $label) }) }
                }
            } finally {
                if ($tempPatch) { Remove-Item $tempPatch -Force -ErrorAction SilentlyContinue }
            }
        }
    }
    Invoke-OwnPatches $Git -Quiet:$Quiet
    Restore-PatchedTimes $Git
    Save-SourceBaseline $Git
}

# The owner's own patches go in last. One that does not fit stops the build: the server stays as it is (the new
# programs are only used after a successful build) instead of being built without a change its owner relies on.
function Invoke-OwnPatches([string]$Git, [switch]$Quiet) {
    foreach ($own in @(Get-OwnPatches)) {
        $target = Get-PatchTarget $own.Target
        $label = 'Patches\{0}\{1}' -f $own.Target, $own.File.Name
        if (-not $target -or -not (Test-Path (Join-Path $target '.git'))) {
            Write-Log "$label - $($own.Target) is not part of this server; ignored." Yellow; continue
        }
        $tempPatch = $null
        try {
            $text = [IO.File]::ReadAllText($own.File.FullName)
            if ($text.Length -gt 0 -and [int]$text[0] -eq 0xFEFF) { $text = $text.Substring(1) }
            $text = $text.Replace("`r`n", "`n").Replace("`r", "`n")
            if (-not $text.Trim()) { Write-Log "$label - empty; ignored." Yellow; continue }
            $tempPatch = Join-Path ([IO.Path]::GetTempPath()) ('afk-own-' + [guid]::NewGuid().ToString('N') + '.patch')
            [IO.File]::WriteAllText($tempPatch, $text, (New-Object Text.UTF8Encoding($false)))
            $apply = @('-C', $target, 'apply', '--ignore-whitespace', '--whitespace=nowarn')
            if ((Invoke-Program $Git ($apply + @('--check', $tempPatch)) -AllowFailure) -eq 0 -and (Invoke-Program $Git ($apply + @($tempPatch)) -AllowFailure) -eq 0) {
                # A saved "hand change" that only took the module patches out again (1.3.82 and earlier saved one when an
                # update had reset the source): it would build the server without them. It is set aside instead.
                $pristine = Get-ProgramOutput $Git @('-C', $target, 'rev-parse', 'HEAD^{tree}')
                $now = Get-WorkingTree $Git $target -NewFiles
                if ($own.File.Name -like '*-hand-changes.patch' -and $pristine -and $now -and ([string]$now).Trim() -eq ([string]$pristine).Trim()) {
                    [void](Invoke-Program $Git ($apply + @('--reverse', $tempPatch)) -AllowFailure)
                    $aside = $own.File.FullName + '.not-a-change'
                    Move-Item -LiteralPath $own.File.FullName $aside -Force
                    Write-Log "$label - only took the modules' patches out again (not a change of yours); set aside as $(Split-Path $aside -Leaf)." Yellow
                    if (-not $Quiet) { Send-Event 'NOTE' (Tr '{0} was saved by mistake: it only took the modules'' patches out again. It is set aside and no longer goes into the build.' $label) }
                    continue
                }
                Write-Log "$label - your own patch, applied to $($own.Target)." Green
            } elseif ((Invoke-Program $Git ($apply + @('--reverse', '--check', '--quiet', $tempPatch)) -AllowFailure) -eq 0) {
                Write-Log "$label - already part of $($own.Target), not needed any more."
                if (-not $Quiet) { Send-Event 'NOTE' (Tr 'Your own patch {0} is already part of {1} now; you can delete it.' $label $own.Target) }
            } elseif (Invoke-ThreeWayPatch $Git $target $apply $tempPatch $text) {
                Write-Log "$label - your own patch, applied to $($own.Target) with a three-way merge." Green
            } else {
                throw (Tr 'Your own patch {0} does not fit the source code of {1} any more (the lines it changes have changed). Adapt it or move it out of the Patches folder, then build again. The server was not changed.' $label $own.Target)
            }
        } finally {
            if ($tempPatch) { Remove-Item $tempPatch -Force -ErrorAction SilentlyContinue }
        }
    }
}

function Get-ConfigValue([string]$File, [string]$Key) {
    $m = [regex]::Match([IO.File]::ReadAllText($File), '(?m)^[ \t]*' + [regex]::Escape($Key) + '[ \t]*=[ \t]*(.*?)[ \t]*\r?$')
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}

# The value the option has in the template, before anyone changed it. A config that
# still carries this value has no user choice worth keeping.
function Get-ConfigDefault([string]$File, [string]$Key) {
    $template = $File + '.dist'
    if (-not (Test-Path $template)) { return $null }
    $m = [regex]::Match([IO.File]::ReadAllText($template), '(?m)^[ \t]*' + [regex]::Escape($Key) + '[ \t]*=[ \t]*(.*?)[ \t]*\r?$')
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}

# Settings a module asks for in other config files are written once, when the module is
# new, and remembered with the value that was there before. Changing them later is up to
# the user; when the module is gone, a value that is still the module's goes back.
function Set-ModuleSettings {
    $known = New-Object Collections.Generic.List[object]
    if (Test-Path $Paths.ModuleSettings) {
        foreach ($line in [IO.File]::ReadAllLines($Paths.ModuleSettings)) {
            # The value that was there before comes last and may contain anything, a '|' too.
            $f = $line.Split([char[]]'|', 5)
            if ($f.Count -eq 5) { $known.Add(@{ Module = $f[0]; File = $f[1]; Key = $f[2]; Value = $f[3]; Previous = $f[4] }) }
        }
    }
    $find = { param($name) @(Get-ChildItem $Paths.Configs -Recurse -File -Filter $name -ErrorAction SilentlyContinue) | Select-Object -First 1 }
    $kept = New-Object Collections.Generic.List[object]
    foreach ($entry in $known) {
        if (Test-Path (Join-Path $Paths.Modules $entry.Module)) { $kept.Add($entry); continue }
        $config = & $find $entry.File
        if ($config -and (Get-ConfigValue $config.FullName $entry.Key) -eq $entry.Value) {
            Set-ConfigValue $config.FullName $entry.Key $entry.Previous
            Write-Log "$($entry.Module) is gone: $($entry.Key) in $($entry.File) is $($entry.Previous) again."
        }
    }
    foreach ($manifest in @(Get-ModuleManifests)) {
        foreach ($setting in (Get-ManifestList $manifest.Data 'settings')) {
            $name = Get-ManifestText $setting 'file'; $key = Get-ManifestText $setting 'key'; $value = Get-ManifestText $setting 'value'
            $why = Get-ManifestText $setting 'why'
            if ($name -notmatch '^[\w.\-]+\.conf\z' -or $key -notmatch '^[A-Za-z][\w.]*\z' -or $value -match '[\r\n|]') {
                Write-Log "$($manifest.Name): the setting $key in $name is not valid; ignored." Yellow; continue
            }
            $earlier = @($kept | Where-Object { $_.Module -eq $manifest.Name -and $_.File -eq $name -and $_.Key -eq $key }) | Select-Object -First 1
            if ($earlier) {
                # A newer version of the module recommends another value. It replaces the old one only
                # where the option still has the value the module set: a value the user chose stays.
                # A config file that was just created from the template has no user choice, so the
                # module's recommendation goes back in even when the ledger already knows the key.
                $config = & $find $name
                if ($config) {
                    $current = Get-ConfigValue $config.FullName $key
                    $fresh = $script:FreshConfigs -and $script:FreshConfigs.ContainsKey($config.FullName)
                    $default = Get-ConfigDefault $config.FullName $key
                    $untouched = ($null -ne $default -and $current -eq $default)
                    if ($current -ne $value -and ($fresh -or $untouched -or $current -eq $earlier.Value)) {
                        Set-ConfigValue $config.FullName $key $value
                        Write-Log "$($manifest.Name): $key in $name set to $value (was $current)." Green
                        Send-Event 'NOTE' $(if ($why) { Tr '{0} set {1} to {2} in {3} (was {4}). {5}' $manifest.Name $key $value $name $current (Tr $why) } else { Tr '{0} set {1} to {2} in {3} (was {4}).' $manifest.Name $key $value $name $current })
                        $earlier.Value = $value
                    }
                }
                continue
            }
            $config = & $find $name
            if (-not $config) { Write-Log "$($manifest.Name): $name was not found, $key was not set." Yellow; continue }
            $previous = Get-ConfigValue $config.FullName $key
            if ($null -eq $previous) { Write-Log "$($manifest.Name): $name has no option $key; not set." Yellow; continue }
            if ($previous -ne $value) {
                Set-ConfigValue $config.FullName $key $value
                Write-Log "$($manifest.Name): $key in $name set to $value (was $previous)." Green
                Send-Event 'NOTE' $(if ($why) { Tr '{0} set {1} to {2} in {3} (was {4}). {5}' $manifest.Name $key $value $name $previous (Tr $why) } else { Tr '{0} set {1} to {2} in {3} (was {4}).' $manifest.Name $key $value $name $previous })
            }
            $kept.Add(@{ Module = $manifest.Name; File = $name; Key = $key; Value = $value; Previous = $previous })
        }
    }
    if ($kept.Count -eq 0) { Remove-Item $Paths.ModuleSettings -Force -ErrorAction SilentlyContinue; return }
    [IO.File]::WriteAllLines($Paths.ModuleSettings, @($kept | ForEach-Object { '{0}|{1}|{2}|{3}|{4}' -f $_.Module, $_.File, $_.Key, $_.Value, $_.Previous }))
}

# =============================================================================
#  Snapshots (backup and rollback)
# =============================================================================
# A snapshot holds everything an update changes: the server programs, the configs,
# all four databases and the core/Playerbots versions they were built from. Map data
# and build files are left out; they are not touched by updates.
# How many snapshots are kept before the oldest are removed. AFK Realm writes the user's
# choice to Dependencies\backup-settings.txt (keep=<number>); an engine run on its own keeps 3.
$KeepSnapshots = 3
try {
    $keepFile = Join-Path $Paths.Deps 'backup-settings.txt'
    if (Test-Path $keepFile) {
        foreach ($line in [IO.File]::ReadAllLines($keepFile)) {
            $eq = $line.IndexOf('=')
            if ($eq -le 0 -or $line.Substring(0, $eq).Trim() -ne 'keep') { continue }
            $value = 0
            if ([int]::TryParse($line.Substring($eq + 1).Trim(), [ref]$value) -and $value -ge 1 -and $value -le 99) { $KeepSnapshots = $value }
            break
        }
    }
} catch { }

# Runs a program with its standard output written to a gzip file, or its standard
# input read from a gzip file or a plain file. Used for mysqldump/mysql, whose data
# must not pass through PowerShell's text pipeline. Other output goes to the log.
function Invoke-Stream {
    param([Parameter(Mandatory)][string]$Path, [string[]]$Arguments = @(), [string]$GzipOut = '', [string]$GzipIn = '', [string]$InFile = '')
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $Path
    $psi.Arguments = (@($Arguments | ForEach-Object { Quote-Argument $_ }) -join ' ')
    $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardInput = [bool]($GzipIn -or $InFile)
    $process = [Diagnostics.Process]::Start($psi)
    $errors = $process.StandardError.ReadToEndAsync()
    $output = $null
    try {
        if ($GzipOut) {
            $file = [IO.File]::Create($GzipOut)
            $zip = New-Object IO.Compression.GZipStream($file, [IO.Compression.CompressionLevel]::Optimal)
            try { $process.StandardOutput.BaseStream.CopyTo($zip) } finally { $zip.Dispose(); $file.Dispose() }
        } else {
            $output = $process.StandardOutput.ReadToEndAsync()
        }
        if ($GzipIn) {
            $file = [IO.File]::OpenRead($GzipIn)
            $zip = New-Object IO.Compression.GZipStream($file, [IO.Compression.CompressionMode]::Decompress)
            try { $zip.CopyTo($process.StandardInput.BaseStream) } finally { $zip.Dispose(); $file.Dispose(); $process.StandardInput.Close() }
        }
        if ($InFile) {
            $file = [IO.File]::OpenRead($InFile)
            try { $file.CopyTo($process.StandardInput.BaseStream) } catch { } finally { $file.Dispose(); try { $process.StandardInput.Close() } catch { } }
        }
    } finally { $process.WaitForExit() }
    if ($output) { foreach ($line in ($output.Result -split "`r?`n" | Where-Object { $_ })) { Write-Log $line DarkGray } }
    if ($process.ExitCode -ne 0) {
        $message = ($errors.Result -split "`r?`n" | Where-Object { $_ -and $_ -notmatch 'Using a password' }) -join ' '
        throw (Tr '{0} failed: {1}' (Split-Path $Path -Leaf) $message)
    }
}

function Get-ServerDatabases([string]$Options) {
    # afk_modules holds the module registry and the record of their database changes.
    $all = @(Invoke-Sql $Options "SELECT schema_name FROM information_schema.schemata WHERE schema_name IN ('acore_auth', 'acore_characters', 'acore_world', 'acore_playerbots', 'afk_modules') ORDER BY schema_name;")
    return @($all | Where-Object { $_ })
}

function Read-SnapshotManifest([string]$Folder) {
    $file = Join-Path $Folder 'manifest.txt'
    if (-not (Test-Path $file)) { throw (Tr '{0} is not a complete snapshot.' $Folder) }
    $result = @{}
    foreach ($line in [IO.File]::ReadAllLines($file)) {
        $i = $line.IndexOf('=')
        if ($i -gt 0) { $result[$line.Substring(0, $i)] = $line.Substring($i + 1) }
    }
    return $result
}

# Creates a snapshot and returns its folder name. The database must be running.
function New-Snapshot([string]$Password, [string]$Reason) {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $drive = New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($InstallRoot))
    if ($drive.AvailableFreeSpace -lt 3GB) {
        throw (Tr 'Not enough free disk space for the backup: {0} GB free on {1}, at least 3 GB are needed.' ('{0:N1}' -f ($drive.AvailableFreeSpace / 1GB)) $drive.Name)
    }
    New-Item -ItemType Directory -Force -Path $Paths.Backups | Out-Null
    foreach ($leftover in @(Get-ChildItem $Paths.Backups -Directory -Filter '*.partial')) { Remove-Item $leftover.FullName -Recurse -Force -ErrorAction SilentlyContinue }
    $name = Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'
    $folder = Join-Path $Paths.Backups $name
    $partial = "$folder.partial"
    New-Item -ItemType Directory -Force -Path $partial | Out-Null
    $root = New-ClientOptions 'root' $Password
    try {
        $databases = Get-ServerDatabases $root
        foreach ($db in $databases) {
            Write-Log "Backing up the database $db ..."
            Invoke-Stream (Get-MySqlTool 'mysqldump.exe') @("--defaults-extra-file=$root", '--single-transaction', '--quick', '--hex-blob', '--routines',
                '--set-gtid-purged=OFF', '--default-character-set=utf8mb4', '--max-allowed-packet=512M', $db) -GzipOut (Join-Path $partial "$db.sql.gz")
        }
    } finally { Remove-Item $root -Force -ErrorAction SilentlyContinue }

    Write-Log 'Backing up the server programs and configuration ...'
    $zipFile = Join-Path $partial 'server.zip'
    $zip = [IO.Compression.ZipFile]::Open($zipFile, [IO.Compression.ZipArchiveMode]::Create)
    try {
        if ($OnWindows) { $files = @(Get-ChildItem $Paths.Server -File | Where-Object { $_.Extension -in '.exe', '.dll', '.yaml' }) }
        else { $files = @(Get-ChildItem $Paths.ServerBin -File -ErrorAction SilentlyContinue) + @(Get-ChildItem $Paths.Server -File -Filter '*.yaml' -ErrorAction SilentlyContinue) }
        $files += @(Get-ChildItem $Paths.Configs -File -Recurse -ErrorAction SilentlyContinue)
        foreach ($f in $files) {
            $relative = $f.FullName.Substring($Paths.Server.Length).TrimStart('\', '/')
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $relative, [IO.Compression.CompressionLevel]::Optimal)
        }
    } finally { $zip.Dispose() }

    # Which settings modules made in other config files belongs to the configuration saved above.
    if (Test-Path $Paths.ModuleSettings) { Copy-Item $Paths.ModuleSettings (Join-Path $partial 'module-settings.txt') }

    $stamp = if (Test-Path $Paths.BuildMarker) { [IO.File]::ReadAllText($Paths.BuildMarker).Trim() } else { '' }
    $revisions = if (Test-Path $Paths.Revisions) { [IO.File]::ReadAllLines($Paths.Revisions) } else { @() }
    $core = @($revisions | Where-Object { $_ -like 'core|*' } | ForEach-Object { $_.Split('|')[3] }) + @('') | Select-Object -First 1
    $bots = @($revisions | Where-Object { $_ -like '*|*mod-playerbots*|*' } | ForEach-Object { $_.Split('|')[3] }) + @('') | Select-Object -First 1
    $dungeon = @($revisions | Where-Object { $_ -like '*|*mod-dungeon-clear*|*' } | ForEach-Object { $_.Split('|')[3] }) + @('') | Select-Object -First 1
    $size = (Get-ChildItem $partial -File | Measure-Object Length -Sum).Sum
    [IO.File]::WriteAllLines((Join-Path $partial 'manifest.txt'), @(
        'format=1', "created=$(Get-Date -Format 'yyyy-MM-dd HH:mm')", "reason=$Reason", "core=$core", "playerbots=$bots", "dungeon=$dungeon",
        "buildstamp=$stamp", "databases=$($databases -join ',')", "bytes=$size"))
    Move-Item $partial $folder
    Write-Log ('Backup saved: {0} ({1:N0} MB)' -f $name, ($size / 1MB)) Green

    # Only the newest snapshots are kept.
    $old = @(Get-ChildItem $Paths.Backups -Directory | Where-Object { $_.Name -notlike '*.partial' -and (Test-Path (Join-Path $_.FullName 'manifest.txt')) } |
             Sort-Object Name -Descending | Select-Object -Skip $KeepSnapshots)
    foreach ($o in $old) { Write-Log "Removing the old backup $($o.Name)"; Remove-Item $o.FullName -Recurse -Force -ErrorAction SilentlyContinue }
    return $name
}

function Restore-Snapshot([string]$Name, [string]$Password) {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    if (-not $Name) { throw (Tr 'No backup was chosen.') }
    $folder = Join-Path $Paths.Backups $Name
    $manifest = Read-SnapshotManifest $folder
    Assert-ServerStopped
    Write-Log "Restoring the backup $Name (made $($manifest['created']), $($manifest['reason']))"

    Enter-Phase 'restore' 'Restoring the databases'
    Start-Database
    $root = New-ClientOptions 'root' $Password
    try {
        if (-not (Test-SqlLogin $root)) { throw (Tr 'The database rejected the password.') }
        $modulesBefore = @(Get-ManagedModules $root | ForEach-Object { $_.Name })
        # Backups made before modules could be installed have no module registry.
        if (-not ($manifest['databases'].Split(',') -contains 'afk_modules')) { [void](Invoke-Sql $root 'DROP DATABASE IF EXISTS afk_modules;') }
        foreach ($db in $manifest['databases'].Split(',') | Where-Object { $_ }) {
            $dump = Join-Path $folder "$db.sql.gz"
            if (-not (Test-Path $dump)) { throw (Tr 'The backup is missing {0}.' "$db.sql.gz") }
            Write-Log "Restoring the database $db ..."
            [void](Invoke-Sql $root "DROP DATABASE IF EXISTS ``$db``; CREATE DATABASE ``$db`` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;")
            Invoke-Stream (Get-MySqlTool 'mysql.exe') @("--defaults-extra-file=$root", '--max-allowed-packet=512M', "--database=$db") -GzipIn $dump
        }
    } finally { Remove-Item $root -Force -ErrorAction SilentlyContinue }

    Enter-Phase 'files' 'Restoring the server programs and versions'
    $zip = [IO.Compression.ZipFile]::OpenRead((Join-Path $folder 'server.zip'))
    try {
        foreach ($entry in $zip.Entries) {
            if (-not $entry.Name) { continue }
            $target = Join-Path $Paths.Server $entry.FullName.Replace('/', '\')
            New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
            [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target, $true)
        }
    } finally { $zip.Dispose() }
    $savedSettings = Join-Path $folder 'module-settings.txt'
    if (Test-Path $savedSettings) { Copy-Item $savedSettings $Paths.ModuleSettings -Force } else { Remove-Item $Paths.ModuleSettings -Force -ErrorAction SilentlyContinue }
    Write-Log 'Server programs and configuration restored.'

    # The sources go back to the snapshot's versions, so "Check for updates" offers the newer code again.
    $git = Resolve-Git
    foreach ($part in @(@{ Item = $Project.Core; Folder = $Paths.Source; Key = 'core' }) + @(Get-ExtraParts)) {
        $revision = $manifest[$part.Key]
        if ($revision -notmatch '^[0-9a-f]{40}$' -or -not (Test-Path (Join-Path $part.Folder '.git'))) { continue }
        $part.Item.Revision = $revision
        if ((Invoke-Program $git @('-C', $part.Folder, 'checkout', '--force', $revision) -AllowFailure) -ne 0) {
            [void](Invoke-Program $git @('-C', $part.Folder, 'fetch', '--no-tags', 'origin', $part.Item.Branch) -AllowFailure)
            [void](Invoke-Program $git @('-C', $part.Folder, 'checkout', '--force', $revision))
        }
    }
    Save-Revisions
    if ($manifest['buildstamp']) { [IO.File]::WriteAllText($Paths.BuildMarker, $manifest['buildstamp']) }
    $root = New-ClientOptions 'root' $Password
    try {
        Sync-ModuleFolders $git $root $modulesBefore
        Save-ModuleList $root
    } finally { Remove-Item $root -Force -ErrorAction SilentlyContinue }
    Stop-Database $Password
    Write-Log "The server is back at the state of $($manifest['created'])." Green
}

# Takes only parts of a snapshot - the accounts, the characters (with the Playerbots database) or the settings -
# and leaves the rest of the server as it is. The snapshot may come from another server (a backup folder copied from
# there): the parts are copied as they are, then the database updates of this server bring them up to its version.
function Restore-SnapshotParts([string]$Name, [string]$Parts, [string]$Password) {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    if (-not $Name) { throw (Tr 'No backup was chosen.') }
    $folder = if ([IO.Path]::IsPathRooted($Name)) { $Name } else { Join-Path $Paths.Backups $Name }
    $manifest = Read-SnapshotManifest $folder
    $chosen = @($Parts.Split(',') | ForEach-Object { $_.Trim().ToLowerInvariant() } | Where-Object { $_ -in 'accounts', 'characters', 'settings' })
    if ($chosen.Count -eq 0) { throw (Tr 'Nothing was chosen to restore.') }
    Assert-ServerStopped
    Write-Log "Restoring from the backup $folder (made $($manifest['created']), $($manifest['reason'])): $($chosen -join ', ')"
    $inBackup = @($manifest['databases'].Split(',') | Where-Object { $_ })
    $databases = @()
    if ($chosen -contains 'accounts') { $databases += 'acore_auth' }
    if ($chosen -contains 'characters') { $databases += 'acore_characters'; if ($inBackup -contains 'acore_playerbots') { $databases += 'acore_playerbots' } }
    foreach ($db in $databases) {
        if ($inBackup -notcontains $db -or -not (Test-Path (Join-Path $folder "$db.sql.gz"))) { throw (Tr 'The backup is missing {0}.' "$db.sql.gz") }
    }

    Enter-Phase 'restore' 'Restoring the databases'
    Start-Database
    $root = New-ClientOptions 'root' $Password
    $realms = Join-Path $Paths.Downloads 'realmlist-kept.sql.gz'
    try {
        if (-not (Test-SqlLogin $root)) { throw (Tr 'The database rejected the password.') }
        if ($databases -contains 'acore_auth') {
            # The realm list belongs to this server (its name, address and port), not to the accounts.
            Invoke-Stream (Get-MySqlTool 'mysqldump.exe') @("--defaults-extra-file=$root", '--no-create-info', '--skip-triggers', '--hex-blob',
                '--set-gtid-purged=OFF', '--default-character-set=utf8mb4', 'acore_auth', 'realmlist') -GzipOut $realms
        }
        foreach ($db in $databases) {
            Write-Log "Restoring the database $db ..."
            [void](Invoke-Sql $root "DROP DATABASE IF EXISTS ``$db``; CREATE DATABASE ``$db`` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;")
            Invoke-Stream (Get-MySqlTool 'mysql.exe') @("--defaults-extra-file=$root", '--max-allowed-packet=512M', "--database=$db") -GzipIn (Join-Path $folder "$db.sql.gz")
        }
        if ($databases -contains 'acore_auth') {
            [void](Invoke-Sql $root 'DELETE FROM acore_auth.realmlist;')
            Invoke-Stream (Get-MySqlTool 'mysql.exe') @("--defaults-extra-file=$root", '--max-allowed-packet=512M', '--database=acore_auth') -GzipIn $realms
            Write-Log 'The realm list of this server is kept.'
        }
        if ($databases.Count -gt 0) {
            # The number of characters per account shown in the realm list.
            [void](Invoke-Sql $root ('SET @realm = (SELECT MIN(id) FROM acore_auth.realmlist); DELETE FROM acore_auth.realmcharacters WHERE realmid = @realm; ' +
                'INSERT INTO acore_auth.realmcharacters (realmid, acctid, numchars) SELECT @realm, a.id, COUNT(c.guid) FROM acore_auth.account a ' +
                'LEFT JOIN acore_characters.characters c ON c.account = a.id GROUP BY a.id;') -AllowFailure)
            $orphans = [int](Get-SqlValue $root 'SELECT COUNT(*) FROM acore_characters.characters c LEFT JOIN acore_auth.account a ON a.id = c.account WHERE a.id IS NULL;')
            if ($orphans -gt 0) { Write-Log (Tr '{0} characters belong to no account of this server. Restore the accounts from the same backup to bring them back.' $orphans) Yellow }
        }
    } finally { Remove-Item $root -Force -ErrorAction SilentlyContinue; Remove-Item $realms -Force -ErrorAction SilentlyContinue }

    if ($chosen -contains 'settings') {
        Enter-Phase 'files' 'Restoring the settings'
        # Only the config files: the programs stay those of this server. A config of a module this server does not have
        # is left out; the connection to the database and the folders are set for this server again right after.
        $zip = [IO.Compression.ZipFile]::OpenRead((Join-Path $folder 'server.zip'))
        $taken = 0
        try {
            foreach ($entry in $zip.Entries) {
                $relative = $entry.FullName.Replace('/', '\')
                if (-not $entry.Name -or $relative -notmatch '^configs[\\/]' -or $entry.Name -notmatch '\.conf$') { continue }
                $target = Join-Path $Paths.Server $relative
                if (-not (Test-Path $target) -and -not (Test-Path "$target.dist")) { continue }
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target, $true)
                $taken++
            }
        } finally { $zip.Dispose() }
        $savedSettings = Join-Path $folder 'module-settings.txt'
        if (Test-Path $savedSettings) { Copy-Item $savedSettings $Paths.ModuleSettings -Force }
        Set-ServerConfig $Password
        Set-ModuleSettings
        Write-Log ('{0} settings files restored.' -f $taken)
    }

    if ($databases.Count -gt 0) {
        Enter-Phase 'finish' 'Bringing the databases up to date'
        Update-Databases $Password
    }
    Stop-Database $Password
    Write-Log "Restored from the backup of $($manifest['created']): $($chosen -join ', ')." Green
}

# =============================================================================
#  Main
# =============================================================================
function Assert-Administrator {
    if (-not $OnWindows) {
        # Linux needs no administrator: everything stays in the server folder. Running as root would leave files only
        # root can change, and the servers do not need it.
        if ((Get-ProgramOutput 'id' @('-u')) -eq '0') { Write-Log 'Running as root is not needed; the server folder will belong to root.' Yellow }
        return
    }
    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw (Tr 'Please run this as administrator.') }
}

function Assert-ServerStopped {
    $running = @(Get-Process -Name 'worldserver', 'authserver' -ErrorAction SilentlyContinue |
                 Where-Object { try { $_.Path -and $_.Path.StartsWith($Paths.Server, [StringComparison]::OrdinalIgnoreCase) } catch { $false } })
    if ($running.Count -gt 0) { throw (Tr 'The server is still running. Stop the worldserver and authserver first.') }
}

function Read-Password {
    if ($NonInteractive) {
        $password = $env:AC_DB_PASSWORD
        if (-not $password) { throw 'No database password was passed (environment variable AC_DB_PASSWORD).' }
    } else {
        while ($true) {
            $first = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR((Read-Host 'Database password (use the existing one for an existing server)' -AsSecureString)))
            $second = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR((Read-Host 'Repeat the password' -AsSecureString)))
            if ($first -eq $second) { $password = $first; break }
            Write-Host 'The passwords do not match.' -ForegroundColor Yellow
        }
    }
    if ($password.Length -lt 10) { throw (Tr 'The database password needs at least 10 characters.') }
    if ($password.IndexOfAny([char[]]';"\') -ge 0) { throw (Tr 'The database password must not contain a semicolon, quote or backslash.') }
    return $password
}

# Decides what to do: the -Mode parameter, a menu for an existing server, or a fresh install.
function Resolve-Mode {
    $installed = Test-Path (Join-Path $Paths.ServerBin (Exe 'worldserver'))
    if ($Mode) { return $Mode }
    if (-not $installed) { return 'Install' }
    if ($NonInteractive) { throw 'A server already exists here; choose -Mode Update, Rebuild or Setup.' }
    Write-Host ''
    Write-Host "A server already exists in $($Paths.Server)." -ForegroundColor Yellow
    Write-Host '  U = check for updates and rebuild if needed'
    Write-Host '  R = rebuild from the current sources'
    Write-Host '  S = only set up database, world data and configuration'
    switch -Regex (Read-Host 'Your choice (U/R/S, anything else cancels)') {
        '^[uU]' { return 'Update' }
        '^[rR]' { return 'Rebuild' }
        '^[sS]' { return 'Setup' }
        default { return '' }
    }
}

$exitCode = 0
$password = $null
try {
    New-Item -ItemType Directory -Force -Path $Paths.Logs, $Paths.Deps, $Paths.Downloads, $Paths.Db, $Paths.Data | Out-Null
    Write-Log "===== $($Project.Name) server builder - $(Get-Date -Format 'yyyy-MM-dd HH:mm') - $InstallRoot ====="
    Use-ShortDependencies
    if ($OnWindows -and (-not [Environment]::Is64BitOperatingSystem -or [Environment]::OSVersion.Version.Major -lt 10)) { throw (Tr 'Windows 10 or 11 (64-bit) is required.') }
    if (-not $OnWindows -and -not [Environment]::Is64BitOperatingSystem) { throw (Tr 'A 64-bit Linux is required.') }
    Assert-Administrator
    Read-Revisions

    $action = Resolve-Mode
    if (-not $action) { Write-Log 'Cancelled; nothing was changed.'; Send-Event 'DONE' 'cancelled'; exit 0 }
    if ($action -eq 'Install' -and (Test-Path (Join-Path $Paths.ServerBin (Exe 'worldserver')))) {
        # A repeated installation continues where the last one stopped: without
        # compiling when the last build finished, otherwise with an incremental build.
        $finished = (Test-Path $Paths.BuildMarker) -and ([IO.File]::ReadAllText($Paths.BuildMarker).Trim() -eq (Get-BuildStamp))
        $action = if ($finished) { 'Setup' } else { 'Resume' }
    }
    Write-Log "Mode: $action"
    if ($action -eq 'RestoreParts') {
        if (-not $password) { $password = Read-Password }
        Restore-SnapshotParts $Snapshot $Parts $password
        Send-Event 'DONE' 'ok'
        exit 0
    }
    if ($action -eq 'Backup' -or $action -eq 'Restore') {
        if (-not $password) { $password = Read-Password }
        if ($action -eq 'Backup') {
            Enter-Phase 'backup' 'Backing up the server'
            $dbWasRunning = @(Get-DatabaseProcess).Count -gt 0
            Start-Database
            [void](New-Snapshot $password 'manual')
            if (-not $dbWasRunning) { Stop-Database $password }
        } else {
            Restore-Snapshot $Snapshot $password
        }
        Send-Event 'DONE' 'ok'
        exit 0
    }
    $compile = $action -ne 'Setup'
    if (-not $NonInteractive) { $password = Read-Password }

    Enter-Phase 'tools' 'Checking the build tools'
    $git = Resolve-Git
    if ($action -eq 'Update') {
        $changes = Find-Updates $git
        if ($changes.Count -eq 0 -and (Test-Path $Paths.BuildMarker) -and ([IO.File]::ReadAllText($Paths.BuildMarker).Trim() -eq (Get-BuildStamp)) -and (Test-ClientCurrent)) {
            Write-Log 'Everything is up to date. Nothing was changed.' Green
            Send-Event 'DONE' 'uptodate'
            exit 0
        }
        if ($changes.Count -eq 0) {
            $changes.Add($(if (-not (Test-Path $Paths.BuildMarker)) { Tr 'The previous build did not finish; building again.' }
                           elseif ([IO.File]::ReadAllText($Paths.BuildMarker).Trim() -eq (Get-BuildStamp)) { Tr 'The EsteriaWoW game client is built.' }
                           else { Tr 'The AFK Realm core patches changed; the server is rebuilt.' }))
        }
        foreach ($change in $changes) { Write-Log "  $change" Cyan; Send-Event 'CHANGE' $change }
    } elseif ($compile -and $action -ne 'Modules') {
        # A rebuild compiles the versions the server has now (with the owner's own patches); it is no update. A part
        # without a recorded revision (a branch that changed, a part that is new) takes the one its folder has, and
        # only a part that was never downloaded takes the newest.
        if ($action -eq 'Rebuild') {
            foreach ($part in @(@{ Item = $Project.Core; Folder = $Paths.Source }) + @(Get-ExtraParts)) {
                if ($part.Item.Revision) { continue }
                if (Test-Path (Join-Path $part.Folder '.git')) { $part.Item.Revision = Get-ProgramOutput $git @('-C', $part.Folder, 'rev-parse', 'HEAD') }
                if (-not $part.Item.Revision) { $part.Item.Revision = Get-RemoteHead $git $part.Item }
            }
            Write-Log ('Rebuild: the server is built again from the versions it has now ({0} {1}); nothing is updated.' -f $Project.Name, $Project.Core.Revision.Substring(0, 8)) Cyan
        } else {
            Resolve-LatestRevisions $git
        }
    }
    $moduleAdd = @($AddModules.Split(';') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $moduleRemove = @($RemoveModules.Split(';') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($action -eq 'Modules' -and $moduleAdd.Count -eq 0 -and $moduleRemove.Count -eq 0) { throw (Tr 'No module was chosen.') }

    if ($compile) {
        Assert-ServerStopped
        # Before an update or rebuild changes anything, the current server is saved,
        # so it can be rolled back if the new version does not work.
        if (($action -eq 'Update' -or $action -eq 'Rebuild' -or $action -eq 'Modules') -and (Test-Path (Join-Path $Paths.ServerBin (Exe 'worldserver')))) {
            Enter-Phase 'backup' 'Backing up the current server'
            if (-not $password) { $password = Read-Password }
            Start-Database
            $what = if ($action -eq 'Modules') { 'module change' } else { $action.ToLower() }
            try { [void](New-Snapshot $password "before $what") }
            catch { throw (Tr 'The backup before the {0} failed, so nothing was changed: {1}' (Tr $what) $_.Exception.Message) }
            Stop-Database $password
        }
        $cmake = Resolve-CMake
        if ($OnWindows) {
            Enter-Phase 'vs' 'Visual Studio C++ Build Tools'
            $vs = Resolve-VisualStudio
            Enter-Phase 'libs' 'OpenSSL and Boost'
            $openssl = Resolve-OpenSsl
            $boost = Resolve-Boost
        } else {
            Enter-Phase 'vs' 'Compiler and libraries'
            $toolchain = Resolve-LinuxToolchain
            $openssl = $null; $boost = $null; $vs = $null
        }
    }
    Enter-Phase 'mysql' 'Portable MySQL database'
    Install-MySql

    $moduleState = $null
    if ($action -eq 'Modules') {
        Enter-Phase 'modules' 'Downloading and removing modules'
        $moduleState = Edit-ModuleFolders $git $moduleAdd $moduleRemove
    } elseif ($compile) {
        Enter-Phase 'source' 'Downloading the server source code'
        Save-HandChanges $git
        Sync-Sources $git
        # Modules chosen in the wizard of a first installation are built in with it, instead of a second build later.
        if ($moduleAdd.Count -gt 0 -and ($action -eq 'Install' -or $action -eq 'Resume')) {
            Write-Log "Downloading the chosen modules: $($moduleAdd.Count)" Cyan
            $moduleState = Edit-ModuleFolders $git $moduleAdd @()
        }
        if (-not $NonInteractive -and $action -ne 'Update') {
            Write-Host ''
            Write-Host "Optional: put additional AzerothCore modules into $(Join-Path $Paths.Source 'modules') now (one folder each, e.g. with git clone)." -ForegroundColor Yellow
            [void](Read-Host 'Press ENTER to start compiling')
        }
    }
    if ($compile) {
        try {
            # What the installed modules bring for the core and Playerbots goes into the fresh source.
            Invoke-ModulePatches $git
            $failedAt = 'configure'
            Enter-Phase 'configure' 'Preparing the build (CMake)'
            $cleanBuild = $action -eq 'Rebuild' -and $Clean
            if ($OnWindows) { Invoke-Configure $cmake $vs $openssl $boost -Clean:$cleanBuild }
            else { Invoke-ConfigureLinux $cmake $toolchain -Clean:$cleanBuild }
            Limit-ResourceCompilerIncludes
            $failedAt = 'compile'
            Enter-Phase 'compile' 'Compiling the server'
            Invoke-Compile $cmake
        } catch {
            if (-not $moduleState) { throw }
            # The new programs are only installed after a successful build, so the server is unchanged.
            Undo-ModuleFolders $moduleState
            try { Invoke-ModulePatches $git -Quiet } catch { }
            $names = @($moduleState.Added | ForEach-Object { Split-Path $_ -Leaf })
            if ($names.Count -gt 0) {
                $why = if ($failedAt -eq 'configure') { Tr 'Preparing the build failed before anything was compiled, so the module is probably not the cause; the CMake error is in logs\install.log.' }
                       else { Tr 'The module is probably not compatible with this CoA version; the first compiler error is in logs\install.log.' }
                throw (Tr 'The server could not be built with {0}. The module was taken out again and your server is unchanged. {1} ({2})' ($names -join ', ') $why $_.Exception.Message)
            }
            throw (Tr 'The server could not be built without the removed module, so it was put back and your server is unchanged. ({0})' $_.Exception.Message)
        }
        Copy-Runtime $openssl
        [IO.File]::WriteAllText($Paths.BuildMarker, (Get-BuildStamp))
        if ($OnWindows) { Invoke-ClientBuild $git $cmake $vs }
    }

    # Without compiling (Setup, "Repair") the source is not downloaded again, but the patches still have to be in it:
    # some fix SQL files the database step below reads (EsteriaWoW: esteria-nemesis-sql-order.patch). Applying them
    # again changes nothing that was patched already (the patched files keep their times).
    if (-not $compile -and (Test-Path (Join-Path $Paths.Source '.git'))) {
        try { Invoke-ModulePatches $git -Quiet } catch { Write-Log "The patches could not be applied again: $($_.Exception.Message)" Yellow }
    }
    Enter-Phase 'database' 'Setting up the database'
    if (-not $password) { $password = Read-Password }
    Start-Database
    Initialize-Database $password
    if ($moduleState -and $action -eq 'Modules') { Complete-ModuleChange $password $moduleState }
    if ($IsCoa) {
        Enter-Phase 'world' 'Importing the CoA world data'
        Import-WorldData $password
    } else {
        # A stock AzerothCore brings its world database as SQL; dbimport creates it in the next step.
        Enter-Phase 'world' 'World data check'
    }
    # A first installation records its modules after the world data, which is only imported into an empty database.
    if ($moduleState -and $action -ne 'Modules') { Complete-ModuleChange $password $moduleState }
    Enter-Phase 'finish' 'Configuration and final checks'
    Set-ServerConfig $password
    Set-ModuleSettings
    Repair-IncompleteDatabases $password
    Update-Databases $password
    Set-RealmName $password
    Resolve-DbcTools
    Write-Launchers $password
    Test-Installation
    Stop-Database $password
    if ($moduleState) { foreach ($r in $moduleState.Removed) { if ($r.Aside) { Remove-Item $r.Aside -Recurse -Force -ErrorAction SilentlyContinue } } }

    Write-Log ''
    Write-Log 'FINISHED. The server is ready.' Green
    if (-not (Test-Path (Join-Path $Paths.Data 'maps'))) { Write-Log 'Next: create the map data from your game client, then start the server.' Yellow }
    Send-Event 'DONE' 'ok'
} catch {
    $exitCode = 1
    Write-Log ('ERROR: ' + $_.Exception.Message) Red
    Write-Log "Full log: $($script:Paths.Log)"
    Send-Event 'FAIL' $_.Exception.Message
} finally {
    $password = $null
}
exit $exitCode
