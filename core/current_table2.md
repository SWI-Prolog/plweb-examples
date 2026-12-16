# Finding the answer table of a call

Each _variant_ of a call to a tabled predicate gets its own table: an
answer trie.  current_table/2 finds the trie for a variant, after which
trie_gen/2 and the other trie predicates can read it.  This is mostly
useful for inspecting a tabled program; applications rarely need it.
The program below defines the same relation twice: `reachable/2` is
left-recursive and `connected/2` right-recursive.

```
:- use_module(library(tableutil)).

:- table reachable/2, connected/2.

reachable(From, To) :-
    train(From, To).
reachable(From, To) :-
    reachable(From, Via),
    train(Via, To).

connected(From, To) :-
    train(From, To).
connected(From, To) :-
    train(From, Via),
    connected(Via, To).

train(amsterdam, utrecht).
train(utrecht, arnhem).
train(utrecht, den_bosch).
train(arnhem, nijmegen).
```

After a call has filled the table, current_table/2 returns its trie.
The trie stores the bindings of the variables of the variant, wrapped
in a term `ret(...)`:

```
?- forall(connected(amsterdam, _), true).
true.

?- current_table(connected(amsterdam, _), _Trie),
   setof(To, trie_gen(_Trie, ret(To)), Tos).
Tos = [arnhem, den_bosch, nijmegen, utrecht].
```

current_table/2 looks up exactly the given variant.  There is no table
for `connected(_, _)`, so the call below fails.  To enumerate all
tables of a predicate, leave the module unbound, as in
`current_table(_:connected(_, _), Trie)`.

```
?- current_table(connected(_, _), _).
false.
```

While developing, tdump/1 from library(tableutil) is more convenient:
it prints every table that matches a goal, with its answers.  It shows
the difference between the two definitions.  The left-recursive
version only calls `reachable(amsterdam, _)`, while the
right-recursive version creates a table for every station it passes:

```
?- forall(reachable(amsterdam, _), true).
true.

?- tdump(reachable(_, _)).
Trie for variant     user:reachable(amsterdam,A) (local, complete, 4 answers)
  reachable(amsterdam,arnhem)
  reachable(amsterdam,den_bosch)
  reachable(amsterdam,nijmegen)
  reachable(amsterdam,utrecht)
true.

?- tdump(connected(_, _)).
Trie for variant     user:connected(amsterdam,A) (local, complete, 4 answers)
  connected(amsterdam,arnhem)
  connected(amsterdam,den_bosch)
  connected(amsterdam,nijmegen)
  connected(amsterdam,utrecht)
Trie for variant     user:connected(utrecht,A) (local, complete, 3 answers)
  connected(utrecht,arnhem)
  connected(utrecht,den_bosch)
  connected(utrecht,nijmegen)
Trie for variant     user:connected(arnhem,A) (local, complete, 1 answers)
  connected(arnhem,nijmegen)
Trie for variant     user:connected(nijmegen,A) (local, complete, 0 answers)
  (empty)
Trie for variant     user:connected(den_bosch,A) (local, complete, 0 answers)
  (empty)
true.
```

library(tableutil) also provides table_statistics/1, which summarises
the tables that match a goal.
