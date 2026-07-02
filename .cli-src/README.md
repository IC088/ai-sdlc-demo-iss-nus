# Snip CLI

Zero-dependency Node.js CLI for the [Snip](https://github.com/your-org/snip-demo) URL shortener.

## Usage

```bash
snip add <url>     # Shorten a URL
snip ls            # List all links
snip open <code>   # Open a short code in your default browser
```

## Install

```bash
# Run directly
node cli.js add https://example.com

# Or link globally
npm link
snip ls
```

## Config

| Variable   | Default                  | Description           |
|------------|--------------------------|-----------------------|
| `SNIP_API` | `http://localhost:3000`  | Backend base URL      |

## Wrappers

| File       | Platform        |
|------------|-----------------|
| `snip`     | bash / macOS    |
| `snip.cmd` | Windows CMD     |
| `snip.ps1` | PowerShell      |
