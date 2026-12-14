<!-- unapproved -->
# Validating the fields of a dict

mapdict/2 calls a goal with the key and value of every entry of a
dict.  It succeeds if the goal succeeds for all entries.  Below, each
field of a record, e.g. received as JSON, is checked against a type
declared as a fact.

```
:- use_module(library(dicts)).
:- use_module(library(error)).

field_type(name,  string).
field_type(age,   nonneg).
field_type(email, string).

check_record(Record) :-
    mapdict(check_field, Record).

check_field(Key, Value) :-
    (   field_type(Key, Type)
    ->  must_be(Type, Value)
    ;   existence_error(field, Key)
    ).
```

```
?- check_record(#{name:"Ann", age:41}).
true.
```

```
?- check_record(#{name:"Ann", age:"41"}).
ERROR: Type error: `nonneg' expected, found `"41"' (a string)
```

```
?- check_record(#{name:"Ann", phone:"555-1234"}).
ERROR: field `phone' does not exist
```

To pass extra arguments, such as the context of the record, add them
to the goal: `mapdict(check_field(Context), Record)` calls
`check_field(Context, Key, Value)`.

mapdict/2 does the same as dict_pairs/3 followed by maplist/2 on the
pairs, without creating the list of pairs.
