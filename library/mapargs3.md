<!-- unapproved -->
# Cleaning the fields of a record with mapargs/3

mapargs/3 calls a predicate on each argument of a term and builds a
term with the same name from the results.  It is maplist/3 for the
arguments of a compound term.  Below, it cleans the fields of a row
as read from a sloppy CSV file: it removes extra white space and turns
the text into numbers or atoms:

```
:- use_module(library(terms)).

clean_row(Row0, Row) :-
    mapargs(clean_field, Row0, Row).

clean_field(Text, Value) :-
    normalize_space(string(String), Text),
    (   number_string(Number, String)
    ->  Value = Number
    ;   atom_string(Value, String)
    ).
```

```
?- clean_row(row(" Ann ", "31 ", "  New   York"), Row).
Row = row('Ann', 31, 'New York').
```

The result has the same name and arity as the input, whatever these
are.  Without mapargs/3, you would take the term apart with
compound_name_arguments/3, use maplist/3 and build the new term.  To
map the subterms at any depth, use mapsubterms/3.
