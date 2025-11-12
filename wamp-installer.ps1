#Requires -Version 5.1

<#
.SYNOPSIS
    Portable WAMP Stack Manager - All-in-One Control Center
.DESCRIPTION
    Complete management interface for Apache, MySQL, PHP, Composer, and Laravel
    Includes installation, service management, Laravel setup, and more
.NOTES
    Version: 1.0
    Run as Administrator for service operations
#>

param(
    [switch]$AutoElevate = $false
)

$ErrorActionPreference = "Stop"
$ProgressPreference = 'SilentlyContinue'

# Get script location
$SCRIPT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $SCRIPT_DIR

# === COLOR FUNCTIONS ===
function Write-ColorOutput($ForegroundColor) {
    $fc = $host.UI.RawUI.ForegroundColor
    $host.UI.RawUI.ForegroundColor = $ForegroundColor
    if ($args) { Write-Output $args }
    $host.UI.RawUI.ForegroundColor = $fc
}

function Write-Success { Write-ColorOutput Green $args }
function Write-Info { Write-ColorOutput Cyan $args }
function Write-Warning2 { Write-ColorOutput Yellow $args }
function Write-Error2 { Write-ColorOutput Red $args }
function Write-Title { Write-ColorOutput Magenta $args }

# === ADMIN CHECK ===
function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Request-AdminRights {
    if (-not (Test-Administrator)) {
        Write-Warning2 "`nThis operation requires Administrator privileges!"
        Write-Warning2 "Restarting with elevated rights..."
        Start-Sleep -Seconds 2
        Start-Process PowerShell -ArgumentList "-ExecutionPolicy Bypass -File `"$($MyInvocation.MyCommand.Path)`"" -Verb RunAs
        exit
    }
}

# === PATHS ===
$WWW_DIR = Join-Path (Split-Path -Parent $SCRIPT_DIR) "workspace\www"
$APACHE_BIN = Join-Path $SCRIPT_DIR "bin\apache\bin\httpd.exe"
$APACHE_CONF = Join-Path $SCRIPT_DIR "config\apache\httpd.conf"
$MYSQL_BIN = Join-Path $SCRIPT_DIR "bin\mysql\bin\mysqld.exe"
$MYSQL_CLIENT = Join-Path $SCRIPT_DIR "bin\mysql\bin\mysql.exe"
$MYSQL_CONF = Join-Path $SCRIPT_DIR "config\mysql\my.ini"
$MYSQL_DATA = Join-Path $SCRIPT_DIR "data\mysql"
$PHP_BIN = Join-Path $SCRIPT_DIR "bin\php\php.exe"
$PHP_INI = Join-Path $SCRIPT_DIR "bin\php\php.ini"
$COMPOSER = Join-Path $SCRIPT_DIR "bin\composer\composer.bat"
$SSL_DIR = Join-Path $SCRIPT_DIR "config\ssl"

# Service names
$APACHE_SERVICE = "WAMPApache"
$MYSQL_SERVICE = "WAMPMySQL"

# === MENU FUNCTIONS ===
function Show-MainMenu {
    Clear-Host
    Write-Title "========================================"
    Write-Title "   PORTABLE WAMP STACK MANAGER"
    Write-Title "========================================"
    Write-Info   "   Location: $SCRIPT_DIR"
    Write-Title "========================================"
    Write-Host ""
    Write-Host " 1.  Install WAMP Stack" -ForegroundColor White
    Write-Host " 2.  Install Windows Services" -ForegroundColor White
    Write-Host " 3.  Uninstall Windows Services" -ForegroundColor White
    Write-Host ""
    Write-Host " 4.  Add Virtual Host" -ForegroundColor Magenta
    Write-Host " 5.  Remove Virtual Host" -ForegroundColor Red
    Write-Host ""
    Write-Host " 0.  Exit" -ForegroundColor Gray
    Write-Host ""
    Write-Host "========================================"  -ForegroundColor DarkGray
    Write-Host ""
}

function Pause-Prompt {
    Write-Host ""
    Write-Host "Press any key to continue..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

# === INSTALLATION ===
function Install-WAMPStack {
    Request-AdminRights

    Write-Title "`n=========================================="
    Write-Title "  Portable WAMP Stack Installer"
    Write-Title "=========================================="
    Write-Info "Installation Directory: $SCRIPT_DIR"
    Write-Host ""

    try {

    # Download URLs
    $APACHE_URL = "https://www.apachelounge.com/download/VS17/binaries/httpd-2.4.65-250724-Win64-VS17.zip"
    $PHP_URL = "https://windows.php.net/downloads/releases/php-8.3.26-Win32-vs16-x64.zip"
    $MYSQL_URL = "https://archive.mariadb.org/mariadb-11.5.2/winx64-packages/mariadb-11.5.2-winx64.zip"
    $COMPOSER_URL = "https://getcomposer.org/download/latest-stable/composer.phar"
    $VCREDIST_URL = "https://aka.ms/vs/17/release/vc_redist.x64.exe"

    $TEMP_DIR = Join-Path $SCRIPT_DIR "temp_install"
    New-Item -ItemType Directory -Force -Path $TEMP_DIR | Out-Null

    # Check VC++ Redistributable
    Write-Info "`n[1/8] Checking Visual C++ Redistributable..."
    $vcInstalled = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64" -ErrorAction SilentlyContinue
    if (-not $vcInstalled) {
        Write-Warning2 "Visual C++ Redistributable not found. Installing..."
        $vcPath = Join-Path $TEMP_DIR "vc_redist.x64.exe"
        Download-File $VCREDIST_URL $vcPath
        Start-Process -FilePath $vcPath -ArgumentList "/install", "/quiet", "/norestart" -Wait
        Write-Success "Visual C++ Redistributable installed"
    } else {
        Write-Success "Visual C++ Redistributable already installed"
    }

    # Download components
    Write-Info "`n[2/8] Downloading Components..."
    $downloads = @(
        @{Url=$APACHE_URL; Path=Join-Path $TEMP_DIR "apache.zip"},
        @{Url=$PHP_URL; Path=Join-Path $TEMP_DIR "php.zip"},
        @{Url=$MYSQL_URL; Path=Join-Path $TEMP_DIR "mysql.zip"},
        @{Url=$COMPOSER_URL; Path=Join-Path $SCRIPT_DIR "bin\composer\composer.phar"}
    )

    foreach ($download in $downloads) {
        if (-not (Download-File $download.Url $download.Path -SkipIfExists)) {
            throw "Failed to download required component"
        }
    }

    # Extract Apache
    Write-Info "`n[3/8] Installing Apache 2.4..."
    $apacheBinPath = Join-Path $SCRIPT_DIR "bin\apache\bin\httpd.exe"
    if (Test-Path $apacheBinPath) {
        Write-Success "Apache already installed (found httpd.exe), skipping..."
    } else {
        # Remove empty apache directory if it exists
        $apacheDir = Join-Path $SCRIPT_DIR "bin\apache"
        if (Test-Path $apacheDir) {
            Remove-Item -Path $apacheDir -Recurse -Force -ErrorAction SilentlyContinue
        }
        $apacheTempDir = Join-Path $TEMP_DIR "apache_temp"
        if (-not (Extract-Archive (Join-Path $TEMP_DIR "apache.zip") $apacheTempDir)) {
            throw "Failed to extract Apache"
        }

        Write-Info "Looking for Apache directory in: $apacheTempDir"
        $allItems = Get-ChildItem -Path $apacheTempDir -ErrorAction SilentlyContinue
        Write-Info "Found $($allItems.Count) items in extracted folder:"
        foreach ($item in $allItems) {
            Write-Info "  - $($item.Name) (Type: $($item.PSIsContainer))"
        }

        $apacheSourceDir = Get-ChildItem -Path $apacheTempDir -Filter "Apache*" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $apacheSourceDir) {
            Write-Warning2 "No 'Apache*' directory found, trying any directory..."
            $apacheSourceDir = Get-ChildItem -Path $apacheTempDir -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
        }

        if ($apacheSourceDir) {
            Write-Info "Using directory: $($apacheSourceDir.FullName)"
            $destPath = Join-Path $SCRIPT_DIR "bin\apache"
            Copy-Item -Path $apacheSourceDir.FullName -Destination $destPath -Recurse -Force
            Write-Success "Apache installed to: $destPath"
        } else {
            Write-Error2 "No directories found in: $apacheTempDir"
            throw "Apache directory not found after extraction"
        }
    }

    # Extract PHP
    Write-Info "`n[4/8] Installing PHP 8.3..."
    $phpBinPath = Join-Path $SCRIPT_DIR "bin\php\php.exe"
    if (Test-Path $phpBinPath) {
        Write-Success "PHP already installed (found php.exe), skipping..."
    } else {
        # Remove empty php directory if it exists
        $phpDir = Join-Path $SCRIPT_DIR "bin\php"
        if (Test-Path $phpDir) {
            Remove-Item -Path $phpDir -Recurse -Force -ErrorAction SilentlyContinue
        }
        if (-not (Extract-Archive (Join-Path $TEMP_DIR "php.zip") (Join-Path $SCRIPT_DIR "bin\php"))) {
            throw "Failed to extract PHP"
        }
        Write-Success "PHP installed"
    }

    # Extract MySQL/MariaDB
    Write-Info "`n[5/8] Installing MySQL/MariaDB..."
    $mysqlBinPath = Join-Path $SCRIPT_DIR "bin\mysql\bin\mysqld.exe"
    if (Test-Path $mysqlBinPath) {
        Write-Success "MySQL/MariaDB already installed (found mysqld.exe), skipping..."
    } else {
        # Remove empty mysql directory if it exists
        $mysqlDir = Join-Path $SCRIPT_DIR "bin\mysql"
        if (Test-Path $mysqlDir) {
            Remove-Item -Path $mysqlDir -Recurse -Force -ErrorAction SilentlyContinue
        }
        $mysqlTempDir = Join-Path $TEMP_DIR "mysql_temp"
        if (-not (Extract-Archive (Join-Path $TEMP_DIR "mysql.zip") $mysqlTempDir)) {
            throw "Failed to extract MySQL/MariaDB"
        }
        # Try mysql-* first, then mariadb-*, then any directory
        $mysqlSourceDir = Get-ChildItem -Path $mysqlTempDir -Filter "mysql-*" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $mysqlSourceDir) {
            $mysqlSourceDir = Get-ChildItem -Path $mysqlTempDir -Filter "mariadb-*" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
        }
        if (-not $mysqlSourceDir) {
            $mysqlSourceDir = Get-ChildItem -Path $mysqlTempDir -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
        }
        if ($mysqlSourceDir) {
            New-Item -ItemType Directory -Force -Path (Join-Path $SCRIPT_DIR "bin\mysql") | Out-Null
            Copy-Item -Path (Join-Path $mysqlSourceDir.FullName "*") -Destination (Join-Path $SCRIPT_DIR "bin\mysql") -Recurse -Force
            Write-Success "MySQL/MariaDB installed"
        } else {
            throw "MySQL/MariaDB directory not found after extraction"
        }
    }

    # Setup Composer
    Write-Info "`n[6/8] Setting up Composer..."
    $composerBat = @"
@echo off
setlocal
set SCRIPT_DIR=%~dp0
"%SCRIPT_DIR%..\php\php.exe" "%SCRIPT_DIR%composer.phar" %*
"@
    Set-Content -Path (Join-Path $SCRIPT_DIR "bin\composer\composer.bat") -Value $composerBat
    Write-Success "Composer configured"

    # Configure Apache
    Write-Info "`n[7/8] Configuring Apache..."
    Configure-Apache
    Write-Success "Apache configured"

    # Create default localhost vhost
    Write-Info "Creating default localhost vhost..."
    Create-DefaultVhost

    # Configure PHP
    Write-Info "Configuring PHP..."
    Configure-PHP
    Write-Success "PHP configured"

    # Initialize MySQL
    Write-Info "`n[8/8] Initializing MySQL..."
    $mariadbInstall = Join-Path $SCRIPT_DIR "bin\mysql\bin\mariadb-install-db.exe"
    $dataDir = (Join-Path $SCRIPT_DIR "data\mysql") -replace '\\', '/'
    & $mariadbInstall --datadir=$dataDir --password= 2>&1 | Out-Null
    Write-Success "MySQL initialized (root password is empty)"

    # Create MySQL config
    Configure-MySQL

    # Generate SSL
    Write-Info "`nGenerating SSL certificates..."
    try {
        Generate-SSL
    } catch {
        Write-Warning2 "SSL generation failed (non-critical): $($_.Exception.Message)"
        Write-Info "You can generate SSL later using option 9"
    }

    # Install services
    Write-Host ""
    $installServices = Read-Host "Install Windows services now? (Y/N)"
    if ($installServices -eq 'Y' -or $installServices -eq 'y') {
        Install-WindowsServices
    }

    # Cleanup (only remove extracted folders, keep zip files for reuse)
    Write-Info "`nCleaning up temporary extraction folders..."
    Remove-Item -Path (Join-Path $TEMP_DIR "apache_temp") -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path (Join-Path $TEMP_DIR "mysql_temp") -Recurse -Force -ErrorAction SilentlyContinue
    Write-Info "Keeping downloaded zip files for future use"

    Write-Success "`n=========================================="
    Write-Success "  Installation Complete!"
    Write-Success "=========================================="
    Write-Info ""
    Write-Info "Next Steps:"
    Write-Info "  1. Start services (Option 2)"
    Write-Info "  2. Access: http://localhost"
    Write-Info "  3. Create vhosts: http://localhost/vhost-manager/"
    Write-Info "  4. MySQL root password: (empty) - Change it!"
    Write-Host ""

    } catch {
        Write-Error2 "`n=========================================="
        Write-Error2 "  Installation Failed!"
        Write-Error2 "=========================================="
        Write-Error2 "Error: $($_.Exception.Message)"
        Write-Host ""
        Write-Info "Cleaning up temporary folders..."
        Remove-Item -Path (Join-Path $TEMP_DIR "apache_temp") -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -Path (Join-Path $TEMP_DIR "mysql_temp") -Recurse -Force -ErrorAction SilentlyContinue
        Write-Info "Downloaded zip files kept for retry"
        Write-Info "Please check the error and try again."
    }
}

