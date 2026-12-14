```
?- scanl(plus, [1,2,3,4,5], 0, Sums).
Sums = [0, 1, 3, 6, 10, 15].
```

When considering the lists _columns_ of a table, scanl/5 combines the
accumulator with each _row_ to produce the next value in the result
list.  We illustrate this using add_row/4, which adds the values from
the row to the accumulator and prints each step.

```
add_row(A, B, Acc0, Acc) :-
    Acc is Acc0+A+B,
    format("~w + ~w + ~w = ~w~n", [Acc0, A, B, Acc]).
```

```
?- scanl(add_row, [1,2,3,4,5], [10,20,30,40,50], 0, Sums).
0 + 1 + 10 = 11
11 + 2 + 20 = 33
33 + 3 + 30 = 66
66 + 4 + 40 = 110
110 + 5 + 50 = 165
Sums = [0, 11, 33, 66, 110, 165].
```
