<!-- unapproved -->
# Context for deeply nested calls with b_setval/2

Sometimes code deep in the call tree needs a value that its callers
do not pass, for example because it runs in a hook or callback with a
fixed number of arguments.  Here, log messages include the id of the
request being handled, without passing it to every predicate:

```
handle_request(Id, Goal) :-
    b_setval(request_id, Id),
    call(Goal).

log_message(Message) :-
    (   nb_current(request_id, Id)
    ->  format("[~w] ~w~n", [Id, Message])
    ;   format("~w~n", [Message])
    ).
```

```
?- log_message(starting).
starting
true.
?- handle_request(42, ( log_message(parsing),
                        log_message(done)
                      )).
[42] parsing
[42] done
true.
```

Backtracking undoes the assignment.  If the variable did not exist
before, it is deleted.  A failed request thus leaves no stale id:

```
?- (   handle_request(42, fail)
   ;   log_message(retry)
   ).
retry
true.
```

The value is _not_ restored when `Goal` succeeds: it remains until
Prolog backtracks over b_setval/2, so the rest of the clause after
handle_request/2 still sees id 42.

## Why not nb_setval/2?

b_setval/2 does not copy the value.  Assigning a large term is cheap
and its variables remain the variables of the caller.  nb_setval/2
copies the value, so later bindings are not seen:

```
?- b_setval(v, point(X)), X = 1, b_getval(v, V).
X = 1,
V = point(1).
```

```wrong
?- nb_setval(v, point(X)), X = 1, nb_getval(v, V).
X = 1,
V = point(_).
```

Like nb_setval/2, the variable belongs to the calling thread.  If you
can pass the value as an argument, do so: see
[state as arguments](</examples/usage/state-as-arguments>).
