<!-- unapproved -->
<!-- review: the first clode block consists of a wrong and a correct example -->
# Values that survive backtracking

A value stored with nb_setval/2 is kept when Prolog backtracks.  A
value stored with b_setval/2 is undone.  The query below counts in a
failure-driven loop.  Only the nb_ version keeps the count:

```
?- b_setval(v, 0),
   (   between(1, 3, _),
       b_getval(v, C0), C is C0+1, b_setval(v, C),
       fail
   ;   b_getval(v, N)
   ).
N = 0.
?- nb_setval(v, 0),
   (   between(1, 3, _),
       nb_getval(v, C0), C is C0+1, nb_setval(v, C),
       fail
   ;   nb_getval(v, N)
   ).
N = 3.
```

## When not to use it: counting solutions

It is tempting to wrap this in a predicate:

```wrong
count_solutions(Goal, Count) :-
    nb_setval(solutions, 0),
    (   call(Goal),
        nb_getval(solutions, C0),
        C is C0+1,
        nb_setval(solutions, C),
        fail
    ;   nb_getval(solutions, Count)
    ).
```

This does not work when calls are nested.  All calls share the single
variable `solutions`, so the inner call resets the counter of the
outer one:

```wrong
?- count_solutions(member(_, [a,b,c]), N).
N = 3.
?- count_solutions((member(_, [a,b]),
                    count_solutions(member(_, [1,2,3]), _)), N).
N = 4.
```

Use aggregate_all/3 instead.  It is reentrant and does not need a
global name:

```
?- aggregate_all(count,
                 ( member(_, [a,b]),
                   aggregate_all(count, member(_, [1,2,3]), _)
                 ),
                 N).
N = 2.
```
