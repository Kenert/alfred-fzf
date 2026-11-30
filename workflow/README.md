## Usage

Search the files in your home folder via the `fzf` keyword. The results update as you type, with fuzzy matching on the full path.

![Searching for proj readme](images/usage.png)

* <kbd>↩</kbd> Open the file.
* <kbd>⌘</kbd><kbd>↩</kbd> Reveal in Finder.
* <kbd>⇧</kbd><kbd>↩</kbd> Copy the path.
* <kbd>⌘</kbd><kbd>Y</kbd> Quick Look the file.

With no query, the files you used most recently show first.

Configure the Hotkey to search without the keyword.

The query uses [fzf syntax](https://junegunn.github.io/fzf/search-syntax/): `'exact`, `suffix$`, `!not`, `a | b`, and `/$` for only folders.

The keys, the keyword, the cache and the excluded folders are in the Workflow's Configuration. [More on GitHub](https://github.com/Kenert/alfred-fzf).

This workflow was made with help from an AI coding tool (Claude Code).
