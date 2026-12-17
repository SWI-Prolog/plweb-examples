<!-- unapproved -->
# Labeling all variables of a puzzle with term_variables/2

term_variables/2 collects the variables of a term in a list, in the
order in which they first appear.  A typical use is to collect the
variables of a constraint problem for labeling, whatever shape the
problem has.  Below, a 3x3 magic square is a list of rows:

```
:- use_module(library(aggregate)).
:- use_module(library(apply)).
:- use_module(library(clpfd)).

magic_square(Rows) :-
    Rows = [[A, B, C], [D, E, F], [G, H, I]],
    term_variables(Rows, Vars),
    Vars ins 1..9,
    all_different(Vars),
    maplist(sum15, [[A, B, C], [D, E, F], [G, H, I],
                    [A, D, G], [B, E, H], [C, F, I],
                    [A, E, I], [C, E, G]]),
    label(Vars).

sum15(Line) :-
    sum(Line, #=, 15).
```

```
?- once(magic_square(Rows)).
Rows = [[2, 7, 6], [9, 5, 1], [4, 3, 8]].
?- aggregate_all(count, magic_square(_), Count).
Count = 8.
```

term_variables/2 finds each variable once, also if it appears in
several places.  It does not look into the constraints, only into the
term.

## Variables of several terms

To collect the variables of several terms, call term_variables/2 on
a term that holds them all:

```
?- term_variables(f(X, Y)-g(Y, Z), Vs).
Vs = [X, Y, Z].
```

term_variables/3 returns a difference list.  It only adds a tail and
does not know which variables are already in the list, so chaining
calls can return a variable twice:

```wrong
?- term_variables(f(X, Y), Vs, Tail),
   term_variables(g(Y, Z), Tail).
Vs = [X, Y, Y, Z],
Tail = [Y, Z].
```
