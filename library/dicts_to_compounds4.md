<!-- unapproved -->
# Converting JSON records to CSV

csv_write_file/2 and csv_write_stream/3 write `row(...)` terms.
dicts_to_compounds/4 turns dicts into such terms, with the values in
the order of the given keys.  Records read with json_read_dict/2 are
tagged `#`, which produces `row` terms.  Fields that a record lacks
are filled by the `OnEmpty` closure, here with an empty string.

Given `people.json`:

```text
[ {"name": "Ann", "email": "ann@example.org", "city": "Paris"},
  {"name": "Bob", "city": "Berlin", "phone": "555-0101"},
  {"name": "Carol", "email": "carol@example.org"}
]
```

```
:- use_module(library(dicts)).
:- use_module(library(json)).
:- use_module(library(csv)).

json_to_csv(JSONFile, Columns) :-
    setup_call_cleanup(
        open(JSONFile, read, In),
        json_read_dict(In, Records),
        close(In)),
    dicts_to_compounds(Records, Columns, dict_fill(""), Rows),
    compound_name_arguments(Header, row, Columns),
    csv_write_stream(current_output, [Header|Rows], []).
```

```
?- json_to_csv('people.json', [name, email, city]).
name,email,city
Ann,ann@example.org,Paris
Bob,,Berlin
Carol,carol@example.org,
true.
```

Fields that are not in the column list, such as `phone`, are left out.

## From CSV rows to dicts

The other direction turns the rows from csv_read_file/2 into dicts.
The tag of the dicts is the name of the compound, `row`:

```
?- dicts_to_compounds(Dicts, [name, city], _,
                      [ row("Ann", "Paris"),
                        row("Bob", "Berlin")
                      ]).
Dicts = [row{city:"Paris", name:"Ann"}, row{city:"Berlin", name:"Bob"}].
```
