<!-- unapproved -->
# Send input to a program and read its output

With `stdin(pipe(In))` and `stdout(pipe(Out))`, Prolog writes the
input of the program to `In` and reads its output from `Out`.  The
program only sees the end of its input when `In` is closed.

The obvious solution writes all input, closes `In` and then reads
the output.  This works for small data, but deadlocks if the program
writes more output than fits in the pipe while Prolog is still
writing its input: the program waits for Prolog to read and Prolog
waits for the program to read.

```wrong
:- use_module(library(process)).

filter_lines_small(Exe, Args, Lines, Output) :-
    setup_call_cleanup(
        process_create(path(Exe), Args,
                       [stdin(pipe(In)), stdout(pipe(Out))]),
        ( forall(member(Line, Lines), writeln(In, Line)),
          close(In),
          read_string(Out, _, Output)
        ),
        close(Out)).
```

Writing the input from a separate thread lets Prolog read the output
at the same time:

```prolog
:- use_module(library(process)).

filter_lines(Exe, Args, Lines, Output) :-
    setup_call_cleanup(
        process_create(path(Exe), Args,
                       [stdin(pipe(In)), stdout(pipe(Out))]),
        ( thread_create(write_lines(In, Lines), Writer),
          read_string(Out, _, Output),
          thread_join(Writer)
        ),
        close(Out)).

write_lines(Out, Lines) :-
    call_cleanup(
        forall(member(Line, Lines), writeln(Out, Line)),
        close(Out)).
```

```prolog
?- filter_lines(sort, [], [pear, apple, fig], Output).
Output = "apple\nfig\npear\n".

?- filter_lines(tr, ['a-z', 'A-Z'], [pear, apple], Output).
Output = "PEAR\nAPPLE\n".
```

If the input is a file, it is simpler to let the program read the
file itself, e.g., by passing `file(Name)` as an argument.
