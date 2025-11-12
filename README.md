# Portable WAMP Stack Manager 🚀

[![Windows](https://img.shields.io/badge/Windows-10%2F11-blue?logo=windows)](https://www.microsoft.com/windows)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue?logo=powershell)](https://docs.microsoft.com/powershell/)
[![Apache](https://img.shields.io/badge/Apache-2.4-red?logo=apache)](https://httpd.apache.org/)
[![PHP](https://img.shields.io/badge/PHP-8.3-777BB4?logo=php)](https://www.php.net/)
[![MySQL](https://img.shields.io/badge/MariaDB-11.5-003545?logo=mariadb)](https://mariadb.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Developed by](https://img.shields.io/badge/Developed%20by-Tanxe%20Studio-orange)](https://www.tanxe.com)

> **A fully automated, portable WAMP (Windows + Apache + MySQL + PHP) stack installer and manager with virtual host support, SSL certificates, and Windows service integration**

Developed by **[Tanxe Studio](https://www.tanxe.com)** - Professional local web development environment in minutes!

---

## ✨ Key Features

### 🎯 One-Click Installation
- **Automated download** and configuration of Apache 2.4, PHP 8.3, MariaDB 11.5, and Composer
- **Zero configuration** - works out of the box
- **Smart caching** - reuses downloads for faster reinstalls
- **Dependency checking** - installs Visual C++ Redistributable if needed

### 🌐 Virtual Host Management
- Create custom domains (e.g., `mysite.local`) with one command
- **SSL/HTTPS support** - self-signed certificates generated automatically
- **Hosts file integration** - automatic Windows hosts file updates
- **Apache auto-restart** - changes applied immediately
- **Fancy directory indexes** - beautiful PHP-based file browser

### 🔧 Full Control
- Interactive **menu-driven interface** with color-coded output
- **Windows Service integration** - run Apache/MySQL as background services
- **Portable design** - no hard-coded paths, works on any drive
- **Real-time configuration testing** - validates Apache config before restart

### 💼 Developer Friendly
- **Composer included** - PHP dependency management ready
- **Laravel support** - perfect for modern PHP frameworks
- **All PHP extensions enabled** - curl, mysqli, pdo_mysql, gd, zip, and more
- **Custom error logs** - separate logs per virtual host

---

## 🚀 Quick Start

### Step 1: Download
Clone or download this repository to any location (e.g., `D:\waserver`)

### Step 2: Install
```powershell
# Right-click and "Run as Administrator"
.\wamp-installer.ps1
```

### Step 3: Select Option 1
```
Select option: 1 (Install WAMP Stack)
Wait 5-10 minutes for download and configuration
Install Windows services when prompted: Y
```

### Step 4: Access
Open your browser:
- **Default site**: http://localhost
- **HTTPS**: https://localhost
- **PHP Info**: http://localhost/?phpinfo=1

**That's it!** Your development environment is ready! 🎉

---

## 📋 What You Get

### Software Stack
| Component | Version | Purpose |
|-----------|---------|---------|
| **Apache** | 2.4.65 | Web server with SSL support |
| **PHP** | 8.3.26 | Scripting language with all extensions |
| **MariaDB** | 11.5.2 | MySQL-compatible database server |
| **Composer** | Latest | PHP dependency manager |

### Pre-Configured Features
- ✅ **mod_rewrite** enabled (URL rewriting)
- ✅ **SSL/HTTPS** ready (self-signed certificates)
- ✅ **PHP extensions** enabled (curl, pdo_mysql, mysqli, gd, zip, fileinfo)
- ✅ **Virtual hosts** supported
- ✅ **Error logging** configured
- ✅ **Windows services** ready for auto-start

---

## 🎮 Interactive Menu

```
========================================
   PORTABLE WAMP STACK MANAGER
========================================
   Location: D:\waserver
========================================

 1.  Install WAMP Stack
 2.  Install Windows Services
 3.  Uninstall Windows Services

 4.  Add Virtual Host
 5.  Remove Virtual Host

 0.  Exit

========================================
```

### Menu Options Explained

**1. Install WAMP Stack**
- Downloads Apache, PHP, MariaDB, Composer
- Configures all components automatically
- Generates SSL certificates
- Creates default localhost virtual host
- Initializes MySQL database (root password: empty)

**2. Install Windows Services**
- Registers Apache and MySQL as Windows services
- Sets them to start automatically on boot
- Allows background operation

**3. Uninstall Windows Services**
- Removes Apache and MySQL services
- Stops running services first
- Preserves all data and configuration

**4. Add Virtual Host**
- Interactive domain creation (e.g., `mysite.local`)
- Automatic document root setup
- Optional SSL/HTTPS support
- Hosts file auto-update
- Apache auto-restart with validation

**5. Remove Virtual Host**
- Lists all existing virtual hosts
- Safe removal with confirmation
- Hosts file cleanup
- Configuration backup

---

## 🌐 Creating Virtual Hosts

### Example: Create `mysite.local`

```powershell
# Run the manager as Administrator
.\wamp-installer.ps1

# Select option 4
Enter local domain: mysite.local
Enter document root: mysite
Create directory? Y
Enable SSL? Y
```

**Result:**
- Directory created: `D:\workspace\www\mysite`
- Virtual host configured with SSL
- Added to hosts file: `127.0.0.1 mysite.local`
- Apache restarted automatically
- Access at: `http://mysite.local` or `https://mysite.local`

---

## 📂 Project Structure

```
waserver/
├── wamp-installer.ps1           # Main installer and manager script
├── DOCUMENTATION.md              # Detailed technical documentation
├── README.md                     # This file
├── LICENSE                       # MIT License
│
├── bin/                          # Installed software (created by installer)
│   ├── apache/                   # Apache 2.4
│   ├── php/                      # PHP 8.3
│   ├── mysql/                    # MariaDB 11.5
│   └── composer/                 # Composer
│
├── config/                       # Configuration files (created by installer)
│   ├── apache/                   # Apache httpd.conf
│   ├── mysql/                    # MySQL my.ini
│   └── ssl/                      # SSL certificates
│
├── data/                         # Database files (created by installer)
│   └── mysql/                    # MariaDB data directory
│
├── logs/                         # Server logs (created by installer)
│   └── apache/                   # Apache error/access logs
│
├── vhost/                        # Virtual host configurations (created by installer)
│   ├── 000-localhost.conf        # Default localhost vhost
│   └── *.conf                    # Custom vhost files
│
└── temp_install/                 # Temporary download cache (created by installer)
    ├── apache.zip                # Cached downloads (reused on reinstall)
    ├── php.zip
    └── mysql.zip
```

---

## 💡 Use Cases

### Perfect For:
- 🎓 **Students** learning PHP, Laravel, or web development
- 💻 **Developers** needing local testing environment
- 🏢 **Agencies** developing client websites offline
- 🔬 **Testers** evaluating PHP applications
- 📚 **Educators** teaching web development
- 🏠 **Hobbyists** running personal projects

### Advantages Over Alternatives:
| Feature | This Tool | XAMPP | WampServer | Laragon |
|---------|-----------|-------|------------|---------|
| Fully Portable | ✅ | ❌ | ❌ | ✅ |
| Latest PHP 8.3 | ✅ | ⚠️ | ⚠️ | ✅ |
| PowerShell Automation | ✅ | ❌ | ❌ | ❌ |
| Virtual Host CLI | ✅ | ❌ | ⚠️ | ✅ |
| No GUI Bloat | ✅ | ❌ | ❌ | ❌ |
| Open Source | ✅ | ✅ | ✅ | ✅ |
| Windows Services | ✅ | ✅ | ✅ | ✅ |

---

## 🛠️ System Requirements

- **Operating System**: Windows 10 or Windows 11 (any edition)
- **PowerShell**: Version 5.1 or higher (pre-installed on Win10/11)
- **Privileges**: Administrator rights required for installation and service management
- **Disk Space**:
  - Minimum: 500MB for stack
  - Recommended: 2GB including downloads cache
- **Free Ports**:
  - Port 80 (HTTP)
  - Port 443 (HTTPS)
  - Port 3306 (MySQL)
- **Internet**: Required for initial download (300-400MB total)

---

## 🔒 Security Notes

### Default Configuration
⚠️ **This is a DEVELOPMENT environment** - NOT for production!

- MySQL root password is **empty** by default
- Self-signed SSL certificates (browser warnings expected)
- All services listen on `127.0.0.1` (localhost only)
- Error reporting enabled for debugging

### Recommended Actions
1. **Change MySQL root password** after installation:
   ```bash
   .\bin\mysql\bin\mysql.exe -u root
   ALTER USER 'root'@'localhost' IDENTIFIED BY 'your_secure_password';
   ```

2. **Accept SSL warnings** in browser (or install certificate in trusted store)

3. **Never expose to internet** - keep localhost-only

---

## 🐛 Troubleshooting

### Installation Issues

**Problem**: "Visual C++ Redistributable not found"
```
Solution: The installer will download and install it automatically.
If it fails, manually download from: https://aka.ms/vs/17/release/vc_redist.x64.exe
```

**Problem**: "Port 80 already in use"
```
Solution: Stop other web servers (IIS, Skype, other WAMP stacks)
Check with: netstat -ano | findstr :80
```

**Problem**: "Download failed"
```
Solution: Check internet connection and firewall.
The installer keeps downloaded files in temp_install/ for retry.
```

### Service Issues

**Problem**: Apache service won't start
```
Solution:
1. Test config: .\bin\apache\bin\httpd.exe -t
2. Check logs: .\logs\apache\error.log
3. Ensure port 80/443 are free
```

**Problem**: MySQL service won't start
```
Solution:
1. Check config: .\config\mysql\my.ini
2. Check logs: .\logs\mysql\error.log
3. Ensure port 3306 is free
4. Verify data directory exists: .\data\mysql\
```

### Virtual Host Issues

**Problem**: Can't access custom domain
```
Solution:
1. Check hosts file: C:\Windows\System32\drivers\etc\hosts
2. Ensure entry exists: 127.0.0.1 yourdomain.local
3. Flush DNS: ipconfig /flushdns
4. Restart browser
```

**Problem**: SSL certificate errors
```
Solution: Self-signed certificates trigger browser warnings. This is normal.
Click "Advanced" → "Proceed to site" to continue.
Or import certificate to Windows Trusted Root store.
```

---

## 📞 Support & Contact

### Developer: Tanxe Studio

- 🌐 **Website**: [https://www.tanxe.com](https://www.tanxe.com)
- 📧 **Email**: [wasimxe@gmail.com](mailto:wasimxe@gmail.com)
- 💬 **WhatsApp**: [+92 345 540 7008](https://wa.me/923455407008)

### Getting Help

When reporting issues, please include:
1. Windows version (Win+R → `winver`)
2. PowerShell version (`$PSVersionTable.PSVersion`)
3. Full error message or screenshot
4. Output of: `.\bin\apache\bin\httpd.exe -t`
5. Relevant log files from `.\logs\`

### Useful Resources
- [Apache Documentation](https://httpd.apache.org/docs/2.4/)
- [PHP Manual](https://www.php.net/manual/en/)
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/)
- [Composer Documentation](https://getcomposer.org/doc/)

---

## 🤝 Contributing

We welcome contributions! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

**Ways to contribute:**
- 🐛 Report bugs
- 💡 Suggest features
- 📝 Improve documentation
- 🔧 Submit pull requests
- ⭐ Star the repository

---

## 📜 License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for details.

**You are free to:**
- ✅ Use commercially
- ✅ Modify and distribute
- ✅ Use privately
- ✅ Sublicense

**Under the condition that:**
- ℹ️ License and copyright notice must be included

---

## 🙏 Acknowledgments

This project uses the following open-source software:
- **Apache HTTP Server** - [Apache Software Foundation](https://www.apache.org/)
- **PHP** - [The PHP Group](https://www.php.net/)
- **MariaDB** - [MariaDB Foundation](https://mariadb.org/)
- **Composer** - [Nils Adermann & Jordi Boggiano](https://getcomposer.org/)

Special thanks to:
- The PowerShell community for scripting resources
- Apache Lounge for Windows binaries
- All contributors and users

---

## 🗺️ Roadmap

### Planned Features
- [ ] Web-based GUI control panel
- [ ] One-click Laravel project creation
- [ ] PostgreSQL support option
- [ ] Node.js integration
- [ ] Automatic backup/restore tools
- [ ] Performance monitoring dashboard
- [ ] Multi-PHP version support
- [ ] Docker export option

### Version History
- **v1.0** (Current) - Initial release with core features

---

## ⚠️ Disclaimer

This software is provided "as-is" for local development purposes.

- NOT intended for production environments
- No warranty of any kind
- Use at your own risk
- Always backup your data before operations
- Test thoroughly before deploying applications

---

<div align="center">

### Made with 💻 by Tanxe Studio

[Website](https://www.tanxe.com) • [Email](mailto:wasimxe@gmail.com) • [WhatsApp](https://wa.me/923455407008)

**⭐ Star this repo if you found it useful! ⭐**

---

**Keywords**: WAMP, Windows, Apache, MySQL, PHP, Composer, Laravel, Local Server, Development Environment, PowerShell, Portable, Virtual Host, SSL, HTTPS, Web Development, Local Testing

</div>
