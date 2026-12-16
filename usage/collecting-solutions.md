<!-- unapproved -->
# Choosing between findall/3, setof/3, aggregate_all/3 and maplist/3

Many tasks over lists and solutions can be written in several ways.
One is usually clearer, faster and safer.  Pick the first row that
matches your task:

| Task                                   | Use                              |
|----------------------------------------|----------------------------------|
| Transform each element of a list       | maplist/3                        |
| Keep the elements that pass a test     | include/3, exclude/3, partition/4 |
| Transform some, drop others            | convlist/3                       |
| Combine a list into one value          | foldl/4, sum_list/2, max_list/2  |
| All solutions of a goal, maybe none    | findall/3                        |
| Count the solutions                    | aggregate_all(count, ...)        |
| Sum, maximum or minimum of solutions   | aggregate_all(sum(X), ...)       |
| Distinct solutions, one at a time      | distinct/1, distinct/2           |
| Distinct solutions as a sorted list    | findall/3 and sort/2             |
| The first N solutions                  | limit/2                          |
| Number the solutions                   | call_nth/2                       |
| Solutions grouped by another variable  | setof/3, bagof/3, group_by/4     |
| Is there a solution?                   | `\+ \+ Goal` or once/1           |
| Do all solutions pass a test?          | forall/2                         |
| A side effect for each solution        | forall/2                         |
| A constraint for each solution         | foreach/2                        |
| Fold over solutions in constant space  | foldall/4                        |

To order solutions or lists:

| Task                                   | Use                              |
|----------------------------------------|----------------------------------|
| Solutions of a goal, ordered by their bindings | order_by/2               |
| A list, sorted without duplicates      | sort/2                           |
| A list, sorted with duplicates         | msort/2                          |
| A list, on a key or in descending order | sort/4                          |

The examples below use these facts:

```
:- use_module(library(aggregate)).
:- use_module(library(apply)).
:- use_module(library(clpfd)).
:- use_module(library(solution_sequences)).
:- use_module(library(yall)).

age(ann, 31).
age(bob, 25).
age(cyd, 31).
```

## Lists: maplist/3 and friends, not findall/3 over member/2

`findall(Y, (member(X, Xs), p(X, Y)), Ys)` is common, but findall/3
copies the results, so variables in the list lose their identity.
maplist/3 keeps them:

```wrong
?- findall(X, member(X, [A, B]), L).
L = [_, _].
```

```
?- maplist([X, Y]>>(Y = X), [A, B], L).
L = [A, B].
```

## Counting and summing: aggregate_all/3

aggregate_all/3 states what you compute and does not build a list.
The count and sum of no solutions are 0; the maximum fails:

```
?- aggregate_all(count, age(_, _), Count).
Count = 3.
?- aggregate_all(max(Age, Name), age(Name, Age), Max).
Max = max(31, ann).
?- aggregate_all(max(Age), age(_, 99), Max).
false.
```

## Distinct solutions: distinct/2, or findall/3 and sort/2

If you handle the solutions one at a time, distinct/2 skips the
solutions whose witness (here `Age`) was seen before.  It returns
each solution as soon as it is found and builds no list:

```
?- distinct(Age, age(_, Age)).
Age = 31 ;
Age = 25 ;
false.
```

If you need a list, setof/3 seems the obvious choice.  But setof/3
groups the solutions by the variables of the goal that do not appear
in the template and are not existentially quantified using
`Var^Goal`.  It fails if there are no solutions.  If that is not what you want, collect
the solutions with findall/3 and remove duplicates with sort/2:

```
aged_names(Age, Names) :-
    findall(Name, age(Name, Age), Names0),
    sort(Names0, Names).
```

aged_names/2 returns the names of all people if `Age` is unbound,
and an empty list for an age nobody has:

```
?- aged_names(_, Names).
Names = [ann, bob, cyd].
?- aged_names(99, Names).
Names = [].
```

