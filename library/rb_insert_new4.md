<!-- unapproved -->
# Filling a region of a map with rb_insert_new/4

A map stored as a compound of strings is a dense two-dimensional
array: arg/3 selects the row and string_code/3 the column.  The cells
of a region found by a flood fill form a sparse set, kept here in a
red-black tree with keys `X-Y`.  rb_insert_new/4 fails if the key is
already present, so it tests and adds in one step:

```
:- use_module(library(lists)).
:- use_module(library(rbtrees)).

map(map("##########",
        "#...#....#",
        "#.#.#.##.#",
        "#.#...#..#",
        "###.######",
        "#...#....#",
        "##########")).

open(Map, X-Y) :-
    arg(Y, Map, Row),
    string_code(X, Row, 0'.).

region_size(Start, Size) :-
    map(Map),
    rb_new(Seen0),
    fill([Start], Map, Seen0, Seen),
    rb_size(Seen, Size).

fill([], _, Seen, Seen).
fill([P|Ps], Map, Seen0, Seen) :-
    (   open(Map, P),
        rb_insert_new(Seen0, P, true, Seen1)
    ->  neighbours(P, Ns),
        append(Ns, Ps, Todo),
        fill(Todo, Map, Seen1, Seen)
    ;   fill(Ps, Map, Seen0, Seen)
    ).

neighbours(X-Y, [X0-Y, X1-Y, X-Y0, X-Y1]) :-
    X0 is X-1, X1 is X+1,
    Y0 is Y-1, Y1 is Y+1.
```

```
?- region_size(2-2, Size).
Size = 21.
?- region_size(6-6, Size).
Size = 4.
?- region_size(1-1, Size).
Size = 0.
```

The keys are compared in standard order, so any ground term can be a
key, such as `X-Y` here.  With library(assoc), the test and the
insert are two calls, get_assoc/3 and put_assoc/4.  Compare with the
[other array representations](</examples/usage/arrays>).
