<!-- unapproved -->
# The variables of foreach/2

foreach/2 proves an instance of the goal for each solution of the
generator.  In each instance, the variables that the goal shares
with the generator have the value of that solution.  The other
variables are not copied: the elements of the list below are the
same variables in every instance, so each instance constrains one
of them:

```
:- use_module(library(aggregate)).
:- use_module(library(clpfd)).

squares(N, Squares) :-
    length(Squares, N),
    foreach(nth1(I, Squares, S), S #= I*I).
```

```
?- squares(4, L).
L = [1, 4, 9, 16].
```

A variable that appears only in the goal is also the same in every
instance.  Here `I2` must be 1 in the first instance and 4 in the
second, so the goal fails:

```wrong
squares_wrong(N, Squares) :-
    length(Squares, N),
    foreach(nth1(I, Squares, S), (I2 is I*I, S #= I2)).
```

```wrong
?- squares_wrong(2, L).
false.
```

Compute such values in the generator, so they are part of each
solution:

```
squares_gen(N, Squares) :-
    length(Squares, N),
    foreach(( nth1(I, Squares, S), I2 is I*I ), S #= I2).
```

```
?- squares_gen(4, L).
L = [1, 4, 9, 16].
```

Versions up to SWI-Prolog 11.1.1 constrained copies of the list
elements, so squares/2 left the list unbound.
