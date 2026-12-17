<!-- unapproved -->
# One relation for both directions with #=/2

A clock time `H:M` and the number of minutes since midnight are
related by `Minutes = 60*H + M`.  Written with is/2, the predicate
only works from the time to the minutes:

```wrong
time_minutes_is(H:M, Minutes) :-
    Minutes is 60*H + M.
```

```wrong
?- time_minutes_is(T, 615).
ERROR: Arguments are not sufficiently instantiated
```

With #=/2 and domains for the hours and minutes, the same clause
works in both directions:

```
:- use_module(library(clpfd)).

time_minutes(H:M, Minutes) :-
    H in 0..23,
    M in 0..59,
    Minutes #= 60*H + M.
```

```
?- time_minutes(10:15, Minutes).
Minutes = 615.

?- time_minutes(T, 615).
T = 10:15.
```

It also answers questions with partial information, such as the
minutes of the times on the half hour after 22:00:

```
?- time_minutes(H:30, Minutes), H #>= 22, label([H]).
H = 22,
Minutes = 1350 ;
H = 23,
Minutes = 1410.
```

The domains matter: without `M in 0..59`, 615 minutes could also
be `9:75` or `8:135`, and `time_minutes(T, 615)` would only answer
with residual constraints.
