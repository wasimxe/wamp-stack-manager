# Portable WAMP Stack - Complete Documentation

A fully portable Windows Apache, MySQL, PHP stack with Laravel support. Everything is configured with relative paths - no drive letters in configurations, making it easy to move between drives or systems.

---

## Table of Contents

1. [Quick Start](#quick-start)
2. [Features](#features)
3. [Installation](#installation)
4. [Daily Usage](#daily-usage)
5. [Creating Websites](#creating-websites)
6. [Virtual Host Management](#virtual-host-management)
7. [Laravel Projects](#laravel-projects)
8. [MySQL Database](#mysql-database)
9. [Configuration](#configuration)
10. [Project Structure](#project-structure)
11. [Management Commands](#management-commands)
12. [Troubleshooting](#troubleshooting)
13. [Portability](#portability)
14. [Security](#security)
15. [Performance Tuning](#performance-tuning)

---

## Quick Start

### Installation (Using PowerShell Manager)

**Step 1: Run the Manager**
```powershell
# Run as Administrator:
.\wamp-manager.ps1
```

**Step 2: Install WAMP Stack**
- Select option `1. Install WAMP Stack`
- Wait 5-10 minutes for download and configuration
- When prompted, choose `Y` to install Windows services

**Step 3: Test**
```
Open browser: http://localhost
```

**Done!** You should see a fancy directory listing.

### Important URLs

| Purpose | URL |
|---------|-----|
| Homepage | http://localhost |
| Vhost Manager | http://localhost/vhost-manager/ |
| HTTPS | https://localhost |
| PHP Info | http://localhost/?phpinfo=1 |

### Important Locations

| What | Where |
|------|-------|
| Your websites | `workspace\www\` |
| Apache config | `config\apache\httpd.conf` |
| PHP config | `bin\php\php.ini` |
| MySQL config | `config\mysql\my.ini` |
| Virtual hosts | `vhost\*.conf` |
| Error logs | `logs\apache\error.log` |

---

## Features

- **Apache 2.4** - Web server with SSL support
- **PHP 8.3** - With curl and all essential extensions enabled
- **MySQL 8.0** - Database server
- **Composer** - PHP dependency manager
- **Laravel** - Quick Laravel project setup
- **Self-signed SSL certificates** - HTTPS support out of the box
- **Dynamic Virtual Hosts** - Create vhosts without restarting Apache
- **Windows Services** - Run Apache and MySQL as services
- **100% Portable** - No drive letters in configs, works on any drive

---

## Installation

### Pre-Installation Checklist

- [ ] Windows 10/11 or Windows Server 2016+
- [ ] Administrator access available
- [ ] Internet connection active
- [ ] At least 2GB free disk space
- [ ] Ports 80, 443, and 3306 available (or willing to change them)

### Installation Steps

1. **Extract files** to desired location (e.g., `D:\waserver`)
2. **Right-click `INSTALL.bat`** → "Run as Administrator"
   - OR: Open PowerShell as Admin and run `.\install.ps1`
3. Wait 5-10 minutes while it:
   - Downloads Apache, PHP, MySQL, and Composer
   - Configures everything with relative paths
   - Generates SSL certificates
   - Creates management scripts
   - Installs Windows services

### Post-Installation Verification

1. **Check services**:
   ```powershell
   .\status.ps1
   ```

2. **Test web server**: http://localhost

3. **Test PHP**: http://localhost/?phpinfo=1

4. **Test HTTPS**: https://localhost

5. **Test MySQL**:
   ```bash
   .\bin\mysql\bin\mysql.exe -u root
   ```

---

## Daily Usage

### Starting Your Development Session

```powershell
# Option A: Double-click
START.bat

# Option B: PowerShell
.\start-servers.ps1

# Option C: Windows Services
Start-Service WAMPApache
Start-Service WAMPMySQL
```

### Stopping After Work

```powershell
# Option A: Double-click
STOP.bat

# Option B: PowerShell
.\stop-servers.ps1
```

### Checking Status

```powershell
.\status.ps1
```

---

## Creating Websites

### Option 1: Simple PHP Site

1. Create folder: `workspace\www\mysite`
2. Create file: `workspace\www\mysite\index.php`
   ```php
   <?php
   echo "Hello, World!";
   ?>
   ```
3. Visit: http://localhost/mysite/

### Option 2: Custom Domain with Virtual Host

**Using Web Interface (Recommended):**

1. Visit: http://localhost/vhost-manager/
2. Fill form:
   - Server Name: `mysite.local`
   - Document Root: `mysite`
   - Enable SSL: ✓ (optional)
3. Click "Create Virtual Host"
4. Edit hosts file as Administrator: `C:\Windows\System32\drivers\etc\hosts`
   ```
   127.0.0.1 mysite.local
   ```
5. Visit: http://mysite.local

---

## WAMP Manager (PowerShell)

### Main Menu

Run `.\wamp-manager.ps1` as Administrator to access:

```
1. Install WAMP Stack       - Download and configure Apache, PHP, MySQL
2. Install Windows Services - Set up Apache and MySQL as Windows services
3. Uninstall Windows Services - Remove Windows services
4. Add Virtual Host         - Create new virtual host with automatic configuration
5. Remove Virtual Host      - Remove existing virtual hosts
0. Exit
```

### Adding Virtual Hosts via Manager

1. Run `.\wamp-manager.ps1` as Administrator
2. Select option `4. Add Virtual Host`
3. Enter domain name (e.g., `mysite.local`)
4. Enter document root (e.g., `mysite` or `D:\projects\mysite`)
   - Relative paths are relative to `D:\workspace\www`
   - Absolute paths are used as-is
5. Choose SSL support (Y/N)
6. Manager will automatically:
   - Create document root directory if needed
   - Generate fancy directory index if no index file exists
   - Create vhost configuration
   - Add to hosts file
   - Generate SSL certificates (if SSL enabled)
   - Test Apache configuration
   - Restart Apache

### Removing Virtual Hosts via Manager

1. Run `.\wamp-manager.ps1` as Administrator
2. Select option `5. Remove Virtual Host`
3. Choose from list of available vhosts
4. Confirm deletion
5. Manager will automatically:
   - Remove vhost configuration file
   - Remove from hosts file
   - Test Apache configuration
   - Restart Apache

**Note:** Document root directory is preserved when removing vhosts.

---

## Fancy Directory Indexing

### Automatic Generation

When creating a virtual host without an index file, the manager automatically generates a beautiful directory listing page with:

- **Modern gradient design** (purple/blue theme)
- **Font Awesome icons** for different file types (folders, images, code, archives, PDFs)
- **Breadcrumb navigation** (like Windows Explorer) - click any directory in the path to navigate
- **File information** - size and modification date
- **Folder/file sorting** - folders first, then files, alphabetically
- **Parent directory navigation** (`..` link)
- **Empty state handling** - shows message when directory is empty
- **Mobile responsive** design

### How It Works

1. Manager checks if `index.php`, `index.html`, or `index.htm` exists
2. If none found, creates `index.php` with fancy directory listing
3. The index.php dynamically displays contents of its directory
4. Works for subdirectories automatically (copy index.php to subdirectory)

### Subdirectory Navigation

To enable fancy indexing in subdirectories:

1. Copy the root `index.php` to any subdirectory
2. `.htaccess` rules automatically handle routing
3. Breadcrumb navigation updates based on current location

**Example:**
```powershell
# Enable fancy index for a subdirectory
Copy-Item D:\workspace\www\index.php D:\workspace\www\myproject\index.php
```

### Customization

Edit `index.php` to customize:
- Colors and styling (CSS section)
- File type icons (getFileIcon function)
- Excluded files/folders (foreach loop with skip conditions)

---

## Virtual Host Management

### Method 1: PowerShell Manager (Recommended)

Use the integrated WAMP Manager as described above.

### Method 2: Manual Configuration

Create a file in `vhost/mysite.conf`:

```apache
<VirtualHost *:80>
    ServerName mysite.local
    DocumentRoot "${SRVROOT}/../../workspace/www/mysite"

    <Directory "${SRVROOT}/../../workspace/www/mysite">
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
```

Reload Apache: `.\restart-servers.ps1`

### Editing Hosts File

**Location:**
```
C:\Windows\System32\drivers\etc\hosts
```

**How to Edit:**
1. Open Notepad as Administrator
2. File → Open → Navigate to `C:\Windows\System32\drivers\etc\`
3. Change file type filter to "All Files (*.*)"
4. Select `hosts` and open
5. Add line at bottom:
   ```
   127.0.0.1 mysite.local
   127.0.0.1 anotherdomain.local
   ```
6. Save and close

---

## Laravel Projects

### Create New Laravel Project

```powershell
.\scripts\install-laravel.ps1 -ProjectName "myblog"
```

This will:
- Create Laravel project in `workspace/www/myblog`
- Set proper permissions
- Generate application key
- Provide vhost setup instructions

### Complete Laravel Setup Workflow

**Step 1: Create Laravel Project**
```powershell
.\scripts\install-laravel.ps1 -ProjectName "myblog"
```

**Step 2: Create Virtual Host**
Visit http://localhost/vhost-manager/
- Server Name: `myblog.local`
- Document Root: `myblog\public`
- Enable SSL: ✓

**Step 3: Edit Hosts File**
Add to `C:\Windows\System32\drivers\etc\hosts`:
```
127.0.0.1 myblog.local
```

**Step 4: Configure Database**
Edit `workspace\www\myblog\.env`:
```env
DB_DATABASE=myblog
DB_USERNAME=root
DB_PASSWORD=
```

**Step 5: Create Database**
```bash
.\bin\mysql\bin\mysql.exe -u root -e "CREATE DATABASE myblog;"
```

**Step 6: Run Migrations**
```bash
cd workspace\www\myblog
..\..\waserver\bin\php\php.exe artisan migrate
```

**Step 7: Visit Your Site**
Open browser: http://myblog.local

---

## MySQL Database

### Connect to MySQL

```bash
.\bin\mysql\bin\mysql.exe -u root
```

### Change Root Password (Important!)

```bash
.\bin\mysql\bin\mysqladmin.exe -u root password "YourNewPassword123"
```

Then update your Laravel `.env` files:
```env
DB_PASSWORD=YourNewPassword123
```

### Create Database

```sql
CREATE DATABASE myproject;
SHOW DATABASES;
EXIT;
```

### Backup Database

```bash
.\bin\mysql\bin\mysqldump.exe -u root -p myproject > backup.sql
```

### Restore Database

```bash
.\bin\mysql\bin\mysql.exe -u root -p myproject < backup.sql
```

### MySQL Commands Reference

```bash
# Connect
.\bin\mysql\bin\mysql.exe -u root

# Set password
.\bin\mysql\bin\mysqladmin.exe -u root password "newpass"

# Backup
.\bin\mysql\bin\mysqldump.exe -u root database_name > backup.sql

# Backup all databases
.\bin\mysql\bin\mysqldump.exe -u root --all-databases > backup.sql
```

---

## Configuration

### PHP Configuration

Edit `bin/php/php.ini` to enable/disable extensions or change settings.

**Enabled extensions by default:**
- curl
- mbstring
- openssl
- pdo_mysql
- mysqli
- fileinfo
- zip
- gd

**Common settings to adjust:**
```ini
memory_limit = 256M
max_execution_time = 300
upload_max_filesize = 64M
post_max_size = 64M
```

**Enable an extension:**
Find the extension and remove `;`:
```ini
;extension=gd
```
Change to:
```ini
extension=gd
```

Restart Apache: `.\restart-servers.ps1`

### Apache Configuration

Edit `config/apache/httpd.conf` for Apache settings.

**Enabled modules by default:**
- mod_rewrite (for Laravel/friendly URLs)
- mod_ssl (for HTTPS)
- php_module (PHP support)

**Change port:**
```apache
Listen 8080  # Change from 80
```

**Enable compression:**
```apache
LoadModule deflate_module modules/mod_deflate.so
```

**Enable caching:**
```apache
LoadModule cache_module modules/mod_cache.so
LoadModule cache_disk_module modules/mod_cache_disk.so
```

### MySQL Configuration

Edit `config/mysql/my.ini` for MySQL configuration.

**Default MySQL root password is empty.** Change it immediately!

**Common settings:**
```ini
port=3306
innodb_buffer_pool_size = 512M
max_connections = 200
```

---

## Project Structure

```
waserver/
├── bin/                    # Binaries
│   ├── apache/            # Apache 2.4
│   ├── php/               # PHP 8.3
│   ├── mysql/             # MySQL 8.0
│   └── composer/          # Composer
├── config/                # Configuration files
│   ├── apache/
│   │   ├── httpd.conf    # Main Apache config
│   │   └── vhosts/       # Virtual host configs
│   ├── php/
│   ├── mysql/
│   │   └── my.ini        # MySQL config
│   └── ssl/              # SSL certificates
├── data/
│   └── mysql/            # MySQL data directory
├── logs/                 # All log files
│   ├── apache/
│   ├── php/
│   └── mysql/
├── vhost/                # Dynamic vhost configs
├── scripts/              # Management scripts
└── workspace/www/        # Your web files go here
```

### Key Paths

| Description | Path |
|------------|------|
| Apache executable | `bin\apache\bin\httpd.exe` |
| PHP executable | `bin\php\php.exe` |
| PHP config | `bin\php\php.ini` |
| MySQL executable | `bin\mysql\bin\mysqld.exe` |
| MySQL client | `bin\mysql\bin\mysql.exe` |
| Composer | `bin\composer\composer.bat` |
| Document root | `..\workspace\www` |
| Apache logs | `logs\apache\error.log` |
| MySQL logs | `logs\mysql\error.log` |

---

## Management Commands

### Service Management

```powershell
# Start services
.\start-servers.ps1

# Stop services
.\stop-servers.ps1

# Restart services
.\restart-servers.ps1

# Check status
.\status.ps1
```

### Service Installation/Removal

```powershell
# Install services (run as Administrator)
.\scripts\install-services.ps1

# Uninstall services (run as Administrator)
.\scripts\uninstall-services.ps1
```

### Using Composer

```bash
cd workspace\www\myproject
..\..\waserver\bin\composer\composer.bat install
..\..\waserver\bin\composer\composer.bat update
..\..\waserver\bin\composer\composer.bat require vendor/package
```

### View Logs

```powershell
# Apache errors
Get-Content .\logs\apache\error.log -Tail 50

# MySQL errors
Get-Content .\logs\mysql\error.log -Tail 50
```

### Test Apache Configuration

```powershell
.\bin\apache\bin\httpd.exe -t
```

Should output: `Syntax OK`

### Check PHP Version

```powershell
.\bin\php\php.exe -v
```

### List PHP Extensions

```powershell
.\bin\php\php.exe -m
```

---

## Troubleshooting

### Apache Won't Start

**Check configuration:**
```powershell
.\bin\apache\bin\httpd.exe -t
```

**Check error log:**
```powershell
Get-Content .\logs\apache\error.log -Tail 50
```

**Common causes:**
- Port 80 already in use
- Configuration syntax error
- Missing PHP module

### MySQL Won't Start

**Check error log:**
```powershell
Get-Content .\logs\mysql\error.log -Tail 50
```

**Reinitialize database (WARNING: Deletes all data):**
```powershell
Remove-Item .\data\mysql\* -Recurse -Force
.\bin\mysql\bin\mysqld.exe --initialize-insecure --basedir=.\bin\mysql --datadir=.\data\mysql
```

### PHP Not Working

1. Check `bin\php\php8apache2_4.dll` exists
2. Verify PHP module in `config\apache\httpd.conf`
3. Create test file `workspace\www\test.php`:
   ```php
   <?php phpinfo(); ?>
   ```
4. Visit: http://localhost/test.php
5. Check Apache error log

### Port Conflicts

**Check if port 80 is in use:**
```powershell
netstat -ano | findstr :80
```

**Change Apache port:**
Edit `config\apache\httpd.conf`:
```apache
Listen 8080  # Change from 80
```
Access: http://localhost:8080

**Check if port 3306 is in use:**
```powershell
netstat -ano | findstr :3306
```

**Change MySQL port:**
Edit `config\mysql\my.ini`:
```ini
port=3307  # Change from 3306
```

### Virtual Host Not Working

1. Check hosts file has entry: `C:\Windows\System32\drivers\etc\hosts`
2. Verify vhost config syntax: `.\bin\apache\bin\httpd.exe -t`
3. Restart Apache: `.\restart-servers.ps1`
4. Check document root path is correct
5. Try clearing browser cache
6. Check Apache error log

### Permission Denied

1. Right-click script → Run as Administrator
2. Check folder permissions on `workspace\www\`
3. For Laravel: Check `storage\` and `bootstrap\cache\` permissions

---

## Portability

This stack is 100% portable. To move to another drive or computer:

1. Stop services: `.\stop-servers.ps1`
2. Uninstall services: `.\scripts\uninstall-services.ps1`
3. Copy entire `waserver` folder to new location
4. Copy entire `workspace` folder to new location (maintain structure)
5. Reinstall services: `.\scripts\install-services.ps1`
6. Start services: `.\start-servers.ps1`

All configurations use relative paths - no manual editing needed!

### Why It's Portable

- **No drive letters** in configurations
- All paths use `${SRVROOT}` or relative paths
- Services reference current location dynamically
- Works on any Windows drive (C:, D:, E:, etc.)

---

## Security

### Default Settings (Development Only)

- MySQL root password is **empty**
- Self-signed SSL certificates
- Directory listing enabled
- Error messages visible
- No rate limiting

### Security Checklist

- [ ] **Change MySQL root password** immediately:
  ```bash
  .\bin\mysql\bin\mysqladmin.exe -u root password "StrongPassword123"
  ```
- [ ] Create MySQL users with limited privileges
- [ ] **Don't expose to internet** - This is for local development only
- [ ] Replace self-signed certificates for production
- [ ] Disable directory listing in Apache if not needed
- [ ] Hide error messages in production
- [ ] Enable rate limiting
- [ ] Configure firewall rules
- [ ] Regular security updates

### Production Hardening (If Needed)

1. Get real SSL certificates (Let's Encrypt)
2. Disable directory listing
3. Hide PHP version in headers
4. Set proper file permissions
5. Enable firewall rules
6. Use strong passwords
7. Regular backups
8. Monitor logs

---

## Performance Tuning

### Apache Performance

Edit `config/apache/httpd.conf`:

```apache
# Enable compression
LoadModule deflate_module modules/mod_deflate.so

# Enable caching
LoadModule cache_module modules/mod_cache.so
LoadModule cache_disk_module modules/mod_cache_disk.so
```

### PHP Performance

Edit `bin/php/php.ini`:

```ini
memory_limit = 256M
max_execution_time = 300
upload_max_filesize = 64M
post_max_size = 64M

# Enable OPcache
opcache.enable=1
opcache.memory_consumption=128
opcache.max_accelerated_files=10000
```

### MySQL Performance

Edit `config/mysql/my.ini`:

```ini
innodb_buffer_pool_size = 512M
max_connections = 200
```

### General Tips

1. Disable modules you don't need
2. Use SSD for better I/O performance
3. Monitor logs for slow queries
4. Clear old log files periodically
5. Keep only active projects

---

## Backup Strategy

### What to Backup

**Essential:**
- `data/mysql/` - All database data
- `workspace/www/` - All web files
- `config/` - All configurations
- `vhost/` - Dynamic vhost configurations

**Optional:**
- `logs/` - For troubleshooting
- SSL certificates - If custom ones installed

### How to Backup

```powershell
# Full backup
xcopy /E /I D:\waserver\data D:\backups\waserver-data
xcopy /E /I D:\workspace\www D:\backups\www

# MySQL dump
.\bin\mysql\bin\mysqldump.exe -u root --all-databases > backup.sql

# Compress
Compress-Archive -Path D:\waserver -DestinationPath D:\backup-waserver.zip
```

---

## Scripts Reference

| Script | Purpose |
|--------|---------|
| `wamp-manager.ps1` | **Main management interface** (install, services, vhosts) |
| `start-servers.ps1` | Start all services |
| `stop-servers.ps1` | Stop all services |
| `restart-servers.ps1` | Restart all services |
| `status.ps1` | Check service status |

---

## Requirements

- Windows 10/11 or Windows Server 2016+
- PowerShell 5.1 or higher
- Administrator rights (for service installation)
- Visual C++ Redistributable (auto-installed)
- Internet connection (for initial download)
- At least 2GB free disk space

---

## Versions

- Apache: 2.4.62
- PHP: 8.3.13
- MySQL: 8.0.40
- Composer: Latest stable

---

## Quick Reference Card

```
ESSENTIAL COMMANDS
==================

Start:     .\START.bat
Stop:      .\STOP.bat
Status:    .\STATUS.bat
Restart:   .\restart-servers.ps1

MySQL:     .\bin\mysql\bin\mysql.exe -u root
Composer:  .\bin\composer\composer.bat
PHP:       .\bin\php\php.exe

Localhost:     http://localhost
Vhost Manager: http://localhost/vhost-manager/
HTTPS:         https://localhost

Hosts file:    C:\Windows\System32\drivers\etc\hosts
Document root: workspace\www\
Laravel:       .\scripts\install-laravel.ps1 -ProjectName "name"

Logs:
  - logs\apache\error.log
  - logs\mysql\error.log

Test config:   .\bin\apache\bin\httpd.exe -t
```

---

## License

This is a configuration package. Individual components have their own licenses:
- Apache: Apache License 2.0
- PHP: PHP License
- MySQL: GPL License
- Composer: MIT License

---

## Credits

- Apache binaries: https://www.apachelounge.com/
- PHP binaries: https://windows.php.net/
- MySQL binaries: https://dev.mysql.com/
- Composer: https://getcomposer.org/

---

**Version:** 1.0
**Last Updated:** 2024-10-17
**Fully Portable Windows Development Stack**
