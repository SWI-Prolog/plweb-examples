<!-- unapproved -->
# Checking the keys of a record

A record read from an external source, e.g. a JSON object, may lack
fields or have fields we do not know.  dict_keys/2 returns the keys as
an ordered set, so the predicates from library(ordsets) compare them
directly with the expected keys.  Note that the lists of required and
optional keys must be sorted as well.

```
:- use_module(library(dicts)).
:- use_module(library(ordsets)).

user_keys([email, name], [phone]).

user_key_problems(User, Missing, Unknown) :-
    user_keys(Required, Optional),
    dict_keys(User, Keys),
    ord_subtract(Required, Keys, Missing),
    ord_union(Required, Optional, Allowed),
    ord_subtract(Keys, Allowed, Unknown).
```

```
?- user_key_problems(#{name:"Bob", email:"bob@example.org"},
                     Missing, Unknown).
Missing = Unknown, Unknown = [].

?- user_key_problems(#{name:"Bob", mail:"bob@example.org"},
                     Missing, Unknown).
Missing = [email],
Unknown = [mail].
```

To test for a single key, do not search the result of dict_keys/2;
use get_dict/3, which looks up the key directly:

```
?- get_dict(email, #{name:"Bob", email:"bob@example.org"}, _).
true.
```