With `Age` unbound, setof/3 instead _groups_ the names by age.
Using `Age^`, it returns all names, but it still fails if there are
no solutions:

```
?- setof(Name, age(Name, Age), Names).
Age = 25,
Names = [bob] ;
Age = 31,
Names = [ann, cyd].
?- setof(Name, Age^age(Name, Age), Names).
Names = [ann, bob, cyd].
?- setof(Name, age(Name, 99), Names).
false.
```

## Ordering: order_by/2 for solutions, sort/4 for lists

order_by/2 orders the solutions of a goal on the bindings of one or
more variables and returns them one at a time (see below).  If you
have a list, sort it.  sort/2 also removes duplicates, which is
often not what you want for data:

```wrong
?- sort([3, 1, 3, 2], L).
L = [1, 2, 3].
```

```
?- msort([3, 1, 3, 2], L).
L = [1, 2, 3, 3].
?- sort(0, @>=, [3, 1, 3, 2], L).
L = [3, 3, 2, 1].
```

sort/4 sorts on an argument of the elements.  With `@=<` or `@>=` it
keeps duplicates, and elements with equal keys keep their order.
This gives the same order as `order_by([desc(Age)], age(Name, Age))`:

```
?- findall(Age-Name, age(Name, Age), Ps),
   sort(1, @>=, Ps, Sorted).
Ps = [31-ann, 25-bob, 31-cyd],
Sorted = [31-ann, 31-cyd, 25-bob].
```

## Changing the order and number of solutions

library(solution_sequences) changes the sequence of solutions of a
goal without collecting them in a list: distinct/1,2 removes
duplicates, reduced/1,3 removes most duplicates using a table of
limited size, limit/2 and offset/2 select a range, order_by/2 sorts
and call_nth/2 numbers the solutions.  They combine freely.  The two
oldest people, by name if they are of the same age:

```
?- limit(2, order_by([desc(Age), asc(Name)], age(Name, Age))).
Age = 31,
Name = ann ;
Age = 31,
Name = cyd.
```

Except for order_by/2, these predicates do not wait for all
solutions, and they return the bindings of the goal itself rather
than copies.  limit/2 stops the goal after the last solution it
needs, so it also works on goals with infinitely many solutions.

## Copying: variables and constraints

findall/3 and aggregate_all/3,4 copy every solution, so variables in
the solutions lose their identity.  bagof/3 and setof/3 copy as well,
but bind the free variables of the goal back to the originals:

```wrong
?- findall(X, member(X, [A, B, A]), L).
L = [_, _, _].
```

```
?- bagof(X, member(X, [A, B, A]), L).
L = [A, B, A].
```

Copying costs memory in proportion to the size of the solution, so
collect only what you need.  A copy of a variable with constraints also copies
all constraints it is connected to.  The copy is no longer connected
to the original: binding the original does not affect it.

```wrong
?- X in 1..3, findall(X, true, [Y]), X = 1.
X = 1,
Y in 1..3.
```

If you need the result of a constraint, collect its value, for
example using fd_inf/2 or after labeling.  If you have a list of
variables, use maplist/2 or foldl/4: they do not copy.

## Every solution: forall/2 or foreach/2

forall/2 checks every solution and keeps no bindings.  Use it for
tests and side effects.  foreach/2 proves the goal for each solution
and keeps the bindings and constraints of all of them:

```
?- forall(age(_, Age), Age >= 18).
true.
?- foreach(between(1, 3, I), dif(I, X)), X = 3.
false.
?- length(L, 3), foreach(nth1(I, L, E), E is 10*I).
L = [10, 20, 30].
```

A variable that appears only in the goal is the same in all
instances, so `foreach(between(1, 3, I), (J is I, ...))` fails.
Compute `J` in the generator instead.

foreach/2 collects the solutions with findall/3.  Terms that the
generator creates are copied; variables that existed before the call,
such as the elements of `L`, are not.
