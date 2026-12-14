<!-- unapproved -->
# Selecting columns from a list of records

dicts_slice/3 keeps only the given keys of each dict, like selecting
columns from a table.  Below, a contact list is made from user
records that hold more than we want to pass on:

```
:- use_module(library(dicts)).

contact_list(Users, Contacts) :-
    dicts_slice([name, email, phone], Users, Contacts0),
    dicts_to_same_keys(Contacts0, dict_fill(""), Contacts).
```

dicts_slice/3 does not add keys that a dict does not have: Bob has no
email and gets no `email` key.  The tag of each dict is kept.

```
?- dicts_slice([name, email, phone],
               [ user{name:"Ann", email:"ann@example.org",
                      password_hash:"x9f2"},
                 user{name:"Bob", phone:"555-0101", age:42}
               ], Contacts).
Contacts = [user{email:"ann@example.org", name:"Ann"}, user{name:"Bob", phone:"555-0101"}].
```

That is why contact_list/2 calls dicts_to_same_keys/3 afterwards, so
every contact has all three columns:

```
?- contact_list([ user{name:"Ann", email:"ann@example.org",
                       password_hash:"x9f2"},
                  user{name:"Bob", phone:"555-0101", age:42}
                ], Contacts).
Contacts = [user{email:"ann@example.org", name:"Ann", phone:""}, user{email:"", name:"Bob", phone:"555-0101"}].
```

The order of the keys does not matter: the keys of a dict have no
order.
To get the values in a given column order, use dicts_to_compounds/4.