function Get-FileHash-MD5 {
    param($FilePath)
    if (-not (Test-Path $FilePath)) { return $null }
    $md5 = [System.Security.Cryptography.MD5]::Create()
    $stream = [System.IO.File]::OpenRead($FilePath)
    $hash = [System.BitConverter]::ToString($md5.ComputeHash($stream)) -replace '-'
    $stream.Close()
    return $hash
}

function Get-RemoteFileSize {
    param($Url)
    try {
        $request = [System.Net.WebRequest]::Create($Url)
        $request.Method = "HEAD"
        $request.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
        $response = $request.GetResponse()
        $size = $response.ContentLength
        $response.Close()
        return $size
    } catch {
        return -1
    }
}

function Download-File {
    param($Url, $OutputPath, [switch]$SkipIfExists)
    $fileName = Split-Path $OutputPath -Leaf

    # Check if file already exists
    if ($SkipIfExists -and (Test-Path $OutputPath)) {
        Write-Info "Checking existing $fileName..."

        # Get remote file size
        $remoteSize = Get-RemoteFileSize $Url
        $localSize = (Get-Item $OutputPath).Length

        if ($remoteSize -gt 0 -and $localSize -eq $remoteSize) {
            Write-Success "  Using existing $fileName (size matches: $localSize bytes)"
            return $true
        } elseif ($remoteSize -eq -1) {
            # Can't verify remote size, check if file is reasonable size
            if ($localSize -gt 1MB) {
                Write-Warning2 "  Using existing $fileName (cannot verify remote, size: $localSize bytes)"
                return $true
            }
        } else {
            Write-Warning2 "  Size mismatch (local: $localSize, remote: $remoteSize), re-downloading..."
        }
    }

    Write-Info "Downloading $fileName..."
    try {
        # Ensure parent directory exists
        $parentDir = Split-Path $OutputPath -Parent
        if (-not (Test-Path $parentDir)) {
            New-Item -ItemType Directory -Force -Path $parentDir | Out-Null
        }

        $webClient = New-Object System.Net.WebClient
        $webClient.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36")
        $webClient.DownloadFile($Url, $OutputPath)
        Write-Success "  Downloaded: $fileName"
        return $true
    } catch {
        Write-Error2 "  Failed to download: $fileName"
        Write-Error2 "  Error: $_"
        return $false
    }
}

