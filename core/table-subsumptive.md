# Subsumptive tabling: answer specific calls from a general table

By default, tabling creates a table for each *variant* of a call.  If
`subclass_of(_, _)` has been computed completely, a later call
`subclass_of(parrot, animal)` still creates a new table and computes
its answer again.  With `as subsumptive`, a call that is an instance of
a completed, more general table takes its answers from that table.

```
:- use_module(library(aggregate)).

:- table subclass_of/2 as subsumptive.

subclass_of(Class, Super) :-
    extends(Class, Super).
subclass_of(Class, Super) :-
    subclass_of(Class, Parent),
    extends(Parent, Super).

extends(dog,    mammal).
extends(cat,    mammal).
extends(mammal, animal).
extends(parrot, bird).
extends(bird,   animal).
extends(animal, organism).
```

First compute the whole hierarchy, for example to count it:

```
?- aggregate_all(count, subclass_of(_, _), Count).
Count = 14.
```

The specific calls below are answered from this table.
current_table/2 looks up the table of a call variant and shows that no
new tables were created:

```
?- subclass_of(parrot, animal).
true.

?- setof(Super, subclass_of(dog, Super), Supers).
Supers = [animal, mammal, organism].

?- current_table(subclass_of(parrot, animal), _).
false.

?- current_table(subclass_of(dog, _), _).
false.
```

Without `as subsumptive`, both calls create a table of their own, and
`subclass_of(parrot, animal)` also creates one for
`subclass_of(parrot, _)`, its recursive call.

Answering from a more general table has a price.  A variant call
finds its own table with a single lookup and returns all answers in
it.  A subsumptive call must first find a completed, more general
table.  If all arguments of the call are atomic or distinct
variables, this takes a lookup for each combination of bound
arguments that the predicate has tables for; otherwise it walks the
tables that unify with the call.  It must then select the answers that
match the call from that table, which may hold many more.  In a quick
test with a table of 90,000 answers, a call with one bound argument
took two to three times as long as the same call to its own variant
table.  In exchange, no table is computed or stored for the call.

Subsumptive tabling pays off when an application first computes a
relation completely and then asks many specific questions about it.
If the specific call comes first, it gets its own table as usual.
Only use it for pure code: a more specific call must not have answers
that the general call does not have.
