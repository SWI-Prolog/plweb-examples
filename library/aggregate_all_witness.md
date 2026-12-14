<!-- unapproved -->
# Finding the best solution with aggregate_all/3

The templates `max(Expr, Witness)` and `min(Expr, Witness)` return the
extreme value together with a term from the solution that produced it.
This avoids collecting all solutions and sorting them just to pick the
best one.

```
% connection(From, To, Mode, Minutes)
connection(amsterdam, paris,  train, 200).
connection(amsterdam, paris,  plane,  75).
connection(amsterdam, paris,  bus,   480).
connection(amsterdam, berlin, train, 370).
connection(amsterdam, berlin, plane,  80).

fastest(From, To, Mode, Minutes) :-
    aggregate_all(min(M, Md), connection(From, To, Md, M),
                  min(Minutes, Mode)).
```

```
?- fastest(amsterdam, paris, Mode, Minutes).
Mode = plane,
Minutes = 75.

?- fastest(amsterdam, london, Mode, Minutes).
false.
```

The witness can be any term, for example to return both ends of the
longest connection:

```
?- aggregate_all(max(M, From-To), connection(From, To, _, M),
                 max(Max, Route)).
Max = 480,
Route = amsterdam-paris.
```

The value must be a number; otherwise an error is raised.  To find
the largest term in the standard order of terms, use max_member/2.

Use `set(Template)` to collect the distinct answers as a sorted list, or
`count` together with distinct/2 to count them:

```
?- aggregate_all(set(To), connection(amsterdam, To, _, _),
                 Destinations).
Destinations = [berlin, paris].

?- aggregate_all(count,
                 distinct(To, connection(amsterdam, To, _, _)),
                 N).
N = 2.
```
