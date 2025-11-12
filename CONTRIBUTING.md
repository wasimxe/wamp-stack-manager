# Contributing to Portable WAMP Stack Manager

Thank you for considering contributing to the Portable WAMP Stack Manager! This document provides guidelines for contributing to the project.

## 🤝 How to Contribute

### Reporting Bugs

Before creating bug reports, please check existing issues to avoid duplicates.

#### Bug Report Template

```markdown
**Environment**
- Windows Version: [e.g., Windows 11 22H2]
- PowerShell Version: [e.g., 5.1.22621]
- Installation Location: [e.g., D:\waserver]

**Describe the Bug**
A clear description of what the bug is.

**To Reproduce**
Steps to reproduce the behavior:
1. Run script with '...'
2. Select option '...'
3. See error

**Expected Behavior**
What you expected to happen.

**Actual Behavior**
What actually happened.

**Screenshots/Logs**
If applicable, add:
- Screenshots of error messages
- Contents of `logs\apache\error.log`
- Contents of `logs\mysql\error.log`
- PowerShell error output

**Additional Context**
- Are ports 80/443/3306 available?
- Is Visual C++ Redistributable installed?
- Any antivirus or firewall blocking?
```

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues.

**Include:**
- **Clear title** describing the enhancement
- **Detailed description** of the proposed functionality
- **Use case**: Why would this be useful?
- **Implementation ideas**: If you have suggestions
- **Alternatives**: Other approaches you've considered

### Pull Requests

1. **Fork the repository**
   ```bash
   git clone https://github.com/wasimxe/wamp-stack-manager.git
   cd wamp-stack-manager
   ```

2. **Create a feature branch**
   ```bash
   git checkout -b feature/amazing-feature
   ```

3. **Make your changes**
   - Follow PowerShell best practices
   - Add comments for complex logic
   - Test thoroughly
   - Update documentation

4. **Commit your changes**
   ```bash
   git commit -m "feat: add amazing feature"
   ```

5. **Push to your fork**
   ```bash
   git push origin feature/amazing-feature
   ```

6. **Open a Pull Request**
   - Use a clear, descriptive title
   - Describe what changes you've made and why
   - Reference any related issues
   - Include testing steps

## 💻 Development Guidelines

### PowerShell Style Guide

- **Naming Conventions**:
  - Functions: `PascalCase` (e.g., `Install-WAMPStack`)
  - Variables: `$camelCase` (e.g., `$apacheBin`)
  - Constants: `$UPPER_CASE` (e.g., `$APACHE_SERVICE`)

- **Code Structure**:
  ```powershell
  function Do-Something {
      param(
          [string]$Parameter,
          [switch]$Optional
      )

      # Validate input
      if ([string]::IsNullOrWhiteSpace($Parameter)) {
          Write-Error2 "Parameter is required"
          return
      }

      # Main logic
      try {
          # Do work
          Write-Success "Operation completed"
      } catch {
          Write-Error2 "Operation failed: $_"
      }
  }
  ```

- **Error Handling**:
  - Use `try/catch` blocks for operations that might fail
  - Provide meaningful error messages
  - Use the custom color functions: `Write-Success`, `Write-Error2`, `Write-Warning2`, `Write-Info`

- **Comments**:
  - Add comments for complex logic
  - Use doc-style comments for functions
  - Keep comments up-to-date

### Testing Checklist

Before submitting a PR, test on:
- [ ] Windows 10 (if available)
- [ ] Windows 11
- [ ] Clean installation (no existing WAMP stack)
- [ ] Upgrade scenario (existing installation)
- [ ] Different drive letters (C:, D:, E:)
- [ ] Virtual host creation
- [ ] SSL certificate generation
- [ ] Service installation/uninstallation

### Code Review Process

1. **Automated Checks**: Ensure your code follows PowerShell best practices
2. **Manual Review**: Maintainers will review your code
3. **Testing**: Test your changes in multiple scenarios
4. **Documentation**: Update README.md or DOCUMENTATION.md if needed

