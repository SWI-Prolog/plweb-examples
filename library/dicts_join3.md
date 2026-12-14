<!-- unapproved -->
# Merging partial records that share a key

dicts_join/3 merges the dicts of a list that have the same value for
a key.  This is useful if the facts about one item arrive in pieces,
e.g. from several requests or files.  Below, the size and the owner
of a file are collected separately and merged into one record per
file.

```
:- use_module(library(dicts)).

file_records(Records) :-
    Parts = [ file{path:"a.txt", size:120},
              file{path:"b.txt", size:4096},
              file{path:"a.txt", owner:"bob"},
              file{path:"b.txt", owner:"ann"}
            ],
    dicts_join(path, Parts, Records).
```

```
?- file_records(Records).
Records = [file{owner:"bob", path:"a.txt", size:120},
           file{owner:"ann", path:"b.txt", size:4096}].
```

The result is sorted on the key.  The pieces may share other keys,
but these must have the same value.  If two pieces disagree,
dicts_join/3 fails:

```wrong
?- dicts_join(path, [file{path:"a.txt", size:120},
                     file{path:"a.txt", size:130}], L).
false.
```

Every dict must have the key.  If one does not, dicts_join/3 raises
an existence error.

To join two lists, such as two tables, use dicts_join/4.
