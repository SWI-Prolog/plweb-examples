<!-- unapproved -->
# Combining two dicts key by key

mapdict/4 calls a goal for each key of dicts that have the same keys.
If the third dict is unbound, it is created from the results.  Below,
the number of log messages per level of two servers is added, and
the change between two days is computed.

```
:- use_module(library(dicts)).
:- use_module(library(apply)).
:- use_module(library(yall)).

total_counts(Counts1, Counts2, Total) :-
    mapdict([_Level, N1, N2, N]>>(N is N1+N2),
            Counts1, Counts2, Total).

count_change(Before, After, Change) :-
    mapdict([_Level, N0, N1, D]>>(D is N1-N0),
            Before, After, Change).
```

```
?- total_counts(counts{error:2, warning:15, info:310},
                counts{error:0, warning:4, info:122}, Total).
Total = counts{error:2, info:432, warning:19}.
```

```
?- count_change(counts{error:2, warning:15, info:310},
                counts{error:5, warning:9, info:330}, Change).
Change = counts{error:3, info:20, warning: -6}.
```

The new dict gets the tag of the first dict, here `counts`.  If the
dicts do not have the same keys, mapdict/4 raises a domain error:

```wrong
?- total_counts(counts{error:2, warning:15},
                counts{error:1}, Total).
ERROR: Domain error: `incompatible_dict' expected, found `counts{error:1}'
```

To combine dicts that may have different keys, e.g. treating a
missing key as 0, use dict_pairs/3 and process the pairs.
