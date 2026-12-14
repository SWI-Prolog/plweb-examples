<!-- unapproved -->
# Parsing lines with sub_string/5

Because the arguments of sub_string/5 may be unbound, one predicate
covers several common string tests.  The program below parses lines of
a simple configuration file.  It uses sub_string/5 to

  - test for a prefix (`Before` is 0),
  - split at the first occurrence of a separator (`SubString` is
    given, `Before` and `After` are returned),
  - strip the first and last character (`Before` and `After` are 1).

```
config_line(Line, Result) :-
    sub_string(Line, 0, _, _, "#"),
    !,
    Result = comment.
config_line(Line, Key=Value) :-
    sub_string(Line, Before, _, After, "="),
    !,
    sub_string(Line, 0, Before, _, KeyString),
    sub_string(Line, _, After, 0, ValueString),
    normalize_space(atom(Key), KeyString),
    normalize_space(string(Value0), ValueString),
    unquote(Value0, Value).

unquote(Quoted, Value) :-
    sub_string(Quoted, 0, 1, _, "\""),
    sub_string(Quoted, _, 1, 0, "\""),
    !,
    sub_string(Quoted, 1, _, 1, Value).
unquote(Value, Value).
```

```
?- config_line("# the server port", R).
R = comment.

?- config_line("port = 8080", R).
R = (port="8080").

?- config_line("title = \"a = b\"", R).
R = (title="a = b").
```

sub_atom/5 is the ISO standard equivalent for atoms.  For anything
more complex than this, consider
[DCGs](https://www.swi-prolog.org/pldoc/man?section=DCG): a grammar
describes the format more clearly than a sequence of sub_string/5
calls.  See phrase/2 and library(dcg/basics).
