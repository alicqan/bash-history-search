# bash-history-search

A small Bash toolkit for searching history files that store timestamps as `#<epoch>` lines. It is aimed at junior shell users who want to understand what their history file contains before wiring it into `.bashrc`.

## Problem
Bash appends every command, so repeated `ls` and `cd` calls can bury useful entries. With `HISTTIMEFORMAT` enabled, timestamp lines make quick `grep` searches noisier.

## What it does
- Reads `#<epoch>` marker lines and keeps the following command with its timestamp.
- Searches case-insensitively when `--query` is supplied.
- Removes duplicate commands by default and keeps the newest timestamp.
- Prints plain commands or timestamped rows with `--timestamps`.
- Stops cleanly on an empty history file.

## Usage
Run the helper directly:

```bash
./bash_history_search.sh --file ~/.bash_history --query git --limit 10
```

Show timestamps for the newest entries:

```bash
./bash_history_search.sh --timestamps --limit 5
```

Add the snippet to your shell startup file if you want a short `hs` function:

```bash
cat snippets/bashrc-history.sh >> ~/.bashrc
source ~/.bashrc
```

## Edge cases
- A timestamp marker without a following command is ignored.
- Commands that contain tabs are treated as a single command, but the tab may be collapsed when printed.
- The helper uses Bash arrays and `sort`, so it expects a normal GNU/Linux userland.
- It never edits the history file; all filtering happens in memory.

## Tests
```bash
bash tests/run_tests.sh
```