function Extract-Archive {
    param($ZipPath, $DestinationPath)
    $fileName = Split-Path $ZipPath -Leaf
    Write-Info "Extracting $fileName to $DestinationPath..."

    if (-not (Test-Path $ZipPath)) {
        Write-Error2 "  Archive file not found: $ZipPath"
        return $false
    }

    $fileSize = (Get-Item $ZipPath).Length
    Write-Info "  Archive size: $fileSize bytes"

    try {
        # Remove destination if it exists (ExtractToDirectory requires empty or non-existent folder)
        if (Test-Path $DestinationPath) {
            Write-Info "  Removing existing destination folder..."
            Remove-Item -Path $DestinationPath -Recurse -Force -ErrorAction Stop
        }

        # Create destination
        New-Item -ItemType Directory -Force -Path $DestinationPath | Out-Null

        # Use .NET method for extraction
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [System.IO.Compression.ZipFile]::ExtractToDirectory($ZipPath, $DestinationPath)

        Write-Success "  Extracted: $fileName"

        # Verify extraction
        $extractedItems = Get-ChildItem -Path $DestinationPath -ErrorAction SilentlyContinue
        Write-Info "  Extracted $($extractedItems.Count) items"

        if ($extractedItems.Count -eq 0) {
            Write-Error2 "  WARNING: No items found after extraction!"
            return $false
        }

        return $true
    } catch {
        Write-Error2 "  Failed to extract: $fileName"
        Write-Error2 "  Error: $($_.Exception.Message)"
        if ($_.Exception.InnerException) {
            Write-Error2 "  Inner: $($_.Exception.InnerException.Message)"
        }
        return $false
    }
}

function Configure-Apache {
    $apacheDir = Join-Path $SCRIPT_DIR "bin\apache"
    $apacheDirForward = $apacheDir -replace '\\', '/'

    # Configure the original httpd.conf (the one used by Windows service)
    $originalConf = Join-Path $SCRIPT_DIR "bin\apache\conf\httpd.conf"
    $originalContent = Get-Content $originalConf -Raw
    $originalContent = $originalContent -replace 'Define SRVROOT ".*"', "Define SRVROOT `"$apacheDirForward`""

    # Enable required modules
    $originalContent = $originalContent -replace '#LoadModule rewrite_module', 'LoadModule rewrite_module'
    $originalContent = $originalContent -replace '#LoadModule ssl_module', 'LoadModule ssl_module'
    $originalContent = $originalContent -replace '#LoadModule socache_shmcb_module', 'LoadModule socache_shmcb_module'

    # Remove old PHP and vhost includes if they exist
    $originalContent = $originalContent -replace '(?ms)# PHP 8 Module.*?</FilesMatch>\r?\n', ''
    $originalContent = $originalContent -replace '(?ms)# Enable SSL port listening.*?Listen 443\r?\n', ''
    $originalContent = $originalContent -replace '(?ms)# Include virtual host configurations.*?IncludeOptional.*?vhost.*?\.conf.*?\r?\n', ''

    # Add PHP module configuration
    $phpModule = @"

# PHP 8 Module
LoadModule php_module "`${SRVROOT}/../../bin/php/php8apache2_4.dll"
PHPIniDir "`${SRVROOT}/../../bin/php"
AddType application/x-httpd-php .php

<FilesMatch \.php$>
    SetHandler application/x-httpd-php
</FilesMatch>
"@

    # Add SSL Listen directive and vhost includes configuration
    $sslAndVhostConfig = @"

# Enable SSL port listening
Listen 443

# Include virtual host configurations
IncludeOptional "`${SRVROOT}/../../vhost/*.conf"
"@

    $originalContent += $phpModule + $sslAndVhostConfig
    Set-Content -Path $originalConf -Value $originalContent

    # Also create custom config for reference
    Set-Content -Path $APACHE_CONF -Value $originalContent
}

