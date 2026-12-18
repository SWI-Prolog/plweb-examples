<!-- unapproved -->
# Declaring predicates deterministic with det/1

A predicate that should succeed exactly once can be declared with
det/1.  If it fails, or succeeds and leaves a choice point, Prolog
raises an error at that predicate.  Without the declaration, such a
mistake shows up later or not at all: as a silent failure of the
whole computation, or as duplicate answers on backtracking.  Below,
order_total/2 computes the price of an order from a price list:

```
:- use_module(library(apply)).

:- det(order_total/2).
order_total(Lines, Total) :-
    foldl(add_line, Lines, 0, Total).

:- det(add_line/3).
add_line(Item-Quantity, Total0, Total) :-
    price(Item, Price),
    Total is Total0 + Price*Quantity.

price(apple, 0.50).
price(pear,  0.75).
price(apple, 0.45).
```

```
?- order_total([pear-2], Total).
Total = 1.5.
```

The price list has two prices for apples and none for kiwis.  The
errors name the predicate where things went wrong:

```
?- order_total([apple-2], Total).
ERROR: Deterministic procedure add_line/3 succeeded with a choicepoint
?- order_total([kiwi-1], Total).
ERROR: Deterministic procedure add_line/3 failed
```

The flag `determinism_error` controls what happens: `error` (the
default), `warning` or `silent`.  It also applies to `$/0` and `$/1`,
which check a part of a clause or a single goal, see
[checking determinism with `$`](</examples/core/dollar>).

det/1 combines well with [`=>/2` rules](</examples/core/ssu>):
these raise an error if no rule matches, and det/1 raises one if
the selected rule fails or leaves a choice point.
