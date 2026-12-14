<!-- unapproved -->
# Joining two tables of dicts on a key

dicts_join/4 combines the records of two lists that have the same
value for a key, much like a join in a database.  Below, the users
of a system are joined with their disk usage, which comes from a
different source.

```
:- use_module(library(dicts)).

users([ user{uid:1001, name:"ann"},
        user{uid:1002, name:"bob"},
        user{uid:1003, name:"eve"}
      ]).

disk_usage([ user{uid:1002, mb:730},
             user{uid:1001, mb:52}
           ]).

user_report(Report) :-
    users(Users),
    disk_usage(Usage),
    dicts_join(uid, Users, Usage, Report).
```

```
?- user_report(Report).
Report = [user{mb:52, name:"ann", uid:1001},
          user{mb:730, name:"bob", uid:1002},
          user{name:"eve", uid:1003}].
```

A record without a partner is kept as it is, as for `eve`, so this is
a *full outer join*.  The result is sorted on the key.  If two
partners have a different value for some other key, dicts_join/4
fails.

Each pair of records with the same key value is joined, so a key
may appear several times.  For example, add the name of the user to
each of several log entries:

```
?- dicts_join(uid, [user{uid:1001, file:"x.pl"},
                    user{uid:1001, file:"y.pl"}],
              [user{uid:1001, name:"ann"}], L).
L = [user{file:"x.pl", name:"ann", uid:1001},
     user{file:"y.pl", name:"ann", uid:1001}].
```
