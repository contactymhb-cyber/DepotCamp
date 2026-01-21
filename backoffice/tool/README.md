# Flutter Web Multi-Environment Firebase Setup

## Overview
This solution enables dynamic Firebase configuration for your Flutter web project, allowing you to switch between dev and prod environments.

## Setup Instructions

### 1. File Structure
Move the template files to your web directory:
```
your_project/
├── lib/
│   ├── main_dev.dart
│   ├── main_prod.dart
│   └── main.dart
├── web/
│   ├── index.html.template      # New template file
│   ├── firebase-messaging-sw.js.template  # New template file
│   └── (original files backup)
└── tool/
    └── configure_web.dart       # Configuration tool

```

### 2. Choose Your Approach

#### Option A: Dart-based Configuration (Recommended)
This approach uses a Dart script to configure your web files.

**Setup:**
1. Copy `configure_web.dart` to `tool/configure_web.dart`
2. Copy template files to `web/` directory
3. Keep your original files as `.backup`

**Usage for Development:**
```bash
# Configure for dev environment
dart tool/configure_web.dart dev

# Run the dev environment
flutter run -d chrome --target=lib/main_dev.dart
```

**Usage for Production Build:**
```bash
# Configure for prod environment
dart tool/configure_web.dart prod

# Build for production
flutter build web --target=lib/main_prod.dart --release
```

#### Option B: Shell Script (Linux/macOS)
**Setup:**
1. Copy `run.sh` and `build.sh` to your project root
2. Make them executable: `chmod +x run.sh build.sh`

**Usage:**
```bash
# Run development
./run.sh dev

# Build for production
./build.sh prod
```

#### Option C: PowerShell Script (Windows)
**Setup:**
1. Copy `build.ps1` to your project root

**Usage:**
```powershell
# Run development
.\build.ps1 dev

# Build for production
.\build.ps1 prod
```

### 3. VS Code Integration (Optional)
Add these tasks to `.vscode/tasks.json`:

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Configure Web Dev",
      "type": "shell",
      "command": "dart",
      "args": ["tool/configure_web.dart", "dev"],
      "problemMatcher": []
    },
    {
      "label": "Configure Web Prod",
      "type": "shell",
      "command": "dart",
      "args": ["tool/configure_web.dart", "prod"],
      "problemMatcher": []
    },
    {
      "label": "Run Dev",
      "type": "shell",
      "command": "flutter",
      "args": ["run", "-d", "chrome", "--target=lib/main_dev.dart"],
      "dependsOn": ["Configure Web Dev"],
      "problemMatcher": []
    },
    {
      "label": "Run Prod",
      "type": "shell",
      "command": "flutter",
      "args": ["run", "-d", "chrome", "--target=lib/main_prod.dart"],
      "dependsOn": ["Configure Web Prod"],
      "problemMatcher": []
    }
  ]
}
```

And launch configurations to `.vscode/launch.json`:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Dev Environment",
      "request": "launch",
      "type": "dart",
      "program": "lib/main_dev.dart",
      "args": ["-d", "chrome"],
      "preLaunchTask": "Configure Web Dev"
    },
    {
      "name": "Prod Environment",
      "request": "launch",
      "type": "dart",
      "program": "lib/main_prod.dart",
      "args": ["-d", "chrome"],
      "preLaunchTask": "Configure Web Prod"
    }
  ]
}
```

### 4. Makefile Integration (Optional)
Create a `Makefile` for easier command-line usage:

```makefile
.PHONY: dev prod build-dev build-prod clean

dev:
	dart tool/configure_web.dart dev
	flutter run -d chrome --target=lib/main_dev.dart

prod:
	dart tool/configure_web.dart prod
	flutter run -d chrome --target=lib/main_prod.dart

build-dev:
	dart tool/configure_web.dart dev
	flutter build web --target=lib/main_dev.dart

build-prod:
	dart tool/configure_web.dart prod
	flutter build web --target=lib/main_prod.dart --release

clean:
	flutter clean
	rm -rf build/
```

Usage: `make dev` or `make build-prod`

### 5. CI/CD Integration
For GitHub Actions:

```yaml
name: Deploy

on:
  push:
    branches: [main, dev]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
      - name: Configure Environment
        run: |
          if [[ "${{ github.ref }}" == "refs/heads/main" ]]; then
            dart tool/configure_web.dart prod
          else
            dart tool/configure_web.dart dev
          fi
      - name: Build Web
        run: |
          if [[ "${{ github.ref }}" == "refs/heads/main" ]]; then
            flutter build web --target=lib/main_prod.dart --release
          else
            flutter build web --target=lib/main_dev.dart
          fi
```

## Important Notes

1. **Git Ignore**: Add these to `.gitignore`:
   ```
   web/index.html
   web/firebase-messaging-sw.js
   ```
   Keep only the `.template` files in version control.

2. **Team Development**: Ensure all team members:
   - Have the template files
   - Run the configuration script before starting development
   - Never commit the generated files

3. **Hot Reload**: The configuration persists during hot reload. You only need to reconfigure when:
   - Switching environments
   - After `flutter clean`
   - Pulling new changes to template files

## Troubleshooting

**Issue**: Firebase not initializing correctly
- **Solution**: Ensure you ran the configuration script before building/running

**Issue**: Service worker not updating
- **Solution**: Clear browser cache or use incognito mode for testing

**Issue**: Wrong environment in production
- **Solution**: Always run configuration script before building

## Alternative: Environment Variables at Runtime

If you prefer runtime configuration, you can modify your approach to read from Flutter's environment:

1. In `web/index.html`, add:
```html
<script>
  window.FLUTTER_ENV = new URLSearchParams(window.location.search).get('env') || 'prod';
</script>
```

2. In your Dart code, read this value:
```dart
import 'dart:html' as html;

Environment getCurrentEnvironment() {
  final env = html.window.location.search.contains('env=dev') 
    ? Environment.dev 
    : Environment.prod;
  return env;
}
```

This allows: `http://localhost:8080/?env=dev` for development.
