<!-- unapproved -->
# Picking the most complete record

Data sources often leave out fields they do not know.  When several
sources describe the same item, dict_size/2 tells how many fields each
record has, so we can prefer the most complete one.  max_member/3
selects the largest element using our own ordering predicate.

```
:- use_module(library(dicts)).
:- use_module(library(lists)).

most_complete(Records, Best) :-
    max_member(at_most_fields, Best, Records).

at_most_fields(Record1, Record2) :-
    dict_size(Record1, Size1),
    dict_size(Record2, Size2),
    Size1 =< Size2.
```

```
?- most_complete([ #{name:"Bob"},
                   #{name:"Bob", email:"bob@example.org"},
                   #{email:"bob@example.org"}
                 ], Best).
Best = #{email:"bob@example.org", name:"Bob"}.
```

dict_size/2 counts the keys without creating a list of them, unlike
dict_pairs/3 or dict_keys/2 followed by length/2.  It works for every
tag, so it also tests for an empty dict regardless of its tag:

```
?- dict_size(point{}, N).
N = 0.
```
