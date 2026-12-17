<!-- unapproved -->
# Enumerating solutions with label/1

To pay 7 cents with coins of 1, 2 and 5 cents, the relation below
posts constraints on the number of coins of each kind.  It does not
search: the answer shows the remaining constraints.

```
:- use_module(library(clpfd)).
:- use_module(library(aggregate)).

amount_coins(Amount, [Ones, Twos, Fives]) :-
    [Ones, Twos, Fives] ins 0..Amount,
    Ones + 2*Twos + 5*Fives #= Amount.
```

```
?- amount_coins(7, [O, T, F]).
O in 0..7,
O+2*T+5*F#=7,
T in 0..3,
F in 0..1.
```

label/1 assigns values to the variables, producing all solutions
on backtracking:

```
?- amount_coins(7, Coins), label(Coins).
Coins = [0, 1, 1] ;
Coins = [1, 3, 0] ;
Coins = [2, 0, 1] ;
Coins = [3, 2, 0] ;
Coins = [5, 1, 0] ;
Coins = [7, 0, 0].
```

Keep posting the constraints and labeling apart.  The same relation
then answers other questions, such as counting the ways to pay a
euro:

```
?- aggregate_all(count,
                 ( amount_coins(100, Coins),
                   label(Coins)
                 ),
                 Count).
Count = 541.
```
