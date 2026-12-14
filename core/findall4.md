<!-- unapproved -->
# Collecting from several goals into one list with findall/4

findall/4 leaves the tail of the result list open.  Pass that tail to
the next findall/3 to collect the solutions of several goals into a
single list without append/3.  Here the stored graph is directed, and
we want the neighbours of a node in both directions:

```
% link(From, To)
link(a, b).
link(a, c).
link(d, a).

neighbours(Node, Neighbours) :-
    findall(To, link(Node, To), Neighbours, Incoming),
    findall(From, link(From, Node), Incoming).
```

```
?- neighbours(a, Ns).
Ns = [b, c, d].

?- neighbours(d, Ns).
Ns = [a].
```

A nonterminal is a predicate with two extra arguments for a
difference list, so findall/4 can implement one directly.  Here
link_lines//1 adds a line for each outgoing link to a report:

```
link_lines(Node, Lines, Tail) :-
    findall(Line, link_line(Node, Line), Lines, Tail).

link_line(Node, Line) :-
    link(Node, To),
    format(string(Line), "~w -> ~w", [Node, To]).

report(Node) -->
    ["Links:"],
    link_lines(Node),
    ["End"].
```

```
?- phrase(report(a), Lines).
Lines = ["Links:", "a -> b", "a -> c", "End"].
```
