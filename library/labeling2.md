<!-- unapproved -->
# Finding the best plan with labeling/2

A workshop makes tables and chairs.  A table needs 4 boards and 3
hours and earns 30; a chair needs 1 board and 2 hours and earns 10.
There are 20 boards and 24 hours.  The relation only posts the
constraints:

```
:- use_module(library(clpfd)).

plan_profit([Tables, Chairs], Profit) :-
    [Tables, Chairs] ins 0..sup,
    4*Tables + Chairs #=< 20,
    3*Tables + 2*Chairs #=< 24,
    Profit #= 30*Tables + 10*Chairs.
```

The option `max(Profit)` makes labeling/2 produce the plans in
decreasing order of profit.  Use once/1 to stop after the first,
which is the best:

```
?- plan_profit(Plan, Profit),
   once(labeling([max(Profit)], Plan)).
Plan = [3, 7],
Profit = 160.
```

Other plans may be just as good.  Fix the profit to find them:

```
?- plan_profit(Plan, 160), label(Plan).
Plan = [3, 7] ;
Plan = [4, 4].
```

The option `ff` (first fail) labels the variable with the smallest
domain first.  It does not change the set of solutions, but it
changes the order of the search, and thus the first solution:

```
?- X in 1..3, Y in 1..2, X #\= Y,
   label([X, Y]).
X = 1,
Y = 2 ;
X = 2,
Y = 1 ;
X = 3,
Y = 1 ;
X = 3,
Y = 2.
```

```
?- X in 1..3, Y in 1..2, X #\= Y,
   labeling([ff], [X, Y]).
X = 2,
Y = 1 ;
X = 3,
Y = 1 ;
X = 1,
Y = 2 ;
X = 3,
Y = 2.
```

Here `ff` labels `Y` first.  In large problems, labeling the most
constrained variables first finds dead ends early, which can make
the search much faster.
