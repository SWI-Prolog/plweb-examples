<!-- unapproved -->
# A counter shared by all threads with flag/3

flag/3 reads and updates a global, named counter in one atomic step.
All threads share it.  It is the simplest way to number things
across a program, for example to give each order a unique id:

```
next_order_id(Id) :-
    flag(order_id, Id0, Id0+1),
    Id is Id0+1.
```

A flag that was never set has the value 0:

```
?- next_order_id(A), next_order_id(B).
A = 1,
B = 2.
```

Because the update is atomic, threads that create ids at the same time
never get the same id.  After 1,000 more ids, made by as many threads
as there are cores, the counter is exactly 1,002:

```
?- concurrent_forall(between(1, 1000, _), next_order_id(_)),
   flag(order_id, N, N).
N = 1002.
```

Calling flag/3 with the same variable for the old and new value reads
the counter without changing it.

## When not to use it

The same counter as a dynamic predicate needs retract/1 and assertz/1.
Another thread can run between the two, so two threads may get the
same id unless you add with_mutex/2 or transaction/1.  A global
variable (nb_setval/2) belongs to one thread, so each thread has its
own counter.

flag/3 is global: two libraries that use the same key share the
counter.  Use a key that is specific to your code.  To count the
solutions of a goal use aggregate_all/3, and to count within one
computation pass the count as an argument.
