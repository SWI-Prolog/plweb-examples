<!-- unapproved -->
# Inspecting the range of a total

An order holds 1 to 3 boxes of 6 bottles and 0 to 2 packs of 4
bottles.  The relation constrains the number of bottles, without
choosing the boxes and packs:

```
:- use_module(library(clpfd)).

order_bottles([Boxes, Packs], Bottles) :-
    Boxes in 1..3,
    Packs in 0..2,
    Bottles #= 6*Boxes + 4*Packs.

bottles_range(Min, Max) :-
    order_bottles(_, Bottles),
    fd_inf(Bottles, Min),
    fd_sup(Bottles, Max).

bottles_domain(Dom, Size) :-
    order_bottles(_, Bottles),
    fd_dom(Bottles, Dom),
    fd_size(Bottles, Size).
```

fd_inf/2 and fd_sup/2 give the bounds of the total without
labeling.  The constrained variables do not appear in the answer,
so the toplevel shows no residual constraints:

```
?- bottles_range(Min, Max).
Min = 6,
Max = 26.
```

The domain is what propagation could prove, which may hold more
values than are possible.  fd_dom/2 and fd_size/2 report all 21
integers from 6 to 26:

```
?- bottles_domain(Dom, Size).
Dom = 6..26,
Size = 21.
```

Labeling finds the totals that do occur:

```
?- setof(B, Order^( order_bottles(Order, B),
                    label(Order)
                  ),
         Totals).
Totals = [6, 10, 12, 14, 16, 18, 20, 22, 26].
```
