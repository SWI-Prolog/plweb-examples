<!-- unapproved -->
# Walking any compound term with compound_name_arguments/3

Code that walks over arbitrary terms takes each compound term apart,
processes its arguments and builds the result.
compound_name_arguments/3 does this for all compound terms, including
SWI-Prolog's compounds without arguments such as `now()`.  `=../2`
raises an error on these.  The walk below replaces every occurrence
of one subterm by another:

```
:- use_module(library(apply)).

replace(Old, New, Term0, Term) :-
    Term0 == Old,
    !,
    Term = New.
replace(Old, New, Term0, Term) :-
    compound(Term0),
    !,
    compound_name_arguments(Term0, Name, Args0),
    maplist(replace(Old, New), Args0, Args),
    compound_name_arguments(Term, Name, Args).
replace(_, _, Term, Term).
```

```
?- replace(x, 3, f(x, g(x, now()), [x]), T).
T = f(3, g(3, now()), [3]).
?- replace(now(), 1700, f(now()), T).
T = f(1700).
```

Lists are compound terms too, so the walk also replaces the elements
of `[x]`.  The first clause uses `==/2`, so a variable in `Term0` is
only replaced if `Old` is that same variable.

library(terms) provides this walk as mapsubterms/3 and foldsubterms/4.
Use compound_name_arity/3 if you only need the name and arity of a
compound.
