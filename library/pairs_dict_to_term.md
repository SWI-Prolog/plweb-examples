<!-- unapproved -->
# Converting a dict into a term

dict_pairs/3 returns the keys of a dict in standard order.
pairs_keys_values/3 splits these pairs, so the values can be used as
the arguments of a compound term, for example a row for a CSV file,
while the keys provide a matching header.

```
dict_row(Dict, Header, Row) :-
    dict_pairs(Dict, _Tag, Pairs),
    pairs_keys_values(Pairs, Keys, Values),
    Header =.. [row|Keys],
    Row =.. [row|Values].
```

```
?- dict_row(#{name:"Ann", age:31, city:"Paris"}, Header, Row).
Header = row(age, city, name),
Row = row(31, "Paris", "Ann").
```
