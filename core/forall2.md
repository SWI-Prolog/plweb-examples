<!-- unapproved -->
# Validating data with forall/2

forall/2 succeeds if the test holds for every solution of the
generator.  A typical use is checking data before processing it,
here that every line of an order names a known product and has a
positive quantity.

```
product(apple, 0.50).
product(pear,  0.75).

order_line(1001, apple, 6).
order_line(1001, pear,  2).
order_line(1002, apple, 4).
order_line(1002, plum,  3).

valid_order(Order) :-
    forall(order_line(Order, Item, Qty),
           ( product(Item, _),
             Qty > 0
           )).
```

```
?- valid_order(1001).
true.
?- valid_order(1002).
false.
```

forall/2 does not say which solution fails the test.  To find the
offending lines, ask for a solution where the test fails:

```
?- order_line(Order, Item, _), \+ product(Item, _).
Order = 1002,
Item = plum.
```

If the generator has no solutions, forall/2 succeeds.  An order
without lines is therefore valid.  Test for that separately if it
matters:

```
?- valid_order(9999).
true.
```
