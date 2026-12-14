<!-- unapproved -->
# Splitting an option list with partition/4

A common use of partition/4 is to split an option list into the options
handled by the current predicate and those that are passed on to another
predicate.

```
connect_option(host(_)).
connect_option(port(_)).
connect_option(timeout(_)).

connect(Options) :-
    partition(connect_option, Options, ConnectOptions, StreamOptions),
    format("connect: ~p~nstream:  ~p~n", [ConnectOptions, StreamOptions]).
```

```
?- connect([host(localhost), encoding(utf8), port(8080), type(text)]).
connect: [host(localhost),port(8080)]
stream:  [encoding(utf8),type(text)]
true.
```

Both output lists preserve the order of the input list.
