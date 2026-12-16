# Negating a conjunction in a tabled program

A decision meeting collects arguments, some of which attack others.
An argument is accepted if no accepted argument attacks it.  The
negation covers a conjunction with a variable, `B`, that is local to
it.  tnot/1 only accepts a call to a tabled predicate, so we would need
an auxiliary tabled predicate.  not_exists/1 negates the goal
directly, with the same Well Founded Semantics as tnot/1.

```
:- table accepted/1.

accepted(A) :-
    argument(A),
    not_exists(( attacks(B, A),
                 accepted(B) )).

argument(budget_ok).
argument(costs_high).
argument(estimate_old).
argument(vendor_a).
argument(vendor_b).

attacks(costs_high,   budget_ok).
attacks(estimate_old, costs_high).
attacks(vendor_a,     vendor_b).
attacks(vendor_b,     vendor_a).
```

`estimate_old` is not attacked, so `costs_high` is rejected and
`budget_ok` is accepted.  The two vendor arguments attack each other:
whether they are accepted is undefined.  The toplevel prints the goal
instead of `true`, preceded by the residual program: the loop through
negation that makes the answer undefined.  Its `tabled_call/1` goals
come from not_exists/1, as explained below.

```
?- accepted(budget_ok).
true.

?- accepted(costs_high).
false.

?- accepted(vendor_a).
% WFS residual program
    accepted(vendor_a) :-
        tnot(tabled_call(user:(attacks(A, vendor_a), accepted(A)))).
    tabled_call(user:(attacks(vendor_b, vendor_a), accepted(vendor_b))) :-
        accepted(vendor_b).
    accepted(vendor_b) :-
        tnot(tabled_call(user:(attacks(A, vendor_b), accepted(A)))).
    tabled_call(user:(attacks(vendor_a, vendor_b), accepted(vendor_a))) :-
        accepted(vendor_a).
accepted(vendor_a).
```

With `\+` instead of not_exists/1, the program works as long as there
is no cycle, but raises an error on the vendor arguments: `\+` cannot
wait for the table of `vendor_b` while it is being computed.

```wrong
:- table naf_accepted/1.

naf_accepted(A) :-
    argument(A),
    \+ ( attacks(B, A),
         naf_accepted(B) ).
```

```wrong
?- naf_accepted(budget_ok).
true.

?- naf_accepted(vendor_a).
ERROR: Illegal cut in naf_accepted/1: it prunes a call to an incomplete table
```

Outside tabled programs, and if the negated goal does not depend on
an incomplete table, `\+` is the cheaper choice.  not_exists/1 creates
a table for every variant of the goal it negates (through
tabled_call/1).  If the facts change, these tables must be abolished
together with `accepted/1`:

```
?- abolish_table_subgoals(accepted(_)),
   abolish_table_subgoals(tabled_call(_)).
true.
```
