<div align="center">

<img src="docs/icon.png" alt="" width="112">

# Bloodcode

**A small, fast window to read, compare and edit code.**

[Download](https://github.com/Willydur/bloodcode/releases/latest) · [Contribute](CONTRIBUTING.md) · [Design](docs/design.md)

</div>

![Bloodcode with a file and its terminal](docs/screenshot.png)

Sometimes you only want to look at a project, see what changed and fix a line. Bloodcode does that: no extensions, no settings, no account. The application is a few megabytes and is written in [Blood](https://github.com/anomalyco/blood).

- **Read** code with syntax colours, and look at images and PDF files.
- **Compare** any file with your last commit. Marks in the file tree follow changes made by other programs.
- **Search** file names and the text inside files with Cmd+P.
- **Run** commands in a small terminal with Cmd+J.
- **Edit** with undo, and a question before anything is lost.

> [!NOTE]
> Bloodcode is young, and Blood is in pre-alpha. Expect rough edges, and please [report them](https://github.com/Willydur/bloodcode/issues).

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
| Cmd+J | open or close the terminal |
| Cmd+O | open a folder or a file |
| Cmd+S | save |
| Cmd+D | switch between code and changes |
| Cmd+Z, Cmd+Shift+Z | undo, redo |
| Tab, Shift+Tab | indent or outdent the selected lines |

Double-click a line of the diff to go to it in the code. Bloodcode reads git and never writes to it.

## Languages

- **Web:** HTML, CSS, SCSS, Less, JavaScript, TypeScript, JSX, Vue, Svelte, Astro, XML, GraphQL.
- **Applications:** Python, Go, Rust, Swift, Kotlin, Java, C, C++, Objective-C, C#, PHP, Ruby, Dart, Scala, Zig, Blood, Lua, Elixir, Haskell, R, Perl, shaders, and more.
- **Text and settings:** Markdown, JSON, YAML, TOML, INI, `.env`, SQL, Shell, PowerShell, Dockerfile, Makefile, Terraform, Protobuf, Nix, diffs.

Anything else opens and edits as plain text.

## Previews

Images, SVG and PDF files are shown in the window. For films, Office documents, fonts and other formats, Bloodcode shows the picture macOS has for them, when it has one. Zoom with Cmd++, Cmd+- and Cmd+0.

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
