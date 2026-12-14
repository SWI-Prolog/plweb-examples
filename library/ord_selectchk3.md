<!-- unapproved -->
# Taking items from a set exactly once

ord_selectchk/3 removes an element from an ordered set and fails if the
element is not present.  This makes it suitable for checking that each
item of a request is taken from a pool of available items at most once.
Below, seats are booked from a set of free seats.  The booking fails if
a seat is not free or is requested twice.

```
book_seats(Seats, Free0, Free) :-
    foldl(ord_selectchk, Seats, Free0, Free).
```

```
?- book_seats([b2, a1], [a1, a2, b1, b2], Free).
Free = [a2, b1].

?- book_seats([a1, a1], [a1, a2, b1, b2], Free).
false.

?- book_seats([c1], [a1, a2, b1, b2], Free).
false.
```

Unlike ord_del_element/3, which succeeds if the element is not in the set,
ord_selectchk/3 tells you whether something was removed.

If the first set is unbound and the second is given, ord_selectchk/3
inserts the element, failing if it is already present:

```
?- ord_selectchk(b1, Free, [a1, a2, b2]).
Free = [a1, a2, b1, b2].

?- ord_selectchk(a2, Free, [a1, a2, b2]).
false.
```
