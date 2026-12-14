<!-- unapproved -->
# Storing cyclic terms in the database

Cyclic terms cannot be stored as a clause, nor in a trie.  Using
term_factorized/3 we can store an acyclic representation and restore
the cyclic term when it is retrieved.  Restoring simply unifies every
`Var = Value` pair of the substitution.

```
:- dynamic stored/3.

store(Key, Term) :-
    term_factorized(Term, Skeleton, Subst),
    assertz(stored(Key, Skeleton, Subst)).

fetch(Key, Term) :-
    stored(Key, Term, Subst),
    maplist(bind, Subst).

bind(Value=Value).
```

```wrong
?- X = f(X), assertz(stored(x, X, [])).
ERROR: Cannot represent due to `cyclic_term'
```

```
?- X = [a,b|X], store(loop, X).
X = [a, b|X].

?- stored(loop, Skeleton, Subst).
Subst = [Skeleton=[a, b|Skeleton]].

?- fetch(loop, T), T = [A,B,C,D|_].
T = [a, b|T],
A = C, C = a,
B = D, D = b.
```
