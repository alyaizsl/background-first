# background-first

[简体中文](./README.md) · **English**

Keep working while Codex handles a task. This skill tells Codex to use files, APIs, command-line tools, or a separate session first. If it needs your mouse, keyboard, clipboard, or active window, it should explain why and ask before taking over.

For example, you can keep editing a workbook while Codex combines **saved copies** of other spreadsheets into a new file. If a task depends on unsaved edits, Codex should tell you what it can see and leave your open workbook alone.

**This is a set of instructions for Codex.** It cannot block input at the operating-system level, create a second desktop, or give an app a background interface. What Codex can do depends on the tools, permissions, and instructions available in the current session.

## Quick start

1. [Download the ZIP](https://github.com/alyaizsl/background-first/archive/refs/heads/main.zip) and extract it. You can also select **Code → Download ZIP** on the repository page.
2. Open the extracted folder containing `install.ps1` in Codex. Review the files, then paste this request into a chat.

   ```text
   Read README.en.md, background-first/SKILL.md, and preference.md.
   Install background-first for my user account. Check for an existing copy first.
   Make background work my default preference for computer tasks.
   Back up my instructions before appending anything. Stop if files conflict.
   Report the installed paths and check for duplicate rules.
   Do not take control of my desktop.
   ```

3. Start a new Codex conversation and try the [read-only test](#verify-the-installation).

To install just the skill, replace the line starting with `Make background work` with `Leave my global instructions unchanged.`

The skill files and optional preference are written in Simplified Chinese. You can invoke the skill by its name, `$background-first`, and give your requests in English. The language links switch the documentation only.

## Requirements

- A Codex environment that loads local skills from `SKILL.md`. Install the skill on each machine or environment where Codex runs your tasks.
- Write access to your own skills folder. Manual installation requires only a file copy. The optional installer requires PowerShell 7 and permission to run local scripts.
- Access to the files or apps you want Codex to use. You handle sign-ins, verification codes, and system authorization prompts yourself.

The skill needs no administrator privileges, Python, browser extension, or background service. Once downloaded, the files can be installed offline. Codex and any online services you use still have their own access requirements.

## Install it yourself

Choose one method. If you used the quick start, skip to [verification](#verify-the-installation).

### Option 1 · Copy the folder

Copy the inner [background-first](./background-first/) folder, including `SKILL.md` and `agents/openai.yaml`, into **one** skills directory. Use the final path below to check the folder structure.

| Scope | Expected file after installation |
| --- | --- |
| Windows, current user | `%USERPROFILE%\.agents\skills\background-first\SKILL.md` |
| macOS or Linux, current user | `~/.agents/skills/background-first/SKILL.md` |
| One project | `<project-root>/.agents/skills/background-first/SKILL.md` |

If you already have a copy under `$CODEX_HOME/skills/background-first`, compare the files and preserve your changes before updating. Avoid duplicate installations or nesting two folders named `background-first`.

### Option 2 · Use PowerShell 7

Review [install.ps1](./install.ps1). Open PowerShell 7 in the extracted folder that contains the script. Run **one** command.

**Install the skill only** to leave your global instructions unchanged. You can call the skill explicitly, and Codex may also select it for matching tasks.

```powershell
./install.ps1
```

**Install and make background work the default** for computer tasks.

```powershell
./install.ps1 -WithPreference
```

The installer uses `~/.agents/skills` by default. If the only existing copy is in the `skills` folder under your Codex home, it reuses that location. It stops if both locations exist or if installed files differ. With `-WithPreference`, it also checks for conflicting or incomplete preference markers. Running the same installation twice does not duplicate the rules.

If script execution is blocked, use the manual method. You can leave the execution policy unchanged.

### Optional · Set the default manually

Skip this step if you used `-WithPreference`.

1. Find your Codex home. It defaults to `~/.codex` unless you set `CODEX_HOME`.
2. Use `AGENTS.md` there. If a nonempty `AGENTS.override.md` exists, use that file instead. For a project-specific preference, use the active instructions file in that project.
3. Back up the file if it exists. Append the entire [preference.md](./preference.md) snippet once, including both comment markers. Keep your other instructions intact.

The PowerShell installer saves a timestamped `.before-background-first-<timestamp>.bak` copy beside an existing instructions file before appending the preference. Keep those backups private.

## Verify the installation

Start a new conversation in a folder you can inspect. Try this prompt.

```text
Use $background-first to count files by extension in the current directory.
Read only. Do not open windows, switch tabs, or use my clipboard.
Tell me which method you used.
```

Check that Codex recognizes the skill, reports a method, leaves your active window in focus, and makes no file changes. If you enabled the default preference, try a second request without naming the skill.

## Everyday examples

| Request | Expected behavior |
| --- | --- |
| “Combine these spreadsheets into a new file while I keep using Excel.” | Read saved files or copies. Leave your open workbook and unsaved edits alone. |
| “Check my startup apps. Make no changes yet.” | Inspect settings and report findings. If you later approve changes, record original values, prepare a rollback, verify the saved settings, and flag anything that needs a restart to test. |
| “Export this report while I work on my slides.” | Look for a background export method. If only a button in the active window works, explain why, estimate the interruption, offer alternatives, and wait for permission. |
| “This app needs me to sign in.” | Leave authentication to you. Continue independent work where possible. |

## Troubleshooting

- **Skill missing?** Check the exact filename, folder depth, execution host, and duplicate copies. Restart Codex if a new chat still cannot find the skill.
- **Worried about losing focus?** Ask for a plan and required permissions before any action. If you ask Codex to stop, it should release control. Whether Esc interrupts the operation depends on the tool.
- **Installer reports a conflict?** Compare your local files with the downloaded version. Keep a backup and merge any changes you want before retrying.

## Update or uninstall

- **Update.** Back up local edits, compare versions, then replace the skill files. Review any changes to the optional preference separately.
- **Remove only the default preference.** In the instructions file you edited, remove the block from `<!-- background-first begin -->` through `<!-- background-first end -->`, including both markers. Preserve later edits to the rest of the file.
- **Remove the skill.** Remove the preference if you added it, then move or delete only the installed `background-first` folder. Keep the parent skills directory and other instructions. Start a new chat.

## Tested scope

The skill format and PowerShell 7 installer were tested on Windows. Checks covered first and repeat installations, backups, override precedence, conflict protection, and a custom Codex home. The macOS and Linux paths follow the official documentation and have not been tested on those systems. Background behavior varies by app.

See the official guides for [Codex skills](https://developers.openai.com/codex/skills/) and [AGENTS.md](https://developers.openai.com/codex/guides/agents-md/).
