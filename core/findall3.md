<!-- unapproved -->
# Collecting matching facts with findall/3

findall/3 is the right choice when you need *all* solutions of a goal
as a list and having none is a normal answer.  A typical use builds a
list from the database, for example the open tickets assigned to a
person:

```
% ticket(Id, Assignee, Status)
ticket(101, ann, open).
ticket(102, bob, closed).
ticket(103, ann, open).
ticket(104, ann, closed).
ticket(105, bob, open).

open_tickets(Person, Ids) :-
    findall(Id, ticket(Id, Person, open), Ids).
```

```
?- open_tickets(ann, Ids).
Ids = [101, 103].
```

The list holds the solutions in the order the goal produces them.
Someone without open tickets gets an empty list; the predicate does
not fail:

```
?- open_tickets(cyd, Ids).
Ids = [].
```

The template can be any term.  Here it builds `Person-Id` pairs:

```
?- findall(Person-Id, ticket(Id, Person, open), Pairs).
Pairs = [ann-101, ann-103, bob-105].
```

findall/3 does not bind variables of the goal that are not in the
template.  Called with an unbound person, open_tickets/2 returns all
open tickets in one list:

```
?- open_tickets(Person, Ids).
Ids = [101, 103, 105].
```

To get one list per person, use setof/3 or bagof/3.  If you only need
the number of solutions, use `aggregate_all(count, ...)` rather than
findall/3 followed by length/2.
