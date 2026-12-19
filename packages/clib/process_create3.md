<!-- unapproved -->
# Run a command and read its output

process_create/3 runs a program directly, without a shell.  The
arguments are a list, so file names with spaces need no quoting.
`file(Name)` converts a Prolog file name to the notation of the
operating system.  With `stdout(pipe(Out))` the output of the
program can be read from the stream `Out`.

Given `notes.txt`:

```text
pear
apple
fig
```

```prolog
:- use_module(library(process)).

command_output(Exe, Args, Output) :-
    setup_call_cleanup(
        process_create(path(Exe), Args, [stdout(pipe(Out))]),
        read_string(Out, _, Output),
        close(Out)).
```

`path(Exe)` searches for the program in the directories of the
environment variable `PATH`.

```prolog
?- command_output(wc, ['-l', file('notes.txt')], Output).
Output = "3 notes.txt\n".
```

Without the option `process(PID)`, closing the last pipe waits for
the program to finish and raises an exception if its exit status is
not 0.  `grep` exits with status 1 if nothing matches:

```prolog
?- catch(command_output(grep, [kiwi, file('notes.txt')], _),
         error(process_error(_, Status), _),
         true).
Status = exit(1).
```

If a non-zero exit status is a normal result, ask for the process
id and wait for the process yourself with process_wait/2:

```prolog
command_status_output(Exe, Args, Status, Output) :-
    setup_call_cleanup(
        process_create(path(Exe), Args,
                       [stdout(pipe(Out)), process(PID)]),
        read_string(Out, _, Output),
        close(Out)),
    process_wait(PID, Status).
```

```prolog
?- command_status_output(grep, [kiwi, file('notes.txt')],
                         Status, Output).
Status = exit(1),
Output = "".

?- command_status_output(grep, [p, file('notes.txt')],
                         Status, Output).
Status = exit(0),
Output = "pear\napple\n".
```
