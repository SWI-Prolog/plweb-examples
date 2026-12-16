<!-- unapproved -->
# Each value once with distinct/2

`distinct(Witness, Goal)` returns the solutions of Goal, but skips a
solution if an earlier one bound Witness to the same value.  It
returns each solution as soon as it is found, in the order of the
goal.  This is useful to process every customer that placed an
order once:

```
:- use_module(library(solution_sequences)).

% order(Customer, Product)
order(cyd, lamp).
order(ann, desk).
order(cyd, chair).
order(bob, lamp).
order(ann, lamp).

customer(C) :-
    distinct(C, order(C, _)).

remind_all :-
    forall(customer(C),
           format("Reminder sent to ~w~n", [C])).
```

```
?- customer(C).
C = cyd ;
C = ann ;
C = bob ;
false.
?- remind_all.
Reminder sent to cyd
Reminder sent to ann
Reminder sent to bob
true.
```

setof/3 gives the same customers as a sorted list, but only after
it has found all solutions.  distinct/2 does not wait, so it also
works for a goal with infinitely many solutions if you stop it, for
example using limit/2.  The last digits of the squares:

```
?- limit(4, distinct(D, ( between(1, inf, N),
                          D is N*N mod 10 ))).
D = N, N = 1 ;
D = 4,
N = 2 ;
D = 9,
N = 3 ;
D = 6,
N = 4.
```

distinct/2 remembers every value it has returned, so it needs memory
for all distinct values.  If there are too many, use reduced/3: it
limits the size of its table, at the price of returning some
duplicates.

distinct/2 compares the values using variance (`=@=/2`), so two
different variables count as the same value.  setof/3 compares with
`==/2` and keeps both:

```wrong
?- distinct(X, member(X, [A, B, A])).
X = A ;
false.
```

```
?- setof(X, member(X, [A, B, A]), L).
L = [A, B].
```
