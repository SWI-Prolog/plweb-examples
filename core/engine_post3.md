<!-- unapproved -->
# An object with state: engine_post/3

An engine can hold state in the variables of the goal it runs.  The
goal loops: it fetches a request with engine_fetch/1, computes the new
state, replies with engine_yield/1 and calls itself with the new
state.  engine_post/3 sends a request and waits for the reply.

Below, an engine keeps running statistics of response times, such as
a server could collect:

```
stats_create(Engine) :-
    engine_create(_, stats_loop(0, 0), Engine).

stats_loop(Count0, Sum0) :-
    engine_fetch(Time),
    Count is Count0+1,
    Sum is Sum0+Time,
    Mean is Sum/Count,
    engine_yield(stats(Count, Mean)),
    stats_loop(Count, Sum).

stats_add(Engine, Time, Stats) :-
    engine_post(Engine, Time, Stats).
```

```
?- stats_create(_E),
   stats_add(_E, 10, S1),
   stats_add(_E, 20, S2).
S1 = stats(1, 10),
S2 = stats(2, 15).
```

The state lives in the engine, so backtracking in the caller does
not undo it.  The second request below is undone by `fail`, but the
engine still counted it:

```
?- stats_create(_E),
   stats_add(_E, 10, _),
   (   stats_add(_E, 20, _), fail
   ;   true
   ),
   stats_add(_E, 30, Stats).
Stats = stats(3, 20).
```

Only one thread at a time can run an engine.  Requests from several
threads are therefore handled one after the other and no update is
lost, without a mutex:

```
?- stats_create(_E),
   concurrent_forall(between(1, 1000, T), stats_add(_E, T, _)),
   stats_add(_E, 0, Stats).
Stats = stats(1001, 500).
```

The request and the reply are copied.  An engine without an alias is
reclaimed by garbage collection when nothing refers to it any more;
engine_destroy/1 reclaims it immediately.  The manual has a similar
example that keeps a priority queue in an engine (see
[state accumulation using engines](</pldoc/man?section=engine-state>)).