function Configure-PHP {
    $phpIniSrc = Join-Path $SCRIPT_DIR "bin\php\php.ini-development"
    if (Test-Path $phpIniSrc) {
        Copy-Item $phpIniSrc $PHP_INI -Force
        $extDir = (Join-Path $SCRIPT_DIR "bin\php\ext") -replace '\\', '/'
        $phpIni = Get-Content $PHP_INI -Raw
        $phpIni = $phpIni -replace ';extension=curl', 'extension=curl'
        $phpIni = $phpIni -replace ';extension=mbstring', 'extension=mbstring'
        $phpIni = $phpIni -replace ';extension=openssl', 'extension=openssl'
        $phpIni = $phpIni -replace ';extension=pdo_mysql', 'extension=pdo_mysql'
        $phpIni = $phpIni -replace ';extension=mysqli', 'extension=mysqli'
        $phpIni = $phpIni -replace ';extension=fileinfo', 'extension=fileinfo'
        $phpIni = $phpIni -replace ';extension=zip', 'extension=zip'
        $phpIni = $phpIni -replace ';extension=gd', 'extension=gd'
        $phpIni = $phpIni -replace ';extension_dir = "ext"', "extension_dir = `"$extDir`""
        Set-Content -Path $PHP_INI -Value $phpIni
    }
}

function Configure-MySQL {
    $mysqlDir = (Join-Path $SCRIPT_DIR "bin\mysql") -replace '\\', '/'
    $dataDir = (Join-Path $SCRIPT_DIR "data\mysql") -replace '\\', '/'
    $logDir = (Join-Path $SCRIPT_DIR "logs\mysql") -replace '\\', '/'

    $mysqlConf = @"
[mysqld]
basedir=$mysqlDir
datadir=$dataDir
port=3306
bind-address=127.0.0.1

# Performance
max_connections=200
key_buffer_size=16M
max_allowed_packet=16M
thread_stack=192K
thread_cache_size=8

# Logging
log-error=$logDir/error.log
"@
    Set-Content -Path $MYSQL_CONF -Value $mysqlConf
}

# === WINDOWS SERVICES ===
function Install-WindowsServices {
    Request-AdminRights

    Write-Info "`n=========================================="
    Write-Info "  Installing Windows Services"
    Write-Info "=========================================="
    Write-Host ""

    # Check if services are already installed
    $apacheService = Get-Service -Name $APACHE_SERVICE -ErrorAction SilentlyContinue
    $mysqlService = Get-Service -Name $MYSQL_SERVICE -ErrorAction SilentlyContinue

    if ($apacheService -and $mysqlService) {
        Write-Success "Windows services are already installed!"
        Write-Host ""
        Get-Service -Name $APACHE_SERVICE,$MYSQL_SERVICE | Format-Table Name,Status,StartType
        Write-Info "Use option 7 to uninstall and reinstall if needed."
        return
    }

    # Install Apache
    if ($apacheService) {
        Write-Success "[1/2] Apache service already installed"
    } else {
        Write-Info "[1/2] Installing Apache Service..."
        if (-not (Test-Path $APACHE_BIN)) {
            Write-Error2 "Apache executable not found. Please run installation first."
            return
        }

        [Environment]::SetEnvironmentVariable("SRVROOT", (Join-Path $SCRIPT_DIR "bin\apache"), "Machine")
        $process = Start-Process -FilePath $APACHE_BIN -ArgumentList "-k","install","-n",$APACHE_SERVICE,"-f",$APACHE_CONF -NoNewWindow -Wait -PassThru
        if ($process.ExitCode -eq 0) {
            Write-Success "Apache service installed: $APACHE_SERVICE"
            Set-Service -Name $APACHE_SERVICE -StartupType Automatic
            Write-Success "Apache service set to start automatically"
        } else {
            Write-Error2 "Failed to install Apache service"
        }
    }

    # Install MySQL
    if ($mysqlService) {
        Write-Success "`n[2/2] MySQL service already installed"
    } else {
        Write-Info "`n[2/2] Installing MySQL Service..."
        if (-not (Test-Path $MYSQL_BIN)) {
            Write-Error2 "MySQL executable not found. Please run installation first."
            return
        }

        & $MYSQL_BIN --install $MYSQL_SERVICE --defaults-file=$MYSQL_CONF 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "MySQL service installed: $MYSQL_SERVICE"
            Set-Service -Name $MYSQL_SERVICE -StartupType Automatic
            Write-Success "MySQL service set to start automatically"
        } else {
            Write-Error2 "Failed to install MySQL service"
        }
    }

    Write-Success "`n=========================================="
    Write-Success "  Services Installed Successfully!"
    Write-Success "=========================================="
    Write-Info ""
    Write-Info "Installed Services:"
    Write-Info "  - Apache: $APACHE_SERVICE"
    Write-Info "  - MySQL: $MYSQL_SERVICE"
    Write-Host ""
}

function Uninstall-WindowsServices {
    Request-AdminRights

    Write-Info "`nUninstalling WAMP Services..."
    Write-Host ""

    $apacheService = Get-Service -Name $APACHE_SERVICE -ErrorAction SilentlyContinue
    if ($apacheService) {
        Write-Info "Removing Apache service..."
        Stop-Service -Name $APACHE_SERVICE -Force -ErrorAction SilentlyContinue
        & sc.exe delete $APACHE_SERVICE
        Write-Success "  Apache service removed"
    }

    $mysqlService = Get-Service -Name $MYSQL_SERVICE -ErrorAction SilentlyContinue
    if ($mysqlService) {
        Write-Info "Removing MySQL service..."
        Stop-Service -Name $MYSQL_SERVICE -Force -ErrorAction SilentlyContinue
        & sc.exe delete $MYSQL_SERVICE
        Write-Success "  MySQL service removed"
    }

    Write-Success "`nServices uninstalled successfully!"
}

