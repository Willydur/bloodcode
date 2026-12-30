<div align="center">

<img src="docs/icon.png" alt="" width="112">

# Bloodcode

**A small, fast window to read, compare and edit code.**

[Download](https://github.com/Willydur/bloodcode/releases/latest) · [Contribute](CONTRIBUTING.md) · [Français](README.fr.md)

</div>

![Bloodcode showing a diff](docs/screenshot.png)

Sometimes you only want to look at a project, see what changed and fix a line. Bloodcode does that: no extensions, no settings, no account. The application is a few megabytes and is written in [Blood](https://github.com/anomalyco/blood).

- **Read** code with syntax colours.
- **Compare** any file with your last commit. Marks in the file tree follow changes made by other programs.
- **Search** file names and the text inside files with Cmd+P.
- **Edit** with undo, and a question before anything is lost.

> [!NOTE]
> Bloodcode is young, and Blood is in pre-alpha. The interface is in French for now; [translations are welcome](CONTRIBUTING.md).

## Install

You need macOS 15 or newer, on Apple Silicon or Intel.

1. Download the `.dmg` from the [latest release](https://github.com/Willydur/bloodcode/releases/latest) and drag Bloodcode onto Applications.
2. Open it. macOS blocks it the first time, because the application is not notarized by Apple.
3. Go to System Settings, Privacy & Security, and choose **Open Anyway**.

Windows and Linux are not supported yet.

## Shortcuts

| Keys | Action |
|---|---|
| Cmd+P | search files and text |
| Cmd+O | open a folder or a file |
| Cmd+S | save |
| Cmd+D | switch between code and changes |
| Cmd+Z, Cmd+Shift+Z | undo, redo |
| Tab, Shift+Tab | indent or outdent the selected lines |

Double-click a line of the diff to go to it in the code. Bloodcode reads git and never writes to it.

## Languages

- **Full colours:** TypeScript, JavaScript, Python, Rust, Swift, Kotlin, C, C++, Objective-C, Shell, SQL, JSON, YAML, TOML, Blood, diffs.
- **Basic colours:** Go, Java, C#, PHP, Ruby, Dart, Scala, Zig.
- **None yet:** HTML, CSS, Markdown and others. They open and edit as plain text.

## Build it

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
export PATH="$HOME/.blood/bin:$PATH"

git clone https://github.com/Willydur/bloodcode && cd bloodcode
blood build bloodcode.main -o bloodcode
./bloodcode .            # a folder, a file, or nothing
./scripts/app.sh         # Bloodcode.app and its .dmg
```

This needs Xcode Command Line Tools 16.3 or newer.

## License

[MIT](LICENSE). Typefaces and other borrowed work are listed in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md). The look follows OpenCode's web interface; Bloodcode is an independent project, not affiliated with Anomaly.
