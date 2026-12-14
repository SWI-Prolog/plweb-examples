<!-- unapproved -->
# Printing a list of uniform records as a table

A list of dicts can be printed as a table if all dicts have the same
keys.  dicts_same_keys/2 checks this and returns the keys, sorted, to
use as the column names.  As dict_pairs/3 returns the pairs ordered by
key as well, the values of every row are in column order.

```
:- use_module(library(dicts)).
:- use_module(library(pairs)).
:- use_module(library(apply)).

print_table(Rows) :-
    dicts_same_keys(Rows, Columns),
    print_row(Columns),
    maplist(print_dict_row, Rows).

print_dict_row(Row) :-
    dict_pairs(Row, _, Pairs),
    pairs_values(Pairs, Values),
    print_row(Values).

print_row(Values) :-
    atomic_list_concat(Values, ' | ', Line),
    writeln(Line).
```

```
?- print_table([ #{name:"Bob", age:42},
                 #{age:37, name:"Alice"}
               ]).
age | name
42 | Bob
37 | Alice
true.
```

If a key is missing in some row, dicts_same_keys/2 fails.  Use
dicts_to_same_keys/3 to add the missing keys first:

```
?- print_table([ #{name:"Bob", age:42}, #{name:"Alice"} ]).
false.

?- dicts_to_same_keys([#{name:"Bob", age:42}, #{name:"Alice"}],
                      dict_fill(null), _Rows),
   print_table(_Rows).
age | name
42 | Bob
null | Alice
true.
```
