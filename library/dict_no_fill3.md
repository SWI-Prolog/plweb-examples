<!-- unapproved -->
# Rejecting records with missing fields

dict_no_fill/3 is an `OnEmpty` closure for dicts_to_compounds/4 and
dicts_to_same_keys/3 that does not invent a value: it raises an
existence error for the missing key.  Use it where a missing field is
an error in the input, e.g., when exporting orders that must all have
a total:

```
:- use_module(library(dicts)).

order_rows(Orders, Rows) :-
    dicts_to_compounds(Orders, [id, customer, total],
                       dict_no_fill, Rows).
```

```
?- order_rows([ #{id:1, customer:"Ann", total:20.5},
                #{id:2, customer:"Bob", total:7}
              ], Rows).
Rows = [row(1, "Ann", 20.5), row(2, "Bob", 7)].
```

```
?- order_rows([ #{id:1, customer:"Ann", total:20.5},
                #{id:2, customer:"Bob"}
              ], Rows).
ERROR: key `total' does not exist in #{customer:"Bob",id:2}
```

Keys that are not in the column list are ignored.  To check that
records agree on their keys without raising an error, use
dicts_same_keys/2, which fails if they do not.
