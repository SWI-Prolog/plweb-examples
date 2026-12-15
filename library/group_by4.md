<!-- unapproved -->
# Totals per group with group_by/4

`group_by(By, Template, Goal, Bag)` collects the instances of Template
into Bag for each value of By, like `GROUP BY` in SQL.  All other
variables of Goal are ignored, so there is no need for `^`:

```
:- use_module(library(lists)).
:- use_module(library(solution_sequences)).

% sale(Region, Month, Amount)
sale(north, jan, 100).
sale(south, jan,  80).
sale(north, feb, 120).
sale(south, feb,  80).
sale(east,  feb,  50).

region_total(Region, Total) :-
    group_by(Region, Amount, sale(Region, _, Amount), Amounts),
    sum_list(Amounts, Total).
```

```
?- region_total(Region, Total).
Region = east,
Total = 50 ;
Region = north,
Total = 220 ;
Region = south,
Total = 160.
```

group_by/4 is bagof/3 with the variables turned around: you name the
variables to group by, and bagof/3 needs you to name the variables
to ignore with `^`.  So the call above is the same as
`bagof(Amount, Month^sale(Region, Month, Amount), Amounts)`.  With
bagof/3 an anonymous variable is not ignored, but groups the
solutions.  Here it splits the sales of `north` by month:

```wrong
?- bagof(Amount, sale(north, _, Amount), Amounts).
Amounts = [120] ;
Amounts = [100].
```

Like bagof/3, group_by/4 keeps duplicates, such as the two sales of
80 in `south`, and fails if there are no solutions:

```
?- region_total(west, Total).
false.
```
