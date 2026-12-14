<!-- unapproved -->
<!-- review: You don't have to get the PID and wait for it.  If you do not get the pid, reading will block until end-of-file -->
# Reading the output of an external command

Setup creates the process and the pipe.  Both must be released
however Goal ends, so Cleanup closes the pipe and waits for the
process.  Waiting also collects the exit status.  If you leave it
out, the process stays a zombie until Prolog exits.

```
:- use_module(library(process)).

command_output(Exe, Args, Output, Status) :-
    setup_call_cleanup(
        process_create(Exe, Args,
                       [ stdout(pipe(Out)),
                         process(PID)
                       ]),
        read_string(Out, _, Output),
        ( close(Out),
          process_wait(PID, Status)
        )).
```

```
?- command_output(path(uname), ['-s'], Out, Status).
Out = "Linux\n",
Status = exit(0).
?- command_output(path(false), [], Out, Status).
Out = "",
Status = exit(1).
```

Status is bound by Cleanup.  This works here because read_string/3 is
deterministic, so Cleanup has run when setup_call_cleanup/3 returns.
If Goal leaves a choice point, Cleanup runs later and Status may still
be unbound.
