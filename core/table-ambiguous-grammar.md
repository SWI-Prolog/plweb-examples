# Parse trees of an ambiguous tabled grammar

The grammar below accepts one or more `a`s followed by a `c`.  It is
left-recursive and highly ambiguous: `b//0` can split a row of `a`s
anywhere.  With tabling, recognising a sentence is cheap: each
non-terminal is solved once per input position and has at most one
answer per end position.

```
:- table b//0.

s --> b, "c".

b --> b, b.
b --> "a".
```

```
?- phrase(s, `aaaac`).
true.
```

To get the parse tree, the usual approach is to add an argument to
each non-terminal.  The grammar is ambiguous, so `aaaac` has five
parse trees:

```
:- table b//1.

s(s(B)) --> b(B), "c".

b(b(L,R)) --> b(L), b(R).
b(a) --> "a".
```

```
?- aggregate_all(count, phrase(s(_), `aaaac`), N).
N = 5.
```

Now every tree is a separate answer.  The number of trees of a row
of _n_ `a`s is the Catalan number of _n-1_, which grows exponentially.
Before failing on a sentence without a `c`, the table of `b//1`
collects all trees of every prefix: over a million for 14 `a`s.

```wrong
?- length(_As, 14), maplist(=(0'a), _As),
   \+ phrase(s(_), _As),
   aggregate_all(count, b(_, _As, _), N).
N = 1033412.
```

This takes about a second, and 16 `a`s exhaust the table space.  The
recogniser `s//0` fails on 100 `a`s in a few hundredths of a second.

If any parse tree will do, a `first` mode keeps only one tree per
phrase.  For a non-terminal, give the full head, including the two
list arguments that the DCG translation adds:
`:- table b1(first)//1` raises a domain error.

```
:- table b1(first, _, _).

s1(s(B)) --> b1(B), "c".

b1(b(L,R)) --> b1(L), b1(R).
b1(a) --> "a".
```

```
?- phrase(s1(Tree), `aaaac`).
Tree = s(b(a, b(a, b(a, a)))).

?- length(_As, 100), maplist(=(0'a), _As),
   phrase(s1(_), _As).
false.
```

The tree is stored with each phrase, so this grammar is slower than
the recogniser, but polynomial: 100 `a`s take a fraction of a
second.  See [mode-directed tabling](</pldoc/man?section=tabling-mode-directed>)
for the other modes.

Adapted from David S. Warren, _Programming in Tabled Prolog_.
