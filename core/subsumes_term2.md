<!-- unapproved -->
# Removing redundant patterns with subsumes_term/2

subsumes_term(General, Specific) is true if `Specific` is an instance
of `General`: `General` can be made equal to `Specific` by binding only
variables of `General`.  It binds nothing.  Below, a list of access
rules is simplified by removing rules that a more general rule already
covers:

```
:- use_module(library(apply)).
:- use_module(library(lists)).

simplify(Rules, Simple) :-
    exclude(covered(Rules), Rules, Simple).

covered(Rules, Rule) :-
    member(General, Rules),
    subsumes_term(General, Rule),
    \+ subsumes_term(Rule, General).
```

```
?- simplify([ allow(read, _),
              allow(read, report),
              allow(write, report),
              allow(_, public)
            ], Rules).
Rules = [allow(read, _), allow(write, report), allow(_, public)].
```

The second test avoids removing both copies of a rule that occurs
twice, as each of them subsumes the other.

## Unification is not the same

`allow(read, _)` and `allow(_, public)` unify, but neither is an
instance of the other: one allows reading everything, the other
allows everything on public data.  A test with unification removes
both:

```wrong
covered_unify(Rules, Rule) :-
    member(General, Rules),
    General \== Rule,
    \+ \+ General = Rule.
```

```wrong
?- exclude(covered_unify([allow(read, _), allow(_, public)]),
           [allow(read, _), allow(_, public)], Rules).
Rules = [].
```

subsumes_term/2 is ISO.  library(terms) still provides the older
subsumes_chk/2 for compatibility.
