<!-- unapproved -->
<!-- review: library(solution_sequences) is missing.  That notably deals better
     with Distinct solutions -->
<!-- review: findall/3 and aggregate_all/3,4 loose variable identity -->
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
| Distinct solutions, sorted             | findall/3 and sort/2             |
| Solutions grouped by another variable  | setof/3, bagof/3, aggregate/3    |
| Is there a solution?                   | `\+ \+ Goal` or once/1           |
| Do all solutions pass a test?          | forall/2                         |
| A side effect for each solution        | forall/2                         |
| A constraint for each solution         | foreach/2                        |
| Fold over solutions in constant space  | foldall/4                        |

The examples below use these facts:

```
:- use_module(library(aggregate)).
:- use_module(library(apply)).
:- use_module(library(clpfd)).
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

## Distinct solutions: findall/3 and sort/2, or setof/3

setof/3 groups the solutions by the variables of the goal that do
not appear in the template.  It also fails if there are no
solutions.  If that is not what you want, collect the solutions
with findall/3 and remove duplicates with sort/2:

```
names_aged(Age, Names) :-
    findall(Name, age(Name, Age), Names0),
    sort(Names0, Names).
```

```
?- setof(Name, age(Name, Age), Names).
Age = 25,
Names = [bob] ;
Age = 31,
Names = [ann, cyd].
?- names_aged(_, Names).
Names = [ann, bob, cyd].
?- names_aged(99, Names).
Names = [].
```

## Copying: collect values, not constrained variables

findall/3, bagof/3 and setof/3 copy every solution.  This costs
memory in proportion to the size of the solution, so collect only
what you need.  A copy of a variable with constraints also copies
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
