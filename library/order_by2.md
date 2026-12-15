# The largest files with order_by/2

order_by/2 returns the solutions of a goal sorted on the bindings
of one or more variables, one solution at a time.  Each element of
the list is `asc(Term)` or `desc(Term)`; later elements order the
solutions that are equal on the earlier ones.

```
:- use_module(library(solution_sequences)).

% file(Name, Bytes)
file('main.pl',   1200).
file('util.pl',    800).
file('db.pl',     1200).
file('test.pl',    300).
file('server.pl', 2500).

largest(N, Name, Bytes) :-
    limit(N, order_by([desc(Bytes), asc(Name)],
                      file(Name, Bytes))).
```

```
?- largest(3, Name, Bytes).
Name = 'server.pl',
Bytes = 2500 ;
Name = 'db.pl',
Bytes = 1200 ;
Name = 'main.pl',
Bytes = 1200.
```

Without `asc(Name)`, the files of equal size keep the order of the
facts:

```
?- order_by([desc(B)], file(N, B)).
B = 2500,
N = 'server.pl' ;
B = 1200,
N = 'main.pl' ;
B = 1200,
N = 'db.pl' ;
B = 800,
N = 'util.pl' ;
B = 300,
N = 'test.pl'.
```

Unlike limit/2 and distinct/2, order_by/2 must compute all solutions
before it can return the first, so it cannot handle goals with
infinitely many solutions.
