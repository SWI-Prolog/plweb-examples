# Enumerate the content of a table

The table below computes which nodes are connected, in either
direction.

```
:- table c/2.

c(F,T) :- c(F,I), c(I,T).
c(F,T) :- c(T,F).

c(a,b).
c(b,c).
c(e,f).
```

Calling `c(a,T)` populates the table for this _variant_:

```
?- c(a,T).
T = b ;
T = c ;
T = a.
```

Now you can enumerate the table's content using get_call/3 and
get_returns/2.  The second call finds the answers in the table without
evaluating `c/2`:

```
?- get_call(c(a,T), _Trie, Template),
   get_returns(_Trie, Template).
T = b,
Template = ret(b) ;
T = c,
Template = ret(c) ;
T = a,
Template = ret(a).
```

After the tables are removed, there is no table for this call:

```
?- abolish_all_tables.
true.
?- get_call(c(a,T), _Trie, Template).
false.
```

Note that this gives the same results as just calling `c(a,T)`.  The
table inspection predicates are mostly used for debugging.
