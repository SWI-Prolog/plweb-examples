<!-- unapproved -->
# Totals per group with aggregate/3

aggregate/3 computes a count, sum, maximum, etc. for each group of
solutions, in the same way as bagof/3 groups its results.  Variables of
the goal that appear neither in the template nor after `^` define the
groups, and aggregate/3 returns one answer per group.

```
:- use_module(library(aggregate)).

% sale(Region, Product, Amount)
sale(north, pen,   120).
sale(north, ink,    80).
sale(south, pen,    50).
sale(north, pen,    40).
sale(south, paper,  60).
```

Revenue per region.  `Product^` says that the product is not a
group:

```
?- aggregate(sum(Amount), Product^sale(Region, Product, Amount),
             Total).
Region = north,
Total = 240 ;
Region = south,
Total = 110.
```

Without `^`, the groups are region and product:

```
?- aggregate(sum(Amount), sale(Region, Product, Amount), Total).
Region = north,
Product = ink,
Total = 80 ;
Region = north,
Product = pen,
Total = 160 ;
Region = south,
Product = paper,
Total = 60 ;
Region = south,
Product = pen,
Total = 50.
```

The best selling product of each region, using a witness:

```
best_seller(Region, Product) :-
    aggregate(max(Total, P),
              aggregate(sum(A), sale(Region, P, A), Total),
              max(_, Product)).
```

```
?- best_seller(Region, Product).
Region = north,
Product = pen ;
Region = south,
Product = paper.
```

An anonymous variable `_` is a variable too, so it defines groups.
This counts each sale separately instead of the sales per region:

```wrong
?- aggregate(count, sale(Region, _, _), N).
Region = north,
N = 1 ;
Region = north,
N = 1 ;
Region = north,
N = 1 ;
Region = south,
N = 1 ;
Region = south,
N = 1.
```

```
?- aggregate(count, P^A^sale(Region, P, A), N).
Region = north,
N = 3 ;
Region = south,
N = 2.
```

Unlike aggregate_all/3, aggregate/3 fails if there are no solutions,
also for `count`:

```
?- aggregate(count, P^A^sale(east, P, A), N).
false.
```
