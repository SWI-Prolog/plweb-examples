<!-- unapproved -->
# Transforming the values of a dict

mapdict/3 calls a goal for every key of a dict and builds a new dict
with the same keys.  The goal also receives the key, so each field
can be converted differently.  Below, a profile that arrives as text,
e.g. from an HTML form, is normalised.  The new dict gets the tag of
the input dict.

```
:- use_module(library(dicts)).

normalise_profile(Dict0, Dict) :-
    mapdict(normalise_field, Dict0, Dict).

normalise_field(email, Email0, Email) :-
    !,
    string_lower(Email0, Email).
normalise_field(age, Age0, Age) :-
    !,
    number_string(Age, Age0).
normalise_field(_, Value0, Value) :-
    normalize_space(string(Value), Value0).
```

```
?- normalise_profile(profile{name:"  Bob   Smith ",
                             email:"Bob@Example.ORG",
                             age:"42"}, P).
P = profile{age:42, email:"bob@example.org", name:"Bob Smith"}.
```

The goal must succeed for every key, otherwise mapdict/3 fails.  That
is why normalise_field/3 ends with a clause for all other keys.
Without it, the profile below cannot be normalised because the goal
has no clause for `name`:

```wrong
lower_email(email, Email0, Email) :-
    string_lower(Email0, Email).
```

```wrong
?- mapdict(lower_email,
           #{name:"Bob", email:"Bob@Example.ORG"}, P).
false.
```

To select some of the entries of a dict rather than transform them,
see dict_pairs/3.
