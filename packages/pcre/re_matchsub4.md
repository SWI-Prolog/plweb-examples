<!-- unapproved -->
# Parsing text with a regular expression

library(pcre) provides Perl compatible regular expressions.
re_match/2 tests whether a string matches.  Flags follow the pattern
after a `/`, e.g., `i` for case insensitive matching:

```prolog
?- re_match("^error"/i, "ERROR: disk full").
true.
```

re_matchsub/4 also returns the matched parts as a dict.  Key `0`
holds the whole match.  Named groups, `(?<name>...)`, use their
name as key, which keeps the code readable.  A suffix `_I` (integer),
`_N` (number) or `_A` (atom) on the name converts the value.

```prolog
:- use_module(library(pcre)).

log_line(Line, Entry) :-
    re_matchsub("^(?<date>\\d{4}-\\d\\d-\\d\\d) \c
                 (?<level_A>[A-Z]+) \c
                 \\[(?<pid_I>\\d+)\\] \c
                 (?<message>.*)",
                Line, Entry, []).
```

```prolog
?- log_line("2026-12-19 WARN [4711] disk almost full", Entry).
Entry = re_match{0:"2026-12-19 WARN [4711] disk almost full",
                 date:"2026-12-19", level:'WARN',
                 message:"disk almost full", pid:4711}.

?- log_line("no date here", Entry).
false.
```

Backslashes must be doubled inside a Prolog string, so `\d` is
written as `"\\d"`.  The `\c` at the end of a line continues the
string on the next line, skipping the white space that follows.

For simple, fixed formats, sub_string/5, split_string/4 or a DCG
may be simpler and need no external library.
