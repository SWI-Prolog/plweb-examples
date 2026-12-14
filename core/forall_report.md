<!-- unapproved -->
# Printing a report with forall/2

forall/2 runs an action for every solution of a generator.  Here
the generator is a conjunction that selects the items whose stock
is below a minimum, and the action prints a line for each of them.

```
stock(bolt,   120).
stock(nut,      8).
stock(washer,  15).
stock(spring,   3).

low_stock_report(Min) :-
    forall(( stock(Item, Count),
             Count < Min
           ),
           format("~w~t~10|~t~d~4+~n", [Item, Count])).
```

```
?- low_stock_report(10).
nut          8
spring       3
true.
```

forall/2 is defined as `\+ (Generator, \+ Action)`.  Write
forall/2 rather than this double negation: it names the generator
and the action.
