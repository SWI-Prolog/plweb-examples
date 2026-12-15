<!-- unapproved -->
# Sorted lists per group with setof/3

setof/3 returns one sorted list without duplicates for each binding
of the *free* variables: the variables of the goal that are not in
the template.  Use `Var^Goal` to exclude a variable from the
grouping.

```
% enrolled(Student, Course, Year)
enrolled(bob, logic,  2025).
enrolled(ann, logic,  2025).
enrolled(ann, prolog, 2026).
enrolled(cyd, logic,  2026).
enrolled(bob, prolog, 2026).
enrolled(ann, logic,  2026).
```

The students of each course and year:

```
?- setof(S, enrolled(S, Course, Year), Students).
Course = logic,
Year = 2025,
Students = [ann, bob] ;
Course = logic,
Year = 2026,
Students = [ann, cyd] ;
Course = prolog,
Year = 2026,
Students = [ann, bob].
```

The students of each course over all years.  `Year^` removes the
year from the groups, and `ann`, who took logic twice, appears once:

```
?- setof(S, Year^enrolled(S, Course, Year), Students).
Course = logic,
Students = [ann, bob, cyd] ;
Course = prolog,
Students = [ann, bob].
```

To get all groups in one term, nest setof/3.  The inner call
enumerates the groups, and the outer call collects them as pairs:

```
course_students(Pairs) :-
    setof(Course-Students,
          setof(S, Year^enrolled(S, Course, Year), Students),
          Pairs).
```

```
?- course_students(Pairs).
Pairs = [logic-[ann, bob, cyd], prolog-[ann, bob]].
```

If you do not need groups and want `[]` if there are no
solutions, use findall/3 and sort/2.  This needs no `^`:

```
?- findall(S, enrolled(S, _, _), Ss), sort(Ss, Students).
Ss = [bob, ann, ann, cyd, bob, ann],
Students = [ann, bob, cyd].
```

## Variables in the solutions

findall/3 copies each solution, so the variables in its result are
new variables.  setof/3 and bagof/3 copy the solutions as well, but
then unify the free variables of the goal with their copies.  The
result therefore shares the variables of the goal.  setof/3 removes
duplicates using `==/2`, so different variables stay different:

```
?- findall(X, member(X, [A, B, A]), L).
L = [_, _, _].
?- setof(X, member(X, [A, B, A]), L).
L = [A, B].
```
