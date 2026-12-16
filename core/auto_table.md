# Let Prolog decide what to table

The directive auto_table/0 analyses the file in which it appears
after the file is loaded.  It finds the cycles in the call graph and
tables enough predicates to break each of them.  For a Datalog
program, a program without compound terms, this guarantees that all
queries terminate.  Below, `avoids/2` is a transitive closure over a
debt relation with a cycle: Bill and Carl owe each other.  Without a
table, `avoids(andy, Who)` runs out of stack.

```
:- auto_table([verbose(false)]).

avoids(Person, Other) :-
    owes(Person, Other).
avoids(Person, Other) :-
    owes(Person, Creditor),
    avoids(Creditor, Other).

same_generation(X, X).
same_generation(X, Y) :-
    parent(Parent1, X),
    same_generation(Parent1, Parent2),
    parent(Parent2, Y).

owes(andy, bill).
owes(bill, carl).
owes(carl, bill).

parent(ann, bob).
parent(ann, cat).
parent(bob, dan).
parent(cat, eve).
```

```
?- findall(Who, avoids(andy, Who), Whos).
Whos = [bill, carl].

?- findall(Y, same_generation(dan, Y), Ys).
Ys = [dan, eve].
```

Without the option `verbose(false)` of auto_table/1, loading prints
a message for each predicate that is tabled.  Later, use
predicate_property/2 to find out:

```
?- predicate_property(avoids(_, _), tabled).
true.

?- predicate_property(owes(_, _), tabled).
false.
```

## Recursion on a list

Outside Datalog, auto_table/0 is less useful.  It also tables a
predicate that walks down a list, creating a table for each suffix of
the list.  A mode declaration that says the list is input (`+`)
tells it that this recursion terminates:

```
:- mode(debt_total(+, -)).

debt_total([], 0).
debt_total([Amount|Amounts], Total) :-
    debt_total(Amounts, Total0),
    Total is Total0+Amount.
```

```
?- predicate_property(debt_total(_, _), tabled).
false.
```

The option `structural(true)` makes this assumption for every
predicate of the file that calls itself directly with a proper
subterm of an argument, such as the tail of a list or an argument
obtained with arg/3.  Recursion that steps a number in the same
direction in every recursive call, such as `N1 is N-1`, is never
tabled: it cannot call the same goal twice.

Adapted from David S. Warren, _Programming in Tabled Prolog_.
