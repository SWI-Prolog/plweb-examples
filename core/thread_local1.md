<!-- unapproved -->
# Scratch data private to a thread with thread_local/1

A dynamic predicate is shared by all threads.  If a computation keeps
scratch data in one, two threads that run it at the same time see and
destroy each other's data.  Declare the predicate with thread_local/1
instead: each thread then has its own, initially empty, set of
clauses.  Below, a graph search records the nodes it has visited:

```
:- use_module(library(thread)).

:- thread_local visited/1.

edge(a, b).
edge(b, c).
edge(c, a).
edge(c, d).

reachable(From, Nodes) :-
    retractall(visited(_)),
    visit(From),
    findall(Node, visited(Node), Nodes),
    retractall(visited(_)).

visit(Node) :-
    visited(Node),
    !.
visit(Node) :-
    assertz(visited(Node)),
    forall(edge(Node, Next), visit(Next)).
```

```
?- reachable(a, Nodes).
Nodes = [a, b, c, d].
```

concurrent_maplist/3 runs the searches in parallel.  Searches that
run at the same time run in different threads, so each has its own
visited/1:

```
?- concurrent_maplist(reachable, [a, d, b], Lists).
Lists = [[a, b, c, d], [d], [b, c, a, d]].
```

The clauses of a thread are not visible to other threads, and they
are removed when the thread ends.  Here the main thread adds a clause
that a new thread does not see:

```
?- assertz(visited(x)),
   thread_create(( aggregate_all(count, visited(_), N),
                   print(N), nl
                 ), _Id),
   thread_join(_Id),
   retract(visited(x)).
0
true.
```

thread_local/1 is a good choice for large scratch data that needs fast
lookup, as visited/1 has here.  Nested calls of reachable/2 in the
same thread would still share visited/1.  A trie created by each call
avoids that: see [a set of seen terms](</examples/core/trie_insert2>).
For small data, an argument such as a list or an assoc is simpler:
see [state as arguments](</examples/usage/state-as-arguments>).
