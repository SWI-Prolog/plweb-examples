<!-- unapproved -->
# Bytes per status code with foldall/4

foldall/4 calls the folder for each solution of a goal, without
first collecting the solutions in a list.  Here the folder adds the
size of each request to a dict that maps HTTP status codes to the
total number of bytes sent.

```
:- use_module(library(aggregate)).

request('/index.html', 200, 5120).
request('/missing',    404,  310).
request('/about.html', 200, 2048).
request('/api/data',   500,  120).

add_bytes(Status, Bytes, Totals0, Totals) :-
    (   get_dict(Status, Totals0, Sum0)
    ->  Sum is Sum0 + Bytes
    ;   Sum = Bytes
    ),
    put_dict(Status, Totals0, Sum, Totals).
```

```
?- foldall(add_bytes(Status, Bytes),
           request(_, Status, Bytes),
           #{}, Totals).
Totals = #{200:7168, 404:310, 500:120}.
```

The folder is called as `call(Folder, V0, V)` after the goal has
bound its variables.  If you write the folder as a lambda, declare
the variables it shares with the goal as free.  Otherwise the
lambda in a compiled clause does not see their values, although
the same call typed at the toplevel works:

```wrong
:- use_module(library(apply)).
:- use_module(library(yall)).

total_bytes_wrong(Total) :-
    foldall([S0, S]>>(S is S0 + B),
            request(_, _, B), 0, Total).
```

```wrong
?- total_bytes_wrong(Total).
ERROR: Arguments are not sufficiently instantiated
```

```
total_bytes(Total) :-
    foldall({B}/[S0, S]>>(S is S0 + B),
            request(_, _, B), 0, Total).
```

```
?- total_bytes(Total).
Total = 7598.
```

For a plain sum, `aggregate_all(sum(B), ...)` is simpler; use
foldall/4 when the operation is your own.
