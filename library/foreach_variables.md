<!-- unapproved -->
# foreach/2 does not constrain the variables of a list

foreach/2 collects the solutions of the generator with findall/3.
Variables in these solutions are fresh copies.  If the generator
enumerates a list of variables, the goal constrains the copies and
the variables in the list stay free:

```wrong
:- use_module(library(aggregate)).
:- use_module(library(apply)).
:- use_module(library(clpfd)).

all_positive_wrong(Vars) :-
    foreach(member(V, Vars), V #> 0).
```

```wrong
?- all_positive_wrong([X, Y]), X = -1.
X = -1.
```

For a list of variables use maplist/2, or `ins/2` for a domain:

```
all_positive(Vars) :-
    maplist(#<(0), Vars).
```

```
?- all_positive([X, Y]), X = -1.
false.
?- [X, Y] ins 1..sup, X = -1.
false.
```

foreach/2 fits generators that produce values, such as facts or
between/3 enumerating indices.
