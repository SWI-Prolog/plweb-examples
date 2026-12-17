<!-- unapproved -->
# Comparing two generators step by step with engine_next/2

Backtracking walks through the solutions of one goal at a time.  To
step through the solutions of two goals side by side, each needs to
remember where it is.  An engine keeps that position: engine_next/2
returns the next solution of the engine's goal and leaves it
suspended until it is asked again.

A classic example is the _same fringe_ problem: do two trees have the
same leaves in the same order, whatever their shape?

```
leaf(leaf(X), X).
leaf(node(Left, Right), X) :-
    (   leaf(Left, X)
    ;   leaf(Right, X)
    ).

same_fringe(Tree1, Tree2) :-
    setup_call_cleanup(
        ( engine_create(X, leaf(Tree1, X), E1),
          engine_create(Y, leaf(Tree2, Y), E2)
        ),
        same_leaves(E1, E2),
        ( engine_destroy(E1),
          engine_destroy(E2)
        )).

same_leaves(E1, E2) :-
    (   engine_next(E1, X)
    ->  engine_next(E2, Y),
        X == Y,
        same_leaves(E1, E2)
    ;   \+ engine_next(E2, _)
    ).
```

```
?- same_fringe(node(leaf(a), node(leaf(b), leaf(c))),
               node(node(leaf(a), leaf(b)), leaf(c))).
true.
?- same_fringe(node(leaf(a), leaf(b)),
               node(leaf(a), node(leaf(b), leaf(c)))).
false.
```

same_fringe/2 stops at the first difference.  Collecting the leaves
of both trees with findall/3 and comparing the lists gives the same
answer, but always visits every leaf of both trees.  With engines,
trees that differ early, or are very large, are compared quickly.

setup_call_cleanup/3 destroys the engines also if same_leaves/2 fails
before the engines are done.
