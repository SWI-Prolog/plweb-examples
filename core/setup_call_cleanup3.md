<!-- unapproved -->
# Reading the output of an external command

Setup creates the process and the pipe.  Cleanup closes the pipe,
however Goal ends.  read_string/3 reads until end of file, which is
when the process terminates.

```
:- use_module(library(process)).

command_output(Exe, Args, Output) :-
    setup_call_cleanup(
        process_create(Exe, Args, [stdout(pipe(Out))]),
        read_string(Out, _, Output),
        close(Out)).
```

```
?- command_output(path(uname), ['-s'], Out).
Out = "Linux\n".
```

As we do not ask for the process id, process_create/3 waits for the
process when the pipe is closed.  If the process does not exit with
status 0, close/1 raises an exception:

```
?- catch(command_output(path(false), [], _),
         error(process_error(_, Status), _),
         true).
Status = exit(1).
```

Use the option process(PID) and process_wait/2 if you need the exit
status.