## 📝 Documentation Guidelines

### README.md
- User-facing documentation
- Quick start guide
- Feature highlights
- Contact information

### DOCUMENTATION.md
- Detailed technical documentation
- Complete reference material
- Advanced usage scenarios
- Troubleshooting guides

### Code Comments
- Explain WHY, not WHAT
- Document complex algorithms
- Explain non-obvious decisions

## 🏗️ Project Structure

```
waserver/
├── wamp-installer.ps1       # Main script - installer and manager
├── README.md                 # User documentation (GitHub)
├── DOCUMENTATION.md          # Complete technical reference
├── CONTRIBUTING.md           # This file
├── LICENSE                   # MIT License
└── .gitignore               # Git ignore rules
```

### Key Functions in wamp-installer.ps1

| Function | Purpose |
|----------|---------|
| `Install-WAMPStack` | Downloads and installs all components |
| `Install-WindowsServices` | Registers Windows services |
| `Uninstall-WindowsServices` | Removes Windows services |
| `Add-Vhost` | Creates new virtual host |
| `Remove-Vhost` | Removes existing virtual host |
| `Generate-SSL` | Creates SSL certificates |
| `Configure-Apache` | Sets up Apache configuration |
| `Configure-PHP` | Sets up PHP configuration |
| `Configure-MySQL` | Sets up MySQL configuration |

## 🐛 Debugging

### Enable Debug Output

Add to your development copy:
```powershell
$DebugPreference = 'Continue'
$VerbosePreference = 'Continue'
```

### Common Issues

**Download Failures**:
- Check `$downloads` array for URLs
- Verify `Download-File` function logic
- Test with `Invoke-WebRequest` manually

**Extraction Failures**:
- Check `Extract-Archive` function
- Verify ZIP file integrity
- Test with `Expand-Archive` manually

**Service Registration**:
- Ensure running as Administrator
- Check service names don't conflict
- Verify executable paths are correct

## 📞 Questions?

If you have questions about contributing:
- **Email**: wasimxe@gmail.com
- **WhatsApp**: +92 345 540 7008
- **Website**: https://www.tanxe.com
- **GitHub Issues**: https://github.com/wasimxe/wamp-stack-manager/issues

## 🎯 Good First Issues

Looking to contribute but not sure where to start? Look for issues labeled:
- `good first issue` - Easy fixes, good for beginners
- `help wanted` - We need community help on these
- `documentation` - Improve docs, no coding required

## 🙏 Recognition

Contributors will be:
- Listed in README.md
- Mentioned in release notes
- Credited in commit history
- Thanked personally!

## 📋 Commit Message Guidelines

Use conventional commits:

- **feat**: New feature (e.g., `feat: add PostgreSQL support`)
- **fix**: Bug fix (e.g., `fix: correct Apache port detection`)
- **docs**: Documentation changes (e.g., `docs: update installation guide`)
- **style**: Code style changes (e.g., `style: format PowerShell code`)
- **refactor**: Code refactoring (e.g., `refactor: simplify download logic`)
- **test**: Test additions or changes
- **chore**: Maintenance tasks (e.g., `chore: update download URLs`)

Example:
```
feat: add automatic backup before upgrade

- Create backup directory with timestamp
- Backup config, vhost, and data folders
- Add restore option in case of failure
```

## ✅ Pull Request Checklist

Before submitting:
- [ ] Code follows PowerShell style guide
- [ ] Added/updated comments where needed
- [ ] Tested on Windows 10/11
- [ ] Updated README.md if adding features
- [ ] Updated DOCUMENTATION.md if changing behavior
- [ ] No hard-coded paths (use variables)
- [ ] Error handling added for new operations
- [ ] Commit messages follow convention

---

**Thank you for contributing! 🎉**

*Tanxe Studio - Building better developer tools together*
