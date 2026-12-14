<!-- unapproved -->
# Parsing a configuration file

phrase_from_file/2 runs a DCG over the content of a file.  The usual
way to parse a file of records is a recursive rule with a cut after
each record.  The cut tells Prolog that the record is done, so memory
for the part of the file already parsed can be reclaimed.  The rule
below reads `key = value` lines and skips blank lines and `#` comments.

```
:- use_module(library(dcg/basics)).

read_config(File, Settings) :-
    phrase_from_file(settings(Settings), File).

settings(Settings) -->
    blanks, "#", !,
    string_without("\n", _),
    settings(Settings).
settings([Key-Value|T]) -->
    blanks, csym(Key), whites, "=", whites, value(Value), !,
    settings(T).
settings([]) -->
    blanks.

value(Value) -->
    number(Value), whites, eol, !.
value(Value) -->
    string(Codes), whites, eol,
    { atom_codes(Value, Codes) }.
```

Given `app.conf` with this content:

```text
# Server settings
host = localhost
port = 8080

# Paths
data_dir = /var/lib/app
```

```
?- read_config('app.conf', Settings).
Settings = [host-localhost, port-8080, data_dir-'/var/lib/app'].
```

If the file does not match the grammar, phrase_from_file/2 fails.  It
does not raise an error.
