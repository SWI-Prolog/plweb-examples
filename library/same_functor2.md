<!-- unapproved -->
# Replacing a fact of any predicate with same_functor/2

same_functor/2 is true if two terms have the same name and arity.  If
the second term is unbound, it becomes a term with that name, arity
and fresh arguments.  This makes it easy to write generic code over
facts.  Below, update_fact/1 replaces the fact with the same first
argument (the key) by a new one, for any dynamic predicate:

```
:- use_module(library(terms)).

:- dynamic price/2, stock/2.

price(apple, 10).
stock(apple, 5).

update_fact(New) :-
    same_functor(New, Old),
    arg(1, New, Key),
    arg(1, Old, Key),
    retractall(Old),
    assertz(New).
```

```
?- update_fact(price(apple, 12)), update_fact(stock(pear, 3)).
true.
?- price(apple, P).
P = 12.
?- stock(Item, N).
Item = apple,
N = 5 ;
Item = pear,
N = 3.
```

`Old` is `price(apple, _)` for the first call, so retractall/1
removes only the old price of apples.  Other threads may see the
moment between the retract and the assert; use transaction/1 if that
matters.

same_functor/2 is the same as `functor(T1, N, A), functor(T2, N, A)`.
same_functor/3 also returns the arity.
