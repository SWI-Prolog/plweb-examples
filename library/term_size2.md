<!-- unapproved -->
# Comparing the memory use of terms with term_size/2

term_size/2 gives the number of cells a term takes on the stacks.  A
cell is 8 bytes.  It helps to choose a representation.  For example
for text:

```
:- use_module(library(terms)).
```

```
?- term_size("hello world", String),
   atom_codes(hello_world, _Codes),
   term_size(_Codes, CodeList),
   term_size(hello_world, Atom).
String = 4,
CodeList = 33,
Atom = 0.
```

A string packs its characters; a list of codes needs three cells per
character.  An atom takes no stack space because it lives in the atom
table, but creating many atoms fills that table.  Small integers are
also stored in the cell that refers to them.

term_size/2 counts a subterm that occurs several times only once, so
it also shows sharing:

```
?- P = point(1, 2), term_size(line(P, P), Shared),
   term_size(line(point(1, 2), point(1, 2)), Copied).
P = point(1, 2),
Shared = 6,
Copied = 9.
```

findall/3 and nb_setval/2 keep this sharing when they copy a term.
assertz/1 does not: the clause, and every term retrieved from it,
holds two copies of `point(1, 2)`.
