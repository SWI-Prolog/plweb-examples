<!-- unapproved -->
# Reporting over a fact base with aggregate_all/3

aggregate_all/3 is the usual way to compute a single number from all
solutions of a goal without first collecting them in a list.

```
% order_line(OrderId, Customer, Product, Quantity, UnitPrice)
order_line(1, alice, pen,      10,  2).
order_line(1, alice, notebook,  3,  5).
order_line(2, bob,   pen,       5,  2).
order_line(3, alice, stapler,   1, 12).
order_line(4, carol, notebook, 20,  4).
```

Count, and count subject to a condition:

```
?- aggregate_all(count, order_line(_, alice, _, _, _), N).
N = 3.

?- aggregate_all(count,
                 (order_line(_, _, _, Q, _), Q >= 10),
                 N).
N = 2.
```

The argument of `sum`, `max` and `min` is an arithmetic expression that is
evaluated for each solution:

```
?- aggregate_all(sum(Q*P), order_line(_, alice, _, Q, P),
                 Revenue).
Revenue = 47.
```

Several aggregates can be computed in a single pass by combining them
in a compound template.  This computes an average:

```
average_quantity(Product, Avg) :-
    aggregate_all(sum(Q)+count, order_line(_, _, Product, Q, _),
                  Sum+Count),
    Count > 0,
    Avg is Sum/Count.
```

```
?- average_quantity(notebook, Avg).
Avg = 11.5.
```

For a goal without solutions, `count` and `sum` produce 0, while `max`
and `min` fail:

```
?- aggregate_all(sum(Q), order_line(_, dave, _, Q, _), Sum).
Sum = 0.

?- aggregate_all(max(Q), order_line(_, dave, _, Q, _), Max).
false.
```
