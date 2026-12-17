<!-- unapproved -->
# Scheduling jobs on a single machine

A workshop has one machine that handles one job at a time.  Each job
has a duration, a release time (the earliest start) and a due time,
and all jobs must be done by a common `Deadline`.  serialized/2
states that no two jobs overlap; the times become bounds on the
start of each job.

```prolog
:- use_module(library(clpfd)).

% job(Name, Duration, Release, Due)
job(cut,   3, 0, 12).
job(drill, 2, 2,  6).
job(paint, 4, 0, 12).
job(pack,  1, 7, 12).

schedule(Deadline, Jobs, Starts) :-
    findall(Job, job(Job, _, _, _), Jobs),
    maplist(job_start_duration(Deadline), Jobs, Starts,
            Durations),
    serialized(Starts, Durations).

job_start_duration(Deadline, Job, Start, Duration) :-
    job(Job, Duration, Release, Due),
    Start #>= Release,
    Start + Duration #=< Due,
    Start + Duration #=< Deadline.
```

label/1 enumerates the schedules:

```prolog
?- schedule(10, Jobs, Starts), label(Starts).
Jobs = [cut, drill, paint, pack],
Starts = [0, 3, 5, 9] ;
Jobs = [cut, drill, paint, pack],
Starts = [6, 4, 0, 9].
```

Without labeling, the answer shows the start times that remain
possible and the pending constraint.  The propagation of serialized/2
is weak: the jobs take 10 time units together, so they cannot be done
by 9, but only labeling finds out:

```wrong
?- schedule(9, Jobs, Starts).
Jobs = [cut, drill, paint, pack],
Starts = [_A, _B, _C, _D],
_A in 0..5,
serialized([_A, _B, _C, _D], [3, 2, 4, 1]),
_B in 2..4,
_C in 0..4,
_D in 7..8.
```

```prolog
?- schedule(9, Jobs, Starts), label(Starts).
false.
```

The durations must be integers.  If several jobs may run at the same
time, e.g., on a machine with more capacity, use cumulative/2.
