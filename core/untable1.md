# Switching tabling off to measure its effect

untable/1 removes tabling from a predicate, after which it runs as
plain Prolog.  It is meant for experiments from the toplevel, such as
measuring how much tabling saves.  Below, edit_distance/3 computes
how many single-character edits turn one word into another.  A
counter records how often the recursive clause runs.

```
:- table edit_distance/3.

edit_distance([], Ys, D) :-
    length(Ys, D).
edit_distance([X|Xs], [], D) :-
    length([X|Xs], D).
edit_distance([X|Xs], [Y|Ys], D) :-
    flag(edit_steps, N, N+1),
    edit_distance(Xs, Ys, D1),
    edit_distance([X|Xs], Ys, D2),
    edit_distance(Xs, [Y|Ys], D3),
    (   X == Y
    ->  D is min(D1, min(D2, D3)+1)
    ;   D is min(D1, min(D2, D3))+1
    ).

counted_distance(Word1, Word2, D, Steps) :-
    flag(edit_steps, _, 0),
    edit_distance(Word1, Word2, D),
    flag(edit_steps, Steps, Steps).
```

With tabling, each pair of suffixes is computed once.  Without it,
the same pairs are computed over and over:

```
?- counted_distance(`kitten`, `sitting`, D, Steps).
D = 3,
Steps = 42.

?- untable(edit_distance/3).
true.

?- counted_distance(`kitten`, `sitting`, D, Steps).
D = 3,
Steps = 9912.
```

Use table/1 as a goal to switch tabling on again:

```
?- table(edit_distance/3).
true.

?- counted_distance(`kitten`, `sitting`, D, Steps).
D = 3,
Steps = 42.
```

Only switch tabling off for programs that also terminate without it.
A left-recursive predicate, whose first goal is a call to itself as in
`path(X, Y) :- path(X, Z), edge(Z, Y)`, loops without tabling.  To clear
the tables of a predicate, use abolish_table_subgoals/1 rather than
untable/1 followed by table/1.