# === VHOST MANAGEMENT ===
function Create-FancyIndex {
    param(
        [string]$Path,
        [string]$Domain
    )

    $indexContent = @"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Index of <?php echo dirname(`$_SERVER['SCRIPT_NAME']); ?></title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 12px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            overflow: hidden;
        }
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
        }
        .header h1 {
            font-size: 28px;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .breadcrumb {
            background: rgba(255,255,255,0.1);
            padding: 12px 20px;
            border-radius: 6px;
            font-size: 14px;
            margin-top: 15px;
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }
        .breadcrumb a {
            color: white;
            text-decoration: none;
            transition: opacity 0.3s;
        }
        .breadcrumb a:hover { opacity: 0.8; }
        .breadcrumb span { opacity: 0.6; }
        .file-list {
            padding: 0;
        }
        .file-item {
            display: flex;
            align-items: center;
            padding: 16px 30px;
            border-bottom: 1px solid #e5e7eb;
            transition: background 0.2s;
            text-decoration: none;
            color: #1f2937;
        }
        .file-item:hover {
            background: #f9fafb;
        }
        .file-icon {
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            margin-right: 16px;
        }
        .folder-icon { color: #fbbf24; }
        .file-icon-default { color: #9ca3af; }
        .file-icon-image { color: #10b981; }
        .file-icon-code { color: #3b82f6; }
        .file-icon-archive { color: #ef4444; }
        .file-icon-pdf { color: #dc2626; }
        .file-info {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .file-name {
            font-weight: 500;
            font-size: 15px;
        }
        .file-meta {
            display: flex;
            gap: 24px;
            color: #6b7280;
            font-size: 13px;
        }
        .file-size, .file-date {
            min-width: 100px;
        }
        .empty-state {
            text-align: center;
            padding: 60px 30px;
            color: #6b7280;
        }
        .empty-state i {
            font-size: 64px;
            margin-bottom: 20px;
            opacity: 0.3;
        }
        .stats {
            background: #f9fafb;
            padding: 20px 30px;
            border-top: 1px solid #e5e7eb;
            color: #6b7280;
            font-size: 14px;
            display: flex;
            justify-content: space-between;
        }
        @media (max-width: 768px) {
            .file-meta { display: none; }
            .file-item { padding: 12px 20px; }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>
                <i class="fas fa-folder-open"></i>
                Directory Index
            </h1>
            <div class="breadcrumb">
                <?php
                // Get the actual browsed path from REQUEST_URI
                `$browsedPath = parse_url(`$_SERVER['REQUEST_URI'], PHP_URL_PATH);
                `$browsedPath = rtrim(`$browsedPath, '/');

                // If we're viewing index.php directly, remove it from path
                if (basename(`$browsedPath) == 'index.php') {
                    `$browsedPath = dirname(`$browsedPath);
                }

                `$parts = array_filter(explode('/', `$browsedPath));
                `$current = '';

                echo '<a href="/"><i class="fas fa-home"></i> Home</a>';

                foreach (`$parts as `$part) {
                    if (empty(`$part)) continue;
                    `$current .= '/' . `$part;
                    echo '<span>/</span>';
                    echo '<a href="' . `$current . '/">' . htmlspecialchars(`$part) . '</a>';
                }
                ?>
            </div>
        </div>

        <div class="file-list">
            <?php
            // Get the requested directory from URL
            `$requestUri = parse_url(`$_SERVER['REQUEST_URI'], PHP_URL_PATH);
            `$docRoot = `$_SERVER['DOCUMENT_ROOT'];
            `$requestedPath = `$docRoot . `$requestUri;

            // If the path ends with index.php, get its directory
            if (basename(`$requestedPath) == 'index.php') {
                `$dir = dirname(`$requestedPath);
            } else {
                `$dir = is_dir(`$requestedPath) ? `$requestedPath : dirname(`$requestedPath);
            }

            `$currentPath = `$requestUri;
            `$items = scandir(`$dir);
            `$files = [];
            `$folders = [];
            `$totalSize = 0;

            foreach (`$items as `$item) {
                if (`$item == '.' || `$item == 'index.php' || `$item == '.htaccess') continue;

                `$fullPath = `$dir . '/' . `$item;
                `$isDir = is_dir(`$fullPath);

                `$itemData = [
                    'name' => `$item,
                    'path' => `$fullPath,
                    'size' => `$isDir ? 0 : filesize(`$fullPath),
                    'date' => filemtime(`$fullPath),
                    'isDir' => `$isDir
                ];

                if (`$isDir) {
                    `$folders[] = `$itemData;
                } else {
                    `$files[] = `$itemData;
                    `$totalSize += `$itemData['size'];
                }
            }

            // Sort: folders first, then files
            usort(`$folders, function(`$a, `$b) { return strcasecmp(`$a['name'], `$b['name']); });
            usort(`$files, function(`$a, `$b) { return strcasecmp(`$a['name'], `$b['name']); });
            `$allItems = array_merge(`$folders, `$files);

            function getFileIcon(`$filename, `$isDir) {
                if (`$isDir) return '<i class="fas fa-folder folder-icon"></i>';

                `$ext = strtolower(pathinfo(`$filename, PATHINFO_EXTENSION));

                `$icons = [
                    'jpg' => '<i class="fas fa-file-image file-icon-image"></i>',
                    'jpeg' => '<i class="fas fa-file-image file-icon-image"></i>',
                    'png' => '<i class="fas fa-file-image file-icon-image"></i>',
                    'gif' => '<i class="fas fa-file-image file-icon-image"></i>',
                    'svg' => '<i class="fas fa-file-image file-icon-image"></i>',
                    'php' => '<i class="fas fa-file-code file-icon-code"></i>',
                    'html' => '<i class="fas fa-file-code file-icon-code"></i>',
                    'css' => '<i class="fas fa-file-code file-icon-code"></i>',
                    'js' => '<i class="fas fa-file-code file-icon-code"></i>',
                    'json' => '<i class="fas fa-file-code file-icon-code"></i>',
                    'xml' => '<i class="fas fa-file-code file-icon-code"></i>',
                    'zip' => '<i class="fas fa-file-archive file-icon-archive"></i>',
                    'rar' => '<i class="fas fa-file-archive file-icon-archive"></i>',
                    'tar' => '<i class="fas fa-file-archive file-icon-archive"></i>',
                    'gz' => '<i class="fas fa-file-archive file-icon-archive"></i>',
                    'pdf' => '<i class="fas fa-file-pdf file-icon-pdf"></i>',
                    'doc' => '<i class="fas fa-file-word file-icon-code"></i>',
                    'docx' => '<i class="fas fa-file-word file-icon-code"></i>',
                    'xls' => '<i class="fas fa-file-excel file-icon-code"></i>',
                    'xlsx' => '<i class="fas fa-file-excel file-icon-code"></i>',
                ];

                return `$icons[`$ext] ?? '<i class="fas fa-file file-icon-default"></i>';
            }

            function formatSize(`$bytes) {
                if (`$bytes == 0) return '-';
                `$units = ['B', 'KB', 'MB', 'GB'];
                `$i = floor(log(`$bytes, 1024));
                return round(`$bytes / pow(1024, `$i), 2) . ' ' . `$units[`$i];
            }

            if (count(`$allItems) == 0) {
                echo '<div class="empty-state">';
                echo '<i class="fas fa-folder-open"></i>';
                echo '<p>This directory is empty</p>';
                echo '</div>';
            } else {
                // Parent directory link
                if (`$currentPath != '/' && `$currentPath != '') {
                    echo '<a href="../" class="file-item">';
                    echo '<div class="file-icon"><i class="fas fa-level-up-alt folder-icon"></i></div>';
                    echo '<div class="file-info">';
                    echo '<div class="file-name">..</div>';
                    echo '<div class="file-meta"><span>Parent Directory</span></div>';
                    echo '</div>';
                    echo '</a>';
                }

                foreach (`$allItems as `$item) {
                    `$link = `$item['isDir'] ? `$item['name'] . '/' : `$item['name'];
                    echo '<a href="' . htmlspecialchars(`$link) . '" class="file-item">';
                    echo '<div class="file-icon">' . getFileIcon(`$item['name'], `$item['isDir']) . '</div>';
                    echo '<div class="file-info">';
                    echo '<div class="file-name">' . htmlspecialchars(`$item['name']) . '</div>';
                    echo '<div class="file-meta">';
                    echo '<span class="file-size">' . formatSize(`$item['size']) . '</span>';
                    echo '<span class="file-date">' . date('M d, Y H:i', `$item['date']) . '</span>';
                    echo '</div>';
                    echo '</div>';
                    echo '</a>';
                }
            }
            ?>
        </div>

        <div class="stats">
            <span><?php echo count(`$folders); ?> folders, <?php echo count(`$files); ?> files</span>
            <span>Total: <?php echo formatSize(`$totalSize); ?></span>
        </div>
    </div>
</body>
</html>
"@

    Set-Content -Path (Join-Path $Path "index.php") -Value $indexContent
}

function Create-DefaultVhost {
    $vhostDir = Join-Path $SCRIPT_DIR "vhost"
    New-Item -ItemType Directory -Force -Path $vhostDir | Out-Null

    $localhostConf = @"
# Default Virtual Host
# This is the main virtual host that responds to http://localhost

<VirtualHost *:80>
    ServerName localhost
    DocumentRoot "D:/workspace/www"

    <Directory "D:/workspace/www">
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
        DirectoryIndex index.php index.html
    </Directory>

    # Error and access logs
    ErrorLog "`${SRVROOT}/../../logs/apache/error.log"
    CustomLog "`${SRVROOT}/../../logs/apache/access.log" common
</VirtualHost>
"@

    Set-Content -Path (Join-Path $vhostDir "000-localhost.conf") -Value $localhostConf
    Write-Success "Default localhost vhost created"
}

function Add-Vhost {
    Request-AdminRights

    Write-Title "`n=========================================="
    Write-Title "  Add New Virtual Host"
    Write-Title "=========================================="
    Write-Host ""

    # Get domain name
    $domain = Read-Host "Enter local domain (e.g., mysite.local)"
    if ([string]::IsNullOrWhiteSpace($domain)) {
        Write-Error2 "Domain name is required!"
        return
    }

    # Get document root
    Write-Host ""
    Write-Info "Document Root Path (relative to D:\workspace\www or absolute)"
    Write-Info "Examples: mysite, D:\projects\mysite"
    $docRoot = Read-Host "Enter document root"
    if ([string]::IsNullOrWhiteSpace($docRoot)) {
        Write-Error2 "Document root is required!"
        return
    }

    # Handle relative vs absolute paths
    if (-not ([System.IO.Path]::IsPathRooted($docRoot))) {
        $docRoot = Join-Path "D:\workspace\www" $docRoot
    }
    $docRoot = $docRoot -replace '\\', '/'

    # Create directory if it doesn't exist
    $dirCreated = $false
    if (-not (Test-Path $docRoot)) {
        Write-Host ""
        $createDir = Read-Host "Directory doesn't exist. Create it? (Y/N)"
        if ($createDir -eq 'Y' -or $createDir -eq 'y') {
            New-Item -ItemType Directory -Force -Path $docRoot | Out-Null
            Write-Success "Directory created: $docRoot"
            $dirCreated = $true
        } else {
            Write-Error2 "Cannot create vhost without document root!"
            return
        }
    }

    # Check if index file exists, if not create fancy index
    $indexFiles = @("index.php", "index.html", "index.htm")
    $hasIndex = $false
    foreach ($indexFile in $indexFiles) {
        if (Test-Path (Join-Path $docRoot $indexFile)) {
            $hasIndex = $true
            break
        }
    }

    if (-not $hasIndex) {
        Write-Info "No index file found. Creating fancy directory listing..."
        Create-FancyIndex -Path $docRoot -Domain $domain
        Write-Success "Fancy directory index created"
    }

    # Ask about SSL
    Write-Host ""
    $addSSL = Read-Host "Enable SSL/HTTPS for this vhost? (Y/N)"
    $useSSL = ($addSSL -eq 'Y' -or $addSSL -eq 'y')

    # Create vhost configuration
    $vhostDir = Join-Path $SCRIPT_DIR "vhost"
    New-Item -ItemType Directory -Force -Path $vhostDir | Out-Null

    $vhostConf = @"
# Virtual Host for $domain

<VirtualHost *:80>
    ServerName $domain
    ServerAlias www.$domain
    DocumentRoot "$docRoot"

    <Directory "$docRoot">
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
        DirectoryIndex index.php index.html
    </Directory>

    ErrorLog "`${SRVROOT}/../../logs/apache/${domain}-error.log"
    CustomLog "`${SRVROOT}/../../logs/apache/${domain}-access.log" common
</VirtualHost>
"@

    # Add SSL configuration if requested
    if ($useSSL) {
        # Ensure SSL certificates exist
        $sslCert = Join-Path $SSL_DIR "server.crt"
        $sslKey = Join-Path $SSL_DIR "server.key"

        if (-not (Test-Path $sslCert) -or -not (Test-Path $sslKey)) {
            Write-Info "Generating SSL certificates..."
            Generate-SSL
        }

        $sslConf = @"

# SSL Configuration for $domain
<VirtualHost *:443>
    ServerName $domain
    ServerAlias www.$domain
    DocumentRoot "$docRoot"

    SSLEngine on
    SSLCertificateFile "`${SRVROOT}/../../config/ssl/server.crt"
    SSLCertificateKeyFile "`${SRVROOT}/../../config/ssl/server.key"

    <Directory "$docRoot">
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
        DirectoryIndex index.php index.html
    </Directory>

    ErrorLog "`${SRVROOT}/../../logs/apache/${domain}-ssl-error.log"
    CustomLog "`${SRVROOT}/../../logs/apache/${domain}-ssl-access.log" common
</VirtualHost>
"@
        $vhostConf += $sslConf
    }

    # Save vhost configuration
    $vhostFile = Join-Path $vhostDir "$domain.conf"
    Set-Content -Path $vhostFile -Value $vhostConf
    Write-Success "`nVhost configuration created: $vhostFile"

    # Add to hosts file
    Write-Info "`nAdding $domain to hosts file..."
    $hostsPath = "C:\Windows\System32\drivers\etc\hosts"
    $hostsContent = Get-Content $hostsPath -Raw

    if ($hostsContent -notmatch [regex]::Escape($domain)) {
        Add-Content -Path $hostsPath -Value "`n127.0.0.1 $domain" -Force
        Write-Success "Added $domain to hosts file"
    } else {
        Write-Warning2 "$domain already exists in hosts file"
    }

    # Test Apache config
    Write-Info "`nTesting Apache configuration..."
    $null = & $APACHE_BIN -t 2>&1

    if ($LASTEXITCODE -eq 0) {
        Write-Success "Apache configuration is valid!"

        # Restart Apache safely
        Write-Info "`nRestarting Apache to apply changes..."
        $apacheService = Get-Service -Name $APACHE_SERVICE -ErrorAction SilentlyContinue
        if ($apacheService) {
            if ($apacheService.Status -eq 'Running') {
                Restart-Service -Name $APACHE_SERVICE -Force -ErrorAction SilentlyContinue
                Start-Sleep -Seconds 2
                $newStatus = (Get-Service -Name $APACHE_SERVICE).Status
                if ($newStatus -eq 'Running') {
                    Write-Success "Apache restarted successfully!"
                } else {
                    Write-Warning2 "Apache failed to restart. Please check configuration and restart manually."
                }
            } else {
                Start-Service -Name $APACHE_SERVICE -ErrorAction SilentlyContinue
                Start-Sleep -Seconds 2
                if ((Get-Service -Name $APACHE_SERVICE).Status -eq 'Running') {
                    Write-Success "Apache started successfully!"
                } else {
                    Write-Warning2 "Apache failed to start. Please check configuration and start manually."
                }
            }
        } else {
            Write-Warning2 "Apache service not installed. Start Apache manually to apply changes."
        }

        Write-Success "`n=========================================="
        Write-Success "  Virtual Host Created Successfully!"
        Write-Success "=========================================="
        Write-Info ""
        Write-Info "Access your site at:"
        Write-Info "  http://$domain"
        if ($useSSL) {
            Write-Info "  https://$domain"
        }
        Write-Info ""
        Write-Info "Document Root: $docRoot"
    } else {
        Write-Error2 "`nApache configuration has errors:"
        Write-Error2 $testResult
        Write-Error2 "`nVhost file created but not activated. Fix errors and restart Apache manually."
    }
}

function Remove-Vhost {
    Request-AdminRights

    Write-Title "`n=========================================="
    Write-Title "  Remove Virtual Host"
    Write-Title "=========================================="
    Write-Host ""

    $vhostDir = Join-Path $SCRIPT_DIR "vhost"
    $vhosts = Get-ChildItem -Path $vhostDir -Filter "*.conf" | Where-Object { $_.Name -ne "000-localhost.conf" }

    if ($vhosts.Count -eq 0) {
        Write-Warning2 "No virtual hosts found to remove (000-localhost.conf is protected)"
        return
    }

    Write-Info "Available Virtual Hosts:"
    Write-Host ""
    for ($i = 0; $i -lt $vhosts.Count; $i++) {
        $vhostContent = Get-Content $vhosts[$i].FullName -Raw
        $serverName = if ($vhostContent -match 'ServerName\s+([^\s]+)') { $matches[1] } else { "Unknown" }
        $docRoot = if ($vhostContent -match 'DocumentRoot\s+"([^"]+)"') { $matches[1] } else { "Unknown" }

        Write-Host " [$($i + 1)]" -ForegroundColor Cyan -NoNewline
        Write-Host " $serverName" -ForegroundColor White
        Write-Host "     File: $($vhosts[$i].Name)" -ForegroundColor Gray
        Write-Host "     DocumentRoot: $docRoot" -ForegroundColor Gray
        Write-Host ""
    }

    $choice = Read-Host "Enter number to remove (0 to cancel)"

    if ($choice -eq "0" -or [string]::IsNullOrWhiteSpace($choice)) {
        Write-Info "Cancelled"
        return
    }

    $index = [int]$choice - 1
    if ($index -lt 0 -or $index -ge $vhosts.Count) {
        Write-Error2 "Invalid selection!"
        return
    }

    $selectedVhost = $vhosts[$index]
    $vhostContent = Get-Content $selectedVhost.FullName -Raw
    $serverName = if ($vhostContent -match 'ServerName\s+([^\s]+)') { $matches[1] } else { "Unknown" }

    Write-Host ""
    Write-Warning2 "You are about to remove: $serverName"
    Write-Info "Configuration file: $($selectedVhost.Name)"
    Write-Info "Note: Document root directory will NOT be deleted"
    Write-Host ""

    $confirm = Read-Host "Are you sure? (Y/N)"
    if ($confirm -ne 'Y' -and $confirm -ne 'y') {
        Write-Info "Cancelled"
        return
    }

    # Remove vhost configuration file
    Remove-Item -Path $selectedVhost.FullName -Force
    Write-Success "Vhost configuration removed: $($selectedVhost.Name)"

    # Remove from hosts file
    Write-Info "Removing $serverName from hosts file..."
    $hostsPath = "C:\Windows\System32\drivers\etc\hosts"
    $hostsContent = Get-Content $hostsPath
    $newHostsContent = $hostsContent | Where-Object { $_ -notmatch [regex]::Escape($serverName) }
    Set-Content -Path $hostsPath -Value $newHostsContent -Force
    Write-Success "Removed $serverName from hosts file"

    # Test Apache config
    Write-Info "`nTesting Apache configuration..."
    $null = & $APACHE_BIN -t 2>&1

    if ($LASTEXITCODE -eq 0) {
        Write-Success "Apache configuration is valid!"

        # Restart Apache safely
        Write-Info "`nRestarting Apache to apply changes..."
        $apacheService = Get-Service -Name $APACHE_SERVICE -ErrorAction SilentlyContinue
        if ($apacheService) {
            if ($apacheService.Status -eq 'Running') {
                Restart-Service -Name $APACHE_SERVICE -Force -ErrorAction SilentlyContinue
                Start-Sleep -Seconds 2
                $newStatus = (Get-Service -Name $APACHE_SERVICE).Status
                if ($newStatus -eq 'Running') {
                    Write-Success "Apache restarted successfully!"
                } else {
                    Write-Warning2 "Apache failed to restart. Please check configuration and restart manually."
                }
            } else {
                Start-Service -Name $APACHE_SERVICE -ErrorAction SilentlyContinue
                Start-Sleep -Seconds 2
                if ((Get-Service -Name $APACHE_SERVICE).Status -eq 'Running') {
                    Write-Success "Apache started successfully!"
                } else {
                    Write-Warning2 "Apache failed to start. Please check configuration and start manually."
                }
            }
        } else {
            Write-Warning2 "Apache service not installed. Start Apache manually to apply changes."
        }

        Write-Success "`n=========================================="
        Write-Success "  Virtual Host Removed Successfully!"
        Write-Success "=========================================="
        Write-Info ""
        Write-Info "Removed: $serverName"
        Write-Info "Configuration file deleted"
        Write-Info "Hosts file entry removed"
        Write-Info "Document root directory preserved"
    } else {
        Write-Error2 "`nApache configuration has errors:"
        Write-Error2 $testResult
    }
}

# === SSL ===
function Generate-SSL {
    Write-Info "`nGenerating SSL certificates..."

    if (-not (Test-Path $SSL_DIR)) {
        New-Item -ItemType Directory -Force -Path $SSL_DIR | Out-Null
    }

    # Try to find OpenSSL
    $opensslPaths = @(
        "C:\Program Files\Git\usr\bin\openssl.exe",
        "C:\Program Files (x86)\Git\usr\bin\openssl.exe",
        (Get-Command openssl -ErrorAction SilentlyContinue).Source
    )

    $opensslPath = $null
    foreach ($path in $opensslPaths) {
        if ($path -and (Test-Path $path)) {
            $opensslPath = $path
            break
        }
    }

    if ($opensslPath) {
        Write-Info "Using OpenSSL: $opensslPath"
        $keyPath = Join-Path $SSL_DIR "server.key"
        $csrPath = Join-Path $SSL_DIR "server.csr"
        $certPath = Join-Path $SSL_DIR "server.crt"

        & $opensslPath genrsa -out $keyPath 2048 2>&1 | Out-Null
        & $opensslPath req -new -key $keyPath -out $csrPath -subj "/C=US/ST=State/L=City/O=Organization/CN=localhost" 2>&1 | Out-Null
        & $opensslPath x509 -req -days 3650 -in $csrPath -signkey $keyPath -out $certPath 2>&1 | Out-Null
        Remove-Item $csrPath -Force

        Write-Success "SSL Certificate generated:"
        Write-Info "  Certificate: $certPath"
        Write-Info "  Private Key: $keyPath"
    } else {
        Write-Warning2 "OpenSSL not found. Using PowerShell certificate..."
        $cert = New-SelfSignedCertificate `
            -DnsName "localhost", "*.localhost", "127.0.0.1" `
            -CertStoreLocation "Cert:\LocalMachine\My" `
            -KeyAlgorithm RSA `
            -KeyLength 2048 `
            -NotAfter (Get-Date).AddYears(10) `
            -FriendlyName "Portable WAMP SSL Certificate"

        $certPath = Join-Path $SSL_DIR "server.crt"
        $certBytes = $cert.Export([System.Security.Cryptography.X509Certificates.X509ContentType]::Cert)
        $certPem = "-----BEGIN CERTIFICATE-----`n"
        $certPem += [Convert]::ToBase64String($certBytes, [System.Base64FormattingOptions]::InsertLineBreaks)
        $certPem += "`n-----END CERTIFICATE-----"
        Set-Content -Path $certPath -Value $certPem

        Remove-Item -Path "Cert:\LocalMachine\My\$($cert.Thumbprint)" -Force
        Write-Success "Certificate created at: $certPath"
    }

    # Create SSL vhost
    $sslVhostConf = @"
# SSL Configuration for HTTPS
Listen 443

<VirtualHost _default_:443>
    DocumentRoot "`${SRVROOT}/../../workspace/www"
    ServerName localhost:443

    SSLEngine on
    SSLCertificateFile "`${SRVROOT}/../../config/ssl/server.crt"
    SSLCertificateKeyFile "`${SRVROOT}/../../config/ssl/server.key"

    <Directory "`${SRVROOT}/../../workspace/www">
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog "`${SRVROOT}/../../logs/apache/ssl_error.log"
    CustomLog "`${SRVROOT}/../../logs/apache/ssl_access.log" common
</VirtualHost>
"@

    $vhostDir = Join-Path $SCRIPT_DIR "config\apache\vhosts"
    New-Item -ItemType Directory -Force -Path $vhostDir | Out-Null
    Set-Content -Path (Join-Path $vhostDir "default-ssl.conf") -Value $sslVhostConf
    Write-Success "SSL virtual host configuration created"
}

# === UTILITIES ===

function Test-ApacheConfig {
    if (-not (Test-Path $APACHE_BIN)) {
        Write-Error2 "`nApache not found. Please install first."
        return
    }

    Write-Info "`nTesting Apache configuration..."
    Write-Host ""
    $result = & $APACHE_BIN -t 2>&1

    if ($LASTEXITCODE -eq 0) {
        Write-Success "Syntax OK"
        Write-Success "`nConfiguration is valid!"
    } else {
        Write-Error2 "Configuration has errors:"
        Write-Host $result -ForegroundColor Red
    }
}

# === MAIN LOOP ===
function Start-Manager {
    while ($true) {
        Show-MainMenu
        $choice = Read-Host "Select option"

        switch ($choice) {
            "1" { Install-WAMPStack; Pause-Prompt }
            "2" { Install-WindowsServices; Pause-Prompt }
            "3" { Uninstall-WindowsServices; Pause-Prompt }
            "4" { Add-Vhost; Pause-Prompt }
            "5" { Remove-Vhost; Pause-Prompt }
            "0" {
                Write-Success "`nGoodbye!"
                exit
            }
            default {
                Write-Error2 "`nInvalid option. Please try again."
                Start-Sleep -Seconds 1
            }
        }
    }
}

# === START ===
Start-Manager

