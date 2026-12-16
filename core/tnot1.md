# Tabled negation: won, lost and drawn game positions

Two players take turns moving a token along the moves below.  A
player who cannot move loses.  A position is won if there is a move
to a position that is *not* won for the opponent.  This definition is
recursive through negation, and the moves contain cycles: with `\+`
Prolog would loop or, in a tabled predicate, raise an error.  tnot/1
evaluates it under the Well Founded Semantics.

```
:- table win/1.

win(Pos) :-
    move(Pos, Next),
    tnot(win(Next)).

move(a, b).
move(b, c).
move(d, e).
move(e, d).
move(e, a).
move(f, g).
move(g, f).
```

From `b` the player moves to `c`, where the opponent is stuck.  From
`a` the only move leads to the won position `b`.  The cycle between
`d` and `e` does not matter: the player at `e` escapes to the lost
position `a`, so `d` is lost.

```
?- win(b).
true.

?- win(a).
false.

?- win(d).
false.
```

From `f` and `g` the game goes on forever.  Such a position is neither
won nor lost: the answer is *undefined*.  The toplevel prints the
goal instead of `true` and shows the *residual program*, the
conditions that could not be resolved.

```
?- win(f).
% WFS residual program
    win(f) :-
        tnot(win(g)).
    win(g) :-
        tnot(win(f)).
win(f).
```

The argument of tnot/1 must be a call to a tabled predicate.  It may
have unbound variables; these are existentially quantified, so the
query below asks whether there is no won position at all.

```
?- tnot(move(a, b)).
ERROR: The argument of tnot/1 is not tabled: move/2

?- tnot(win(_)).
false.
```

To negate a conjunction or a call to a non-tabled predicate, use
not_exists/1.

## Do not use \+ in a cycle through a table

`\+` cannot wait for a table that is still being computed:

```wrong
:- table naf_win/1.

naf_win(Pos) :-
    move(Pos, Next),
    \+ naf_win(Next).
```

```wrong
?- naf_win(f).
ERROR: Illegal cut in naf_win/1: it prunes a call to an incomplete table
```
