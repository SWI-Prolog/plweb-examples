<!-- unapproved -->
# Finding the common pattern of terms with term_subsumer/3

term_subsumer/3 computes the most specific term that matches both of
two terms.  Where the terms differ, it puts a variable.  This is also
called _anti-unification_ or _generalisation_.  Folding it over a list
gives the common pattern of all elements, for example of logged
requests:

```
:- use_module(library(apply)).
:- use_module(library(terms)).

common_pattern([First|Terms], Pattern) :-
    foldl(term_subsumer, Terms, First, Pattern).
```

```
?- common_pattern([ request(get, "/index", 200),
                    request(get, "/about", 200),
                    request(get, "/help", 404)
                  ], Pattern).
Pattern = request(get, _, _).
```

The same differing pair of subterms gets the same variable.  This
keeps information that a pattern with independent variables loses:

```
?- term_subsumer(move(a, a), move(b, b), P).
P = move(_A, _A).
?- term_subsumer(move(a, a), move(b, c), P).
P = move(_, _).
```

Every element of the list is an instance of the result: subsumes_term/2
succeeds for each of them.
