<img src="Rapid7%20Scripts%20Icon.png" alt="Rapid7 Scripts" width="128">

# Rapid7 Insight Agent Scripts
![platform][platform-Jamf-shield] ![language][language-zshell-shield]

Scripts for configuring and removing the Rapid7 Insight Agent on Mac computers via Jamf.

---

## Script Overview

| Script | Purpose | Type |
|--------|---------|------|
| [Configure Rapid7 Agent](Configure%20Rapid7%20Agent.zsh) | Sets the agent token and attributes from Jamf parameters, then starts the agent | Configure |
| [Uninstall Rapid7 Agent](Uninstall%20Rapid7%20Agent.zsh) | Runs the agent's bundled uninstaller and verifies removal | Uninstall |

---

## Table of Contents

- [Configure Rapid7 Agent](#configure-rapid7-agent)
- [Uninstall Rapid7 Agent](#uninstall-rapid7-agent)

---

## Configure Rapid7 Agent

**Purpose:** Configures an installed Rapid7 Insight Agent with the org token and attributes from Jamf parameters, then starts the agent.

**What It Does**
1. Verifies a token was passed in Parameter 4 and that `/opt/rapid7/ir_agent/components/insight_agent` exists
2. Finds the highest version-numbered folder in the components directory (e.g., `4.0.x.x`) and confirms `configure_agent.sh` is executable
3. Splits the comma-separated attributes from Parameter 5, trims spaces, removes apostrophes, and swaps any other character Rapid7 doesn't allow for `_`
4. Skips any blank attributes and joins the rest into one comma-separated string
5. Runs `configure_agent.sh --token=<token> -v --start --attributes=<attributes>`
6. Logs only the Rapid7 status lines (lines starting with `[`) from the configure output

**Jamf Parameters:**

| Parameter | Default | Description |
|-----------|---------|-------------|
| `$4` | _(empty)_ | Rapid7 Agent Token (required) |
| `$5` | _(empty)_ | Comma separated Rapid7 attributes (eg: `Faculty, Labs`) |

**Exit Codes**

| Code | Reason |
|------|--------|
| `0` | Agent configured and started |
| `1` | No token, agent not installed, no version folder, or configure script missing |
| _other_ | Passed through from `configure_agent.sh` if it fails |

**Notes**
- If Parameter 5 is blank, the agent is configured and started with just the token
- Logs are written to `~/Library/Logs/ORG/Configure Rapid7 Agent <date>.log` for the logged-in user

**Usage:** Deployed via Jamf after the Rapid7 agent package is installed.

---

## Uninstall Rapid7 Agent

**Purpose:** Removes the Rapid7 Insight Agent using the uninstaller bundled with the installed version.

**What It Does**
1. Checks for `/opt/rapid7/ir_agent/components/insight_agent`, exits `0` if it's not there (nothing to do)
2. Finds the highest version-numbered folder and confirms `uninstall.sh` is executable
3. Runs `uninstall.sh -f` to uninstall without prompting
4. Logs the uninstaller output, skipping blank lines
5. Verifies `/opt/rapid7` is gone

**Exit Codes**

| Code | Reason |
|------|--------|
| `0` | Agent uninstalled, or was never installed |
| `1` | No version folder, uninstall script missing, or `/opt/rapid7` still exists |
| _other_ | Passed through from `uninstall.sh` if it fails |

**Notes**
- Updated in 2.0.0 for the 4.x agent folder layout
- Logs are written to `~/Library/Logs/ORG/Uninstall Rapid7 Agent <date>.log` for the logged-in user

**Usage:** Deployed via Jamf.

[platform-Jamf-shield]: https://img.shields.io/badge/platform-Jamf-blue
[language-zshell-shield]: https://img.shields.io/badge/language-zshell-green