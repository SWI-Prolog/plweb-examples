<!-- unapproved -->
# A sparse polynomial as a dict with integer keys

Dict keys can be small integers, so a dict can serve as a sparse
array.  Below, a polynomial maps each exponent to its coefficient:
`#{0:1, 2:3}` is 3x² + 1.  get_dict/3 enumerates the terms, and
put_dict/4 and del_dict/4 update them:

```
:- use_module(library(aggregate)).
:- use_module(library(apply)).

poly_value(Poly, X, Value) :-
    aggregate_all(sum(C*X^E), get_dict(E, Poly, C), Value).

poly_add(Poly1, Poly2, Poly) :-
    dict_pairs(Poly2, _, Terms),
    foldl(add_term, Terms, Poly1, Poly).

add_term(E-C, Poly0, Poly) :-
    (   get_dict(E, Poly0, C0)
    ->  C1 is C0+C
    ;   C1 = C
    ),
    (   C1 =:= 0
    ->  del_dict(E, Poly0, _, Poly)
    ;   put_dict(E, Poly0, C1, Poly)
    ).
```

```
?- poly_value(#{0:1, 2:3}, 2, Value).
Value = 13.
?- poly_add(#{0:1, 2:3}, #{1:2, 2: -3, 1000:1}, Poly).
Poly = #{0:1, 1:2, 1000:1}.
```

A dict keeps its keys sorted, so it finds a key with a binary search.
But put_dict/4 copies the whole dict, so a dict suits small arrays
that are mostly read.  The keys must be atoms or integers up to the
flag `max_tagged_integer`.  For larger keys, other terms as keys or
many updates, use library(rbtrees) or library(assoc).  Compare with
the [other array representations](</examples/usage/arrays>).
