# Unbounded knapsack: cutting a cable for the best price

A shop sells cable in pieces of 2, 4, 6, 8 and 10 metres, and longer
pieces fetch a better price per metre.  How should a roll of 48
metres be cut to earn the most?  Any number of pieces of each length
may be cut, and a remainder may be left over.

`length_revenue(Length, Revenue)` tries every piece as the first cut
and recurses on the rest.  The `max` mode keeps only the best revenue
per length, so each length is solved once.

```
:- table length_revenue(_,max).

length_revenue(Length, 0) :-
    Length >= 0.
length_revenue(Length, Revenue) :-
    piece(Size, Price),
    Rest is Length-Size,
    Rest >= 0,
    length_revenue(Rest, Revenue0),
    Revenue is Revenue0+Price.

% piece(Size, Price)
piece(10, 18).
piece(8,  14).
piece(6,  10).
piece(4,  6).
piece(2,  2).
```

```
?- length_revenue(48, Revenue).
Revenue = 86.

?- length_revenue(49, Revenue).
Revenue = 86.
```

The best cut is four pieces of 10 and one of 8 (4×18 + 14).  With 49
metres the extra metre is left over.

Adapted from David S. Warren, _Programming in Tabled Prolog_.
