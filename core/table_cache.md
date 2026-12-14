<!-- unapproved -->
# Using tabling to cache a computed result

Tabling is also a simple way to cache the result of an expensive
computation that is called many times with the same arguments, for
example a summary over a large set of facts.  The first call computes
the answer and stores it; subsequent calls just look it up.  The
message in the example shows when the body actually runs.

```
:- table price_range/3.

price_range(Category, Low, High) :-
    format("Computing range for ~w~n", [Category]),
    aggregate_all(min(P)+max(P), product(_, Category, P),
                  Low+High).

product(apple,  fruit, 0.40).
product(banana, fruit, 0.25).
product(mango,  fruit, 1.20).
product(carrot, vegetable, 0.15).
```

```
?- price_range(fruit, Low, High).
Computing range for fruit
Low = 0.25,
High = 1.2.

?- price_range(fruit, Low, High).
Low = 0.25,
High = 1.2.
```

The cache is not updated when `product/3` changes.  Use
abolish_table_subgoals/1 to clear it, or declare both predicates as
`incremental` (see table/1):

```
?- abolish_table_subgoals(price_range(_, _, _)),
   price_range(fruit, Low, High).
Computing range for fruit
Low = 0.25,
High = 1.2.
```

If the cache is used by multiple threads, consider `:- table price_range/3 as shared.`
