<!-- unapproved -->
# Numbering solutions with call_nth/2

`call_nth(Goal, N)` is true when Goal succeeds for the N-th time.
With N unbound, it numbers the solutions, which is handy to print
a numbered list:

```
:- use_module(library(solution_sequences)).

% task(Name, Hours)
task(design, 8).
task(build, 20).
task(test, 12).
task(release, 2).

print_long_tasks(Min) :-
    forall(call_nth(( task(Name, Hours), Hours >= Min ), N),
           format("~d. ~w (~d hours)~n", [N, Name, Hours])).
```

```
?- print_long_tasks(10).
1. build (20 hours)
2. test (12 hours)
true.
```

With N bound, call_nth/2 returns only the N-th solution.  It stops
the goal at that solution and succeeds deterministically, or fails if
there are fewer solutions.  This also tests whether there are at
least N solutions, without computing them all:

```
?- call_nth(task(Name, _), 2).
Name = build.
?- call_nth(task(_, _), 5).
false.
```

For the elements of a list, use nth1/3.
