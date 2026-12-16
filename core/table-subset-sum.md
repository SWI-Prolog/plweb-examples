# Subset sum: table the test, not the solutions

A customer pays 1,290 without saying which invoices the payment is
for.  Which open invoices add up to exactly that amount?  This is the
_subset sum_ problem.  `subset_sum(N, Sum)` is true if some of the
invoices 1..N add up to `Sum`: each invoice is left out or taken.
Plain Prolog may try all 2^N combinations; tabling solves each pair of
`N` and `Sum` only once.

`subset_invoices/3` returns the invoices themselves.  It has the same
clauses, but is not tabled.  Instead, before it takes a branch, it
asks the tabled `subset_sum/2` whether the branch has a solution.  It
therefore never searches a branch in vain.

```
:- use_module(library(aggregate)).
:- use_module(library(lists)).

:- table subset_sum/2.

subset_sum(0, 0).
subset_sum(N, Sum) :-
    N > 0,
    N0 is N-1,
    subset_sum(N0, Sum).
subset_sum(N, Sum) :-
    N > 0,
    invoice(N, Amount),
    Sum0 is Sum-Amount,
    Sum0 >= 0,
    N0 is N-1,
    subset_sum(N0, Sum0).

subset_invoices(0, 0, []).
subset_invoices(N, Sum, Invoices) :-
    N > 0,
    N0 is N-1,
    subset_sum(N0, Sum),
    subset_invoices(N0, Sum, Invoices).
subset_invoices(N, Sum, [N|Invoices]) :-
    N > 0,
    invoice(N, Amount),
    Sum0 is Sum-Amount,
    Sum0 >= 0,
    N0 is N-1,
    subset_sum(N0, Sum0),
    subset_invoices(N0, Sum0, Invoices).

payment_invoices(Payment, Invoices) :-
    aggregate_all(count, invoice(_, _), N),
    subset_invoices(N, Payment, Invoices0),
    reverse(Invoices0, Invoices).

invoice(1, 320).
invoice(2, 1150).
invoice(3, 275).
invoice(4, 860).
invoice(5, 430).
invoice(6, 595).
invoice(7, 140).
invoice(8, 705).
```

```
?- payment_invoices(1290, Invoices).
Invoices = [4, 5] ;
Invoices = [2, 7] ;
false.

?- aggregate_all(count, current_table(_:subset_sum(_,_), _), N).
N = 112.

?- payment_invoices(1500, Invoices).
false.
```

Why not simply add the list of invoices as a third argument and
table that?  The table would then store every solution.  With 20
invoices of 50, there are 184,756 ways to pay 500, and the table
would hold all of them.  `subset_sum/2` has one table per pair of
`N` and `Sum`, holding at most one answer (112 tables for the first
query), and the generator only builds the solutions you ask for.

Adapted from David S. Warren, _Programming in Tabled Prolog_.
