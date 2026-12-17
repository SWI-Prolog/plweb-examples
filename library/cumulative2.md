<!-- unapproved -->
# Scheduling jobs for a small crew with cumulative/2

A crew of three workers has a number of jobs to do.  Each job takes
some days and needs some workers.  cumulative/2 ensures that on no
day the jobs that run need more than three workers.  Each job becomes
a `task(Start, Days, End, Workers, Id)` term.  We minimise the day
`Done` on which all jobs are finished.

```prolog
:- use_module(library(clpfd)).
:- use_module(library(apply)).
:- use_module(library(pairs)).

% job(Name, Days, Workers)
job(kitchen,  4, 2).
job(bathroom, 3, 2).
job(roof,     2, 3).
job(garden,   3, 1).
job(fence,    2, 1).

job_task(Name-Start, task(Start, Days, _End, Workers, Name)) :-
    job(Name, Days, Workers).

ends_by(Day, task(_, _, End, _, _)) :-
    End #=< Day.

plan(Schedule, Done) :-
    findall(Name-_, job(Name, _, _), Schedule),
    maplist(job_task, Schedule, Tasks),
    pairs_values(Schedule, Starts),
    Starts ins 0..30,
    Done in 0..30,
    maplist(ends_by(Done), Tasks),
    cumulative(Tasks, [limit(3)]),
    labeling([min(Done)], [Done|Starts]).
```

```prolog
?- once(plan(Schedule, Done)).
Schedule = [kitchen-0, bathroom-4, roof-7, garden-0, fence-3],
Done = 9.
```

The jobs need 25 worker-days, so three workers need at least 9 days:
the plan is optimal.  The roof needs the whole crew, so it runs
alone; the garden and fence jobs fill the gaps next to the kitchen
and bathroom.

All task arguments must have a bounded domain.  Without
`Starts ins 0..30`, cumulative/2 raises an instantiation error.
