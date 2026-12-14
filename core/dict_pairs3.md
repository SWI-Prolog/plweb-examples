<!-- unapproved -->
# Building a dict from collected key-value pairs

A common use of dict_pairs/3 is to collect `Key-Value` pairs using
findall/3 and turn them into a dict, for example to reply with JSON.
The pairs do not need to be sorted, but the keys must be unique.

```
status(load, 0.75).
status(requests, 250).
status(threads, 8).

server_status(Dict) :-
    findall(Key-Value, status(Key, Value), Pairs),
    dict_pairs(Dict, status, Pairs).
```

```
?- server_status(Dict).
Dict = status{load:0.75, requests:250, threads:8}.
```

In the other direction, the pairs come out ordered by key, which is
handy to pass a dict to a predicate that expects pairs.

```
?- dict_pairs(#{q:"prolog", page:2}, _, Pairs),
   uri_query_components(Query, Pairs).
Pairs = [page-2, q-"prolog"],
Query = 'page=2&q=prolog'.
```

Duplicate keys raise an error.  Remove them first if the source may
contain duplicates, e.g. by keeping only the first value per key:

```wrong
?- dict_pairs(D, #, [a-1, b-2, a-3]).
ERROR: Duplicate key: a
```

```
?- sort(1, @<, [a-1, b-2, a-3], Unique),
   dict_pairs(D, #, Unique).
Unique = [a-1, b-2],
D = #{a:1, b:2}.
```
