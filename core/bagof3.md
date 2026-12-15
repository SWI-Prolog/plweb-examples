<!-- unapproved -->
<!-- review: Make a link to group_by/4 and describe the relation -->
# Time series per sensor with bagof/3

bagof/3 groups solutions like setof/3, but keeps duplicates and the
order in which the goal produces them.  This makes it the right tool
when order and repetition matter, e.g., the readings of each sensor
in time order:

```
% reading(Sensor, Time, Celsius), stored in time order
reading(s1, 1, 20.5).
reading(s2, 1, 18.0).
reading(s1, 2, 20.5).
reading(s2, 2, 18.5).
reading(s1, 3, 21.0).

series(Sensor, Values) :-
    bagof(V, T^reading(Sensor, T, V), Values).
```

With `Sensor` unbound, series/2 enumerates the sensors that have
readings.  The repeated value 20.5 of `s1` is kept:

```
?- series(Sensor, Values).
Sensor = s1,
Values = [20.5, 20.5, 21.0] ;
Sensor = s2,
Values = [18.0, 18.5].
```

Unlike findall/3, bagof/3 fails if there are no solutions.  Here that
is what we want: a sensor without readings has no series:

```
?- series(s3, Values).
false.

?- findall(V, reading(s3, _, V), Values).
Values = [].
```

If you want the values sorted without duplicates, use setof/3.
