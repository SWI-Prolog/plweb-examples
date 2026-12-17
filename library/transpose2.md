<!-- unapproved -->
# Rows to columns with transpose/2

transpose/2 turns a list of rows into a list of columns.  It is
defined in library(clpfd), but works on any list of lists, so it is
often imported just for tables of data.  Sales per region and month:

```
:- use_module(library(clpfd), [transpose/2]).
:- use_module(library(apply)).
:- use_module(library(lists)).

% sales(Region, [Jan, Feb, Mar])
sales(north, [120,  95, 140]).
sales(south, [ 80, 110,  90]).
sales(west,  [100, 105, 130]).

monthly_totals(Totals) :-
    findall(Row, sales(_, Row), Rows),
    transpose(Rows, Months),
    maplist(sum_list, Months, Totals).
```

```
?- monthly_totals(Totals).
Totals = [300, 310, 360].
```

If the number of columns is known, unify the columns with a list of
variables to name them:

```
?- findall(Row, sales(_, Row), Rows),
   transpose(Rows, [_Jan, _Feb, Mar]),
   max_list(Mar, Best).
Rows = [[120, 95, 140], [80, 110, 90], [100, 105, 130]],
Mar = [140, 90, 130],
Best = 140.
```

All rows must have the same length.  If they do not, transpose/2
fails:

```
?- transpose([[1, 2, 3], [4, 5]], Columns).
false.
```
