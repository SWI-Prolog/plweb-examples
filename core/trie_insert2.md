<!-- unapproved -->
# A set of seen terms with trie_new/1 and trie_insert/2

A search that must not visit a state twice needs a set of seen states
that survives backtracking.  A trie holds such a set.  Unlike a dynamic
predicate, a trie created with trie_new/1 belongs to the call that
created it: two searches, nested or in different threads, each use
their own.  trie_insert/2 fails if the term is already in the trie,
so one call both tests and adds.

The search below finds all states of two jugs of 3 and 5 litres that
can be reached by filling, emptying and pouring.  The query also
checks that one of them holds 4 litres in the large jug:

```
jugs_capacity(3, 5).

move(jugs(_, B), jugs(Ca, B)) :-                 % fill a
    jugs_capacity(Ca, _).
move(jugs(A, _), jugs(A, Cb)) :-                 % fill b
    jugs_capacity(_, Cb).
move(jugs(_, B), jugs(0, B)).                    % empty a
move(jugs(A, _), jugs(A, 0)).                    % empty b
move(jugs(A0, B0), jugs(A, B)) :-                % pour a into b
    jugs_capacity(_, Cb),
    N is min(A0, Cb-B0),
    A is A0-N,
    B is B0+N.
move(jugs(A0, B0), jugs(A, B)) :-                % pour b into a
    jugs_capacity(Ca, _),
    N is min(B0, Ca-A0),
    A is A0+N,
    B is B0-N.

reachable(Start, States) :-
    trie_new(Seen),
    explore(Seen, Start),
    findall(State, trie_gen(Seen, State), States0),
    sort(States0, States).

explore(Seen, State) :-
    (   trie_insert(Seen, State)
    ->  forall(move(State, Next), explore(Seen, Next))
    ;   true
    ).
```

```
?- reachable(jugs(0, 0), _States),
   length(_States, Count),
   memberchk(jugs(_, 4), _States).
Count = 16.
```

When reachable/2 is done, nothing refers to the trie any more and
garbage collection reclaims it.  Use trie_destroy/1 to free a large
trie immediately.

## Keys are compared as variants

A trie compares keys using `=@=/2`, not unification.  A key with
variables is stored once for all its variants and does not match a
more specific term:

```
?- trie_new(_T),
   trie_insert(_T, point(X, Y)),
   \+ trie_insert(_T, point(A, B)),
   trie_insert(_T, point(1, Y)),
   findall(P, trie_gen(_T, P), _Points0),
   msort(_Points0, Points).
Points = [point(_, _), point(1, _)].
```

Tries also store a value with each key (trie_insert/3, trie_update/3
and trie_lookup/3), so they can be used as a map.  Like nb_setval/2
and assertz/1, inserting copies the term.
