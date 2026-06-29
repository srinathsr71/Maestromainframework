# Maestro Mobile Automation Framework

Mobile UI automation for the Spacebox Miletsone app using [Maestro](https://docs.maestro.dev).

---

## Overview

This framework automates mobile app flows for Milestone on **Android and iOS** using Maestro YAML flows.

It provides:

- Reusable common flows (launch, permissions, popups, reset)
- Centralized locators, messages, and test data
- Environment-based execution (Preview and Production)
- Suite orchestration for running multiple tests in one app session
- HTML / JUnit (Allure) reporting on Windows via batch script

**Platforms:**

| Platform | How to run |
|----------|------------|
| Windows  | Maestro CLI or `run_framework.bat` |
| macOS    | Maestro CLI |

---

## Prerequisites

Install and verify the following on **Windows and Mac**:

| Tool | Min Version | Verify Command |
|------|-------------|----------------|
| Java JDK | 17+ | `java -version` |
| Android Studio + SDK | Latest | `adb version` |
| Maestro CLI | Latest | `maestro --version` |

For iOS runs, Xcode and iOS simulator/device setup are also required per [Maestro iOS docs](https://docs.maestro.dev/platform-support/ios).

### Environment variables

**Windows:**

```text
ANDROID_HOME = %LOCALAPPDATA%\Android\Sdk
PATH         += %ANDROID_HOME%\platform-tools
```

**macOS:**

```bash
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/platform-tools
```

### Device / emulator

1. Start an emulator or connect a physical device.
2. Verify connection:

   ```bash
   adb devices
   ```

   A device should appear as `device`.

Install the correct app build on the device/emulator before running tests.

---

## Installation

### Maestro

**macOS / Linux:**

```bash
curl -Ls "https://get.maestro.mobile.dev" | bash
```

**Windows:**

https://docs.maestro.dev/getting-started/installing-maestro

### Project folder

All commands below assume working directory:

```bash
cd e2e/maestro
```

---

## Framework Structure

```text
e2e/maestro/
├── common/
│   ├── launchApp.yaml
│   ├── permissions.yaml
│   ├── popupHandler.yaml
│   └── reopenSignUp.yaml
├── config/
│   ├── preview.yaml
│   └── prod.yaml
├── locators/
│   └── registrationLocators.js
├── messages/
│   └── registrationMessages.js
├── testdata/
│   ├── dynamicUserCreation.js
│   └── negativeValidation.js
├── flows/
│   ├── mainRegistration.yaml
│   ├── runIndividualRegistrationTest.yaml
│   └── tests/registration/
├── suites/
│   └── registrationRegression.yaml
├── scripts/
│   └── run_framework.bat                # Windows only
└── reports/
```

---

## Quick Start

Works on **Windows and Mac**:

```bash
cd e2e/maestro
adb devices
maestro test flows/mainRegistration.yaml -e APP_ID=com.spacebox.preview
```

---

## Running on Windows

### Option A — Maestro CLI

```cmd
cd e2e\maestro
maestro test flows\mainRegistration.yaml -e APP_ID=com.spacebox.preview
```

With config:

```cmd
maestro test --config config\preview.yaml flows\mainRegistration.yaml
```

### Option B — Batch menu (Windows only)

```cmd
cd e2e\maestro\scripts
run_framework.bat
```

**Step 1 — Environment**

```
1. Preview
2. Production
3. Exit
```

**Step 2 — Execution**

```
1. Registration Suite
2. Individual Test
3. All Individual Tests (continue on failure)
4. Change Environment
5. Exit
```

**Step 3 — Report type**

```
1. Normal
2. HTML
3. Allure
```

Reports are saved under `e2e/maestro/reports/<YYYY-MM-DD>/`.

---

## Running on macOS

### Full suite (Preview)

```bash
cd e2e/maestro
adb devices
maestro test flows/mainRegistration.yaml -e APP_ID=com.spacebox.preview
```

### Full suite (Production)

```bash
maestro test flows/mainRegistration.yaml -e APP_ID=com.spacebox.production
```

### With config file

```bash
maestro test --config config/preview.yaml flows/mainRegistration.yaml
```

### Individual test (fresh launch)

```bash
maestro test flows/runIndividualRegistrationTest.yaml \
  -e APP_ID=com.spacebox.preview \
  -e TEST_FLOW=tests/registration/emailValidation.yaml
```

Replace `emailValidation.yaml` with any scenario file under `flows/tests/registration/`.

### HTML report

```bash
maestro test flows/mainRegistration.yaml \
  -e APP_ID=com.spacebox.preview \
  --format HTML-DETAILED \
  --output reports/manual-run.html
```

---

## Environments

| Environment | App ID | Config file |
|-------------|--------|-------------|
| Preview | `com.spacebox.preview` | `config/preview.yaml` |
| Production | `com.spacebox.production` | `config/prod.yaml` |

Preview:

```bash
maestro test --config config/preview.yaml flows/mainRegistration.yaml
```

Production:

```bash
maestro test --config config/prod.yaml flows/mainRegistration.yaml
```

---

## Reports

When using `run_framework.bat`, reports are created under:

```text
e2e/maestro/reports/<YYYY-MM-DD>/
├── html/
├── screenshots/
├── videos/
├── logs/
├── allure-results/
└── allure-report/
```

On Mac, pass `--format HTML-DETAILED --output <path>` for HTML output.

---

## Troubleshooting

### `adb devices` shows no device

- Start emulator from Android Studio, or reconnect USB device.
- Run `adb kill-server` then `adb start-server`.

### `maestro: command not found`

- Reinstall Maestro and ensure it is on your PATH.
- On Windows, verify install path (batch script also checks `C:\maestro\bin`).

### App not installed

- Install Preview/Production build on emulator/device before running tests.
---

## Adding New Tests

Follow the same pattern used for registration:

```
flows/tests/<feature>/           ← scenario YAML files
suites/<feature>Regression.yaml  ← one-session orchestrator
flows/main<Feature>.yaml         ← entry point
```

Reuse `common/`, `locators/`, `messages/`, and `testdata/` as needed.

---

## Useful Links

- Maestro docs: https://docs.maestro.dev
- Java (Adoptium): https://adoptium.net
- Android Studio: https://developer.android.com/studio
