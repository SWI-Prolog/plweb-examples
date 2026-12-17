<!-- unapproved -->
# Updating several facts at once with transaction/1

An update of dynamic data often consists of several retract/1 and
assertz/1 calls.  If one step fails or raises an exception, the data
is left half updated.  transaction/1 makes the update all or nothing:
if its goal fails or raises an exception, all changes are undone.
Other threads see either the old or the new state, never a state in
between.

```
:- dynamic stock/2.

stock(shelf, 5).
stock(store, 20).

move(From, To, N) :-
    transaction(( take(From, N),
                  put(To, N)
                )).

take(Location, N) :-
    retract(stock(Location, S0)),
    S is S0 - N,
    S >= 0,
    assertz(stock(Location, S)).

put(Location, N) :-
    retract(stock(Location, S0)),
    S is S0 + N,
    assertz(stock(Location, S)).
```

```
?- move(store, shelf, 10).
true.
?- stock(shelf, OnShelf), stock(store, InStore).
OnShelf = 15,
InStore = 10.
```

Moving more than there is fails in take/2 _after_ its retract/1.  The
transaction undoes the retract, so the stock is unchanged:

```
?- move(shelf, store, 100).
false.
?- stock(shelf, N).
N = 15.
```

Without the transaction, the failed move loses the stock of the shelf:

```wrong
move_unsafe(From, To, N) :-
    take(From, N),
    put(To, N).
```

```wrong
?- move_unsafe(shelf, store, 100).
false.
?- stock(shelf, N).
false.
```

transaction/1 runs its goal as once/1.  It only undoes changes to
dynamic predicates: other side effects, such as writing a file, stay.
