<!-- unapproved -->
# Printing a term with repeated subterms compactly

term_factorized/3 can be used to show a large term that contains
the same subterm many times in a compact way.  Each repeated subterm
is printed once, as a separate binding.  Small subterms are not worth
a binding; we put them back into the skeleton by executing their
substitution, i.e., unifying the variable with its value.

```
print_factorized(Term) :-
    term_factorized(Term, Skeleton, Subst0),
    exclude(inline_small, Subst0, Subst),
    \+ \+ ( numbervars(Skeleton+Subst, 0, _),
            format("~p~n", [Skeleton]),
            forall(member(Var=Value, Subst),
                   format("  where ~p = ~p~n", [Var, Value]))
          ).

inline_small(Var=Value) :-
    term_size(Value, Size),
    Size < 4,
    Var = Value.
```

```
?- Addr = address("Main Street", 12, "Springfield"),
   print_factorized([ person(ann, f(1), Addr),
                      person(bob, f(1), Addr),
                      person(eve, f(2), Addr)
                    ]).
[person(ann,f(1),A),person(bob,f(1),A),person(eve,f(2),A)]
  where A = address("Main Street",12,"Springfield")
Addr = address("Main Street", 12, "Springfield").
```

This also works for cyclic terms.  The skeleton is always acyclic and
the cycles are visible in the bindings:

```
?- X = node(a, [node(b, [X])]), print_factorized(X).
A
  where A = node(a,[node(b,[A])])
X = node(a, [node(b, [X])]).
```
