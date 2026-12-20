# Limiting the time a goal may take

call_with_time_limit/2 runs a goal and raises the exception
`time_limit_exceeded` if the goal does not complete within the given
number of seconds (wall time).  This is useful for search problems
that may take too long, or for a goal that waits for a slow service.

The predicate below reports whether a goal succeeded, failed or ran
out of time:

```prolog
:- use_module(library(time)).

goal_status(Goal, Seconds, Status) :-
    catch(( call_with_time_limit(Seconds, Goal)
          ->  Status = true
          ;   Status = false
          ),
          time_limit_exceeded,
          Status = timeout).
```

```prolog
?- goal_status(sleep(0.01), 1, Status).
Status = true.

?- goal_status(member(x, [a, b]), 1, Status).
Status = false.

?- goal_status(( between(1, inf, X), X < 0 ), 0.1, Status).
Status = timeout.
```

The goal is called as in once/1: only its first solution is used.

```prolog
?- call_with_time_limit(1, member(X, [a, b, c])).
X = a.
```

If time limits are nested, use call_with_time_limit/3.  It raises
`time_limit_exceeded(Context)`, so you can tell which limit expired:

```prolog
?- catch(call_with_time_limit(0.1, sleep(5), sleeping),
         time_limit_exceeded(Context),
         true).
Context = sleeping.
```

@see call_with_inference_limit/2 and call_with_depth_limit/2.
