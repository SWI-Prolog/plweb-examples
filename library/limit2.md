<!-- unapproved -->
# The first matches in a file with limit/2

limit/2 returns at most the given number of solutions of a goal and
then stops it.  The remaining solutions are never computed.  This
makes it the right tool to search for the first few matches:

Given `server.log`:

```text
10:00:01 INFO started
10:00:05 ERROR disk full
10:00:09 INFO retry
10:00:12 ERROR disk full
10:00:15 ERROR timeout
```

```
:- use_module(library(solution_sequences)).
:- use_module(library(readutil)).

log_line(File, No, Line) :-
    read_file_to_string(File, Text, []),
    split_string(Text, "\n", "", Lines),
    nth1(No, Lines, Line).

first_errors(File, N, Errors) :-
    findall(No-Line,
            limit(N, ( log_line(File, No, Line),
                       sub_string(Line, _, _, _, "ERROR")
                     )),
            Errors).
```

```
?- first_errors('server.log', 2, Errors).
Errors = [2-"10:00:05 ERROR disk full", 4-"10:00:12 ERROR disk full"].
```

limit/2 is non-deterministic: on backtracking it returns the next
solution, up to the limit.  Because it stops the goal, it can also
take the first solutions of a goal that has infinitely many:

```
?- limit(3, ( between(1, inf, X), X mod 7 =:= 0 )).
X = 7 ;
X = 14 ;
X = 21.
```

If there are fewer solutions, limit/2 returns all of them.
`limit(1, Goal)` is the same as once/1.
