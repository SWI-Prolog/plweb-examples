<!-- unapproved -->
# A term with fresh arguments using functor/3

Given a name and an arity, functor/3 creates a term whose arguments
are fresh variables.  Such a _most general_ term matches every clause
of a predicate.  It is the common way to go from a predicate indicator
`Name/Arity` to a head that you can pass to clause/2, retractall/1 or
predicate_property/2.  Below, clear_all/1 empties a list of dynamic
predicates:

```
:- use_module(library(apply)).

:- dynamic visited/1, edge/2.

visited(a).
edge(a, b).
edge(b, c).

clear_all(PIs) :-
    maplist(clear, PIs).

clear(Name/Arity) :-
    functor(Head, Name, Arity),
    retractall(Head).
```

```
?- clear_all([visited/1, edge/2]).
true.
?- edge(X, Y).
false.
```

In the other direction, functor/3 gives the name and arity of a term.
An atom or a number is a term with arity 0:

```
?- functor(edge(a, b), Name, Arity).
Name = edge,
Arity = 2.
?- functor(edge, Name, Arity).
Name = edge,
Arity = 0.
?- functor(Term, edge, 2).
Term = edge(_, _).
```

pi_head/2 from library(prolog_code) does the same conversion for
predicate indicators, also for `Name//Arity` and `Module:Name/Arity`.

## Compounds without arguments

functor/3 cannot handle SWI-Prolog's compounds without arguments,
such as `edge()`.  With arity 0, functor/3 always creates an atom.
Use functor/4 or compound_name_arity/3 if your code must handle
these:

```wrong
?- functor(edge(), Name, Arity).
ERROR: Domain error: `compound_non_zero_arity' expected, found `edge()'
```

```
?- functor(edge(), Name, Arity, Type).
Name = edge,
Arity = 0,
Type = compound.
```
