# History file format

Bash history files are line oriented. When `HISTTIMEFORMAT` is enabled, Bash writes a timestamp marker before the command that follows it:

```text
#1700000000
git status
#1700000120
ls -la
```

The number is a Unix epoch second. The helper treats a marker line as metadata and pairs it with the next non-empty line.

## Rules used by the parser

- A marker must start with `#` followed by at least nine digits.
- Blank lines are ignored.
- A marker with no following command is ignored.
- Repeated commands keep the highest timestamp when deduplication is on.
- Timestamps are formatted with Bash's `printf '%(...)T'` support.

## Why not grep directly?

A direct `grep git ~/.bash_history` can match a timestamp line or a command from months ago. The helper keeps the pairing between timestamps and commands so searches are easier to read.
