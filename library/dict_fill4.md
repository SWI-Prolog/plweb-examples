<!-- unapproved -->
# Writing JSON records with null for missing fields

dict_fill/4 is meant as the `OnEmpty` closure of dicts_to_same_keys/3
and dicts_to_compounds/4: dict_fill(Value) fills every missing cell
with a copy of Value.  Below, records are written as JSON lines.
Filling with `null` gives every line the same fields:

```
:- use_module(library(dicts)).
:- use_module(library(json)).

write_json_lines(Records0) :-
    dicts_to_same_keys(Records0, dict_fill(null), Records),
    forall(member(Record, Records),
           write_json_line(Record)).

write_json_line(Record) :-
    json_write_dict(current_output, Record, [width(0)]),
    nl.
```

```
?- write_json_lines([ #{name:"Ann", age:31},
                      #{name:"Bob", email:"bob@example.org"}
                    ]).
{"age":31,"email":null,"name":"Ann"}
{"age":null,"email":"bob@example.org","name":"Bob"}
true.
```

The fill value suits the destination: `null` for JSON, `""` for an
empty CSV cell.  To fill depending on the key, write your own closure
(see dicts_to_same_keys/3).
