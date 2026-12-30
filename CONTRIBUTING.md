# Contributing

Thank you for helping. Issues and pull requests are welcome in English or French.

## Before you start

- **Bug:** open an issue with the steps that show it.
- **Small fix:** send a pull request directly.
- **New feature:** open an issue first. Bloodcode stays small on purpose, so extensions, a debugger or a settings screen will probably be declined.

Good places to begin: colours for more languages (a line in the table of `languages.blood` is often enough), file icons (`icons.blood`), an English interface, and Windows and Linux support.

## Set up

You need a Mac with macOS 15 and Xcode Command Line Tools 16.3 or newer.

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
export PATH="$HOME/.blood/bin:$PATH"
blood test
blood build --dev bloodcode.main -o bloodcode && ./bloodcode .
```

`package.blood` pins the Blood version. New to the language? Run `blood guide`.

## Where things are

| File | Role |
|---|---|
| `text.blood` | the text being edited: selection, lines, undo |
| `languages.blood`, `colors.blood`, `icons.blood` | syntax colours, file icons |
| `terminal.blood` | the terminal panel, on top of Blood's `ui.terminal` |
| `preview.blood`, `native/` | pictures and documents, drawn by the system |
| `tree.blood`, `changes.blood`, `files.blood`, `search.blood` | folders, git, reading and saving, search |
| `app.blood` | what is shown and how it reacts, without a window |
| `surface.blood`, `theme.blood` | drawing, colours and controls |
| `workers.blood`, `main.blood` | background work, the window |

Each `x.blood` has its tests in `x_tests.blood`.

## Pull requests

- Write a test that fails without your change. `app_tests.blood` shows how to test behaviour without opening a window.
- `blood check` and `blood test` must pass. `blood lint` should show no new warning.
- Anything that can lose someone's text needs extra care: say in the pull request how you checked it.
- For a visible change, add a screenshot. The look follows OpenCode's web interface.
- Keep one subject per pull request.

By contributing, you agree that your work is published under the [MIT license](LICENSE). Please follow the [code of conduct](CODE_OF_CONDUCT.md).
