<p align="center"><img src="assets/header.png" alt="Alfred + fzf" width="380"></p>

# fzf for Alfred

Fuzzy search for the files in your home folder.

## Why this exists

Press a hotkey and type. The results show immediately, like `fzf` in a terminal. You do not type a keyword first, and you do not press <kbd>↩</kbd> to start the search.

Alfred's own file search needs a prefix first, such as `open` or a space. It also uses Spotlight, which finds files by the words in their names, not by a few letters of each folder in the path. This workflow can:

- `proj rdm` finds `~/Projects/website/README.md`
- `inv 2025 pdf$` finds `~/Documents/Invoices/2025-03.pdf`

It is super fast: the workflow keeps a list of your files and updates it in the background.

### Why not fzf-alfred-workflow?

This workflow started as a copy of [yohasebe/fzf-alfred-workflow](https://github.com/yohasebe/fzf-alfred-workflow). Now it is a full rewrite.

- **Live.** fzf-alfred-workflow searches only after you press <kbd>↩</kbd>.
- **Fuzzy.** fzf-alfred-workflow needs each word exactly as you typed it, so `proj rdm` does not find `Projects/website/README.md`.
- **Fast with no settings.** fzf-alfred-workflow reads your folders again on each keystroke, unless you set a cache.
- **Recent files first** when the query is empty.
- **Shell, not Ruby.** A small POSIX shell script, with no other runtime.

fzf-alfred-workflow has search history and more than one search folder. If you need them, use it.

## Usage

Press your hotkey, or type `fzf` and a space. Then type part of the path.

![Searching for proj readme](workflow/images/usage.png)

- <kbd>↩</kbd> opens the file.
- <kbd>⌘</kbd> <kbd>↩</kbd> shows the file in Finder.
- <kbd>⇧</kbd> <kbd>↩</kbd> copies the path.
- <kbd>⌘</kbd> <kbd>Y</kbd> shows the file in Quick Look.

## Install

1. Install the tools:

   ```
   brew install fd fzf jq
   ```

2. Download [fzf.alfredworkflow](https://github.com/Kenert/alfred-fzf/releases/latest/download/fzf.alfredworkflow) and double-click it.
3. Set a hotkey, because Alfred does not import one: double-click the **Hotkey** object in the workflow.

## Query syntax

[fzf syntax](https://junegunn.github.io/fzf/search-syntax/). Spaces separate terms. All terms must match.

- `'resume`: exact match
- `.pdf$`: the path ends with `.pdf`
- `!test`: the path does not contain `test`
- `pdf | docx`: one term or the other
- `/$`: only folders. `!/$`: only files

## Settings

- **Keyword**: the keyword before the query. The default is `fzf`.
- **Keys**: the action of each key in Usage: Open, Reveal in Finder, Copy path or Nothing.
- **Cache (seconds)**: the age at which the file list is rebuilt in the background. The default is 60. Set 0 to turn the cache off: the workflow then reads your folders again on each keystroke. That is slower, but always up to date.
- **Exclude**: `fd --exclude` globs, one on each line. A leading `/` anchors a pattern to your home folder. The default is `/Library` and `/Applications`.

The search does not show hidden files or the files that a `.gitignore` excludes.

## Performance

The time for each keystroke, on a MacBook Pro (M1 Pro, 32 GB, macOS 27) with 17,275 files in the home folder. Each value is the median of 20 runs.

- **Cache on (60 s):** 28–33 ms, with or without a query.
- **Cache off (0):** 73–77 ms with a query. 268 ms with no query, because Spotlight must find the recent files.

## AI disclosure

This workflow was made with help from an AI coding tool (Claude Code).
