# Design

Why Bloodcode exists, what it does and what it leaves out.

## Why

Full editors are heavy when all you want is to look at a project, see what changed and fix a line. Bloodcode is one small window for that.

**It succeeds if** you open a folder, read a file in colour, see its changes and correct a line without configuring anything.

**It fails if** it becomes slow, asks for settings, or loses text.

## What it does

- **Open:** a folder or a file, from the command line or with Cmd+O.
- **File tree:** folders first, then alphabetical order. Files ignored by git are greyed but open normally; only `.git` is hidden. A folder is read when it is unfolded, so a large `node_modules` costs nothing. Deleted files stay listed, and their diff can be read.
- **Code:** line numbers, colours, no automatic line wrapping.
- **Diff:** the text on screen, saved or not, against the last commit. It is read-only: editing happens in the code.
- **Search:** Cmd+P looks in file names and in their text, without the files git ignores.
- **Terminal:** one, at the bottom, running the user's own shell in the project. Closing the panel leaves the shell running; quitting stops it. What a program prints can neither fill the clipboard nor open links.
- **Previews:** images, SVG and PDF files drawn by macOS in the background. Only the pages near the screen are kept. For other formats, the system's thumbnail when there is one.
- **Look:** one dark theme, after OpenCode's web interface.

## Protecting text

- Leaving a file with unsaved changes asks: save, discard or cancel.
- When a file changes on disk, it reloads if nothing can be lost, and asks otherwise. This is checked again just before saving.
- Saving writes a temporary file and renames it, keeping permissions and line endings. When it fails, the error is shown and the text stays.
- Files that are not text are never written. Files over 5 MB are read-only.

## Left out

Commits and branches, tabs, files side by side, extensions, completion, a debugger and settings. Windows and Linux are not supported yet.

## How it is built

One text area draws both code and diffs, so there is a single display to maintain. It is written for Bloodcode, because the editor in Blood's `ui` package shows only one colour.

`app.blood` holds the state and every reaction to an event, without a window, which is what the tests exercise. Anything the window or the system must do is requested as an effect and carried out in `main.blood`. Reading git, watching the disk, searching and drawing previews run on background tasks, so they cannot freeze the window.

## Constraints

- Blood is in pre-alpha. `package.blood` pins its version, and an update can require changes.
- Git is read, never written. Blood's `git` package cannot read some repositories (`reftable`, split index, sparse index). Bloodcode then says "git unavailable" and the rest works.
