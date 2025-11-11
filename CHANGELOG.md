# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [1.0.0] - 2025-11-11

### Added
- Initial release with security headers checking functionality
- Checks 6 security headers (X-Frame-Options, X-XSS-Protection, X-Content-Type-Options, Strict-Transport-Security, Referrer-Policy, Permissions-Policy)
- Color-coded output (green for pass, red for fail)
- Summary statistics (total websites checked, passed, failed)
- Automatic directory scanning from configured path
- Domain extraction from directory names
- Alternative to securityheaders.com API (no API key required)
- Configurable directory path
- Configurable expected header values
