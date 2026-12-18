<!-- unapproved -->
# Checking determinism with `$/0` and `$/1`

`$/0` acts as a cut, and declares that the rest of the clause succeeds
exactly once.  Use it after a test that selects the clause.  Below, a
line with `=` is a setting whose value must be a number; any other
line is a flag:

```
setting(Line, Key-Value) :-
    sub_string(Line, Before, _, After, "="),
    $,
    sub_string(Line, 0, Before, _, KeyString),
    sub_string(Line, _, After, 0, ValueString),
    atom_string(Key, KeyString),
    number_string(Value, ValueString).
setting(Line, flag(Key)) :-
    atom_string(Key, Line).
```

```
?- setting("port=8080", S).
S = port-8080.
?- setting("verbose", S).
S = flag(verbose).
?- setting("port=eighty", S).
ERROR: Procedure setting/2 failed after $-guard
```

With a cut instead of `$`, the last query would fail silently.

`$/1` checks that a single goal succeeds exactly once.  It is useful
around a goal that you expect to be deterministic but that is not
your code, such as a call to a grammar.  Below, it reveals that
`string//1` leaves a choice point: after the first parse, it tries
longer keys:

```
:- use_module(library(dcg/basics)).

line_pair(Line, Pair) :-
    string_codes(Line, Codes),
    $(phrase(pair(Pair), Codes)).

pair(Key-Value) -->
    string(KeyCodes), "=", remainder(ValueCodes),
    { atom_codes(Key, KeyCodes),
      string_codes(Value, ValueCodes)
    }.
```

portray_text/1 makes the error show the code list as text:

```wrong
?- portray_text(true).
true.
?- line_pair("port=8080", Pair).
ERROR: Goal phrase(pair(port-"8080"),`port=8080`) succeeded with a choice point
```

string_without//2 stops at the first `=` and leaves no choice point:

```
line_pair_det(Line, Pair) :-
    string_codes(Line, Codes),
    $(phrase(pair_det(Pair), Codes)).

pair_det(Key-Value) -->
    string_without(`=`, KeyCodes), "=", remainder(ValueCodes),
    { atom_codes(Key, KeyCodes),
      string_codes(Value, ValueCodes)
    }.
```

```
?- line_pair_det("port=8080", Pair).
Pair = port-"8080".
```

To check a whole predicate, use [det/1](</examples/core/det1>).  The
flag `determinism_error` selects between an error (default), a
warning and silently acting as once/1.
