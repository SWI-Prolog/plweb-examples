<!-- unapproved -->
<!-- review: this is fine for filtering.  For transforming oen typically
     uses mapdict/2-4 -->
# Filtering and transforming a dict using dict_pairs/3

To process all entries of a dict, translate it to pairs, process the
list and translate it back.  The example below accepts a JSON object
from a client, keeps only the fields we know about, and normalises
their values.  The dict tag is preserved.

```
allowed_field(name).
allowed_field(email).
allowed_field(age).

clean_profile(Dict0, Dict) :-
    dict_pairs(Dict0, Tag, Pairs0),
    include(allowed_pair, Pairs0, Pairs1),
    maplist(normalise_pair, Pairs1, Pairs),
    dict_pairs(Dict, Tag, Pairs).

allowed_pair(Key-_) :-
    allowed_field(Key).

normalise_pair(email-Email0, email-Email) :-
    !,
    string_lower(Email0, Email).
normalise_pair(Pair, Pair).
```

```
?- clean_profile(json{name:"Bob", email:"Bob@Example.ORG",
                      admin:true, age:42}, Profile).
Profile = json{age:42, email:"bob@example.org", name:"Bob"}.
```
