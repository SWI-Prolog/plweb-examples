<!-- unapproved -->
# Giving change with the fewest coins

scalar_product/4 constrains a weighted sum: the sum of each
coefficient times its variable.  A vending machine must pay out an
amount using the coins it still has.  The coin values are the
coefficients, the number of coins of each value are the variables:

```
:- use_module(library(clpfd)).
:- use_module(library(pairs)).

% till(Value, Stock): coins in cents and how many are left
till(50, 1).
till(20, 3).
till(10, 0).
till(5,  1).
till(2,  5).
till(1,  1).

change(Amount, Change) :-
    findall(Value-Stock, till(Value, Stock), Till),
    pairs_keys_values(Till, Values, Stocks),
    maplist(coin_count, Stocks, Counts),
    scalar_product(Values, Counts, #=, Amount),
    sum(Counts, #=, NCoins),
    once(labeling([min(NCoins)], Counts)),
    pairs_keys_values(Change, Values, Counts).

coin_count(Stock, Count) :-
    Count in 0..Stock.
```

Taking the largest coin first would pay 60 cents as 50+5+2+2+1, five
coins.  Minimising the number of coins finds three:

```
?- change(60, Change).
Change = [50-0, 20-3, 10-0, 5-0, 2-0, 1-0].
```

If the till cannot pay the amount exactly, change/2 fails:

```
?- change(17, Change).
false.
```

`labeling([min(NCoins)], Counts)` returns the solutions in order of
increasing NCoins.  once/1 keeps only the first, the best.
