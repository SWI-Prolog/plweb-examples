<!-- unapproved -->
# Filtering a dict using dict_pairs/3

To select entries of a dict, translate it to pairs, filter the list
and translate it back.  The example below accepts a JSON object from a
client and keeps only the fields we know about.  The dict tag is
preserved.

```
allowed_field(name).
allowed_field(email).
allowed_field(age).

clean_profile(Dict0, Dict) :-
    dict_pairs(Dict0, Tag, Pairs0),
    include(allowed_pair, Pairs0, Pairs),
    dict_pairs(Dict, Tag, Pairs).

allowed_pair(Key-_) :-
    allowed_field(Key).
```

```
?- clean_profile(json{name:"Bob", email:"bob@example.org",
                      admin:true, age:42}, Profile).
Profile = json{age:42, email:"bob@example.org", name:"Bob"}.
```

To transform the values of a dict rather than select entries, use
mapdict/3.
