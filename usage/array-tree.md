<!-- unapproved -->
# A large array as a tree of compounds

Updating a compound term by copying keeps the old version valid, but
copies the whole array.  For a large array, use a tree of compounds
with a fixed arity: an update then copies only the path from the root
to the element.  Below, each node has 16 arguments and an index (from
0) selects them 4 bits at a time:

```
:- use_module(library(apply)).
:- use_module(library(lists)).

array_new(Size, Default, array(Depth, Root)) :-
    depth(Size, 0, Depth),
    filled(Depth, Default, Root).

depth(Size, D, D) :-
    1 << (4*D) >= Size,
    !.
depth(Size, D0, D) :-
    D1 is D0+1,
    depth(Size, D1, D).

filled(0, Value, Value) :-
    !.
filled(D, Value, Node) :-
    D1 is D-1,
    filled(D1, Value, Child),
    length(Children, 16),
    maplist(=(Child), Children),
    compound_name_arguments(Node, node, Children).

array_get(I, array(D, Root), Value) :-
    get(D, I, Root, Value).

get(0, _, Value, Value) :-
    !.
get(D, I, Node, Value) :-
    slot(D, I, A),
    arg(A, Node, Child),
    D1 is D-1,
    get(D1, I, Child, Value).

array_set(I, array(D, Root0), Value, array(D, Root)) :-
    set(D, I, Root0, Value, Root).

set(0, _, _, Value, Value) :-
    !.
set(D, I, Node0, Value, Node) :-
    slot(D, I, A),
    arg(A, Node0, Child0),
    D1 is D-1,
    set(D1, I, Child0, Value, Child),
    compound_name_arguments(Node0, node, Children0),
    nth1(A, Children0, _, Rest),
    nth1(A, Children, Child, Rest),
    compound_name_arguments(Node, node, Children).

slot(D, I, A) :-
    A is (I >> (4*(D-1))) /\ 15 + 1.
```

An array of a million elements has 5 levels.  The old version is not
changed by the update:

```
?- array_new(1000000, 0, _A0),
   array_set(123456, _A0, 42, _A),
   array_get(123456, _A, V),
   array_get(123456, _A0, V0).
V = 42,
V0 = 0.
```

array_new/3 creates one node per level and makes all arguments of a
node share that node.  term_size/2 counts a shared subterm once, so the
new array takes 88 cells.  The update adds 5 nodes.  A flat compound
of a million arguments takes a million cells, and copying it for an
update costs as much:

```
?- array_new(1000000, 0, _A0),
   array_set(123456, _A0, 42, _A),
   term_size(_A0, Size0),
   term_size(_A, Size).
Size0 = 88,
Size = 156.
?- functor(_Flat, array, 1000000),
   term_size(_Flat, Size).
Size = 1000001.
```

The sharing is only safe because nodes are never changed in place.
With setarg/3 on a node, an update would change every index that
shares it.  If you do not need the old versions, use a single
compound with setarg/3 or nb_setarg/3, see
[updating an array](</examples/usage/array-update>).
