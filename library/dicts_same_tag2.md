<!-- unapproved -->
# Checking that a batch holds one kind of record

If the tag of a dict names the kind of record, dicts_same_tag/2 checks
that a batch holds a single kind and tells which.  Below, the tag
names the table a batch of rows is inserted into.  A batch that mixes
kinds is rejected.

```
:- use_module(library(dicts)).

batch_table(Rows, Table) :-
    (   dicts_same_tag(Rows, Table)
    ->  true
    ;   domain_error(uniform_batch, Rows)
    ).
```

```
?- batch_table([ person{name:"Bob"}, person{name:"Alice"} ],
               Table).
Table = person.

?- batch_table([ person{name:"Bob"}, city{name:"Paris"} ],
               Table).
ERROR: Domain error: `uniform_batch' expected, found `[person{name:"Bob"},city{name:"Paris"}]'
```

Elements that are not dicts make dicts_same_tag/2 fail, so they are
rejected too.  The empty list, however, succeeds without binding the
tag.  Check that the batch is not empty before using the tag:

```
?- dicts_same_tag([], Tag).
true.
```
