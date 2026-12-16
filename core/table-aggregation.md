# Aggregating in tabled predicates: max and sum

A university decides that no manager may earn less than anyone in
their department, directly or further down.  Nobody's salary is
lowered, so some managers get a raise.  What does this cost?

The new salary of an employee is the maximum of their own salary and
the new salaries of the people in the department they head.  The
`max` mode in the table declaration keeps only the largest salary per
employee.  The provost heads `univ` and is also employed in it, so
the department relation has a cycle: without tabling,
`new_salary/2` loops.  The total is a `sum` table: it adds the
raises of all employees.

```
:- table new_salary(_,max).

new_salary(Emp, Salary) :-
    emp(Emp, _, Salary).
new_salary(Emp, Salary) :-
    dept(Dept, Emp),
    emp(Sub, Dept, _),
    new_salary(Sub, Salary).

:- table total_raise(sum).

total_raise(Raise) :-
    new_salary(Emp, New),
    emp(Emp, _, Old),
    Raise is New-Old.

% dept(Dept, Head)
dept(univ, provost).
dept(ceas, dean_ceas).
dept(cs,   chair_cs).
dept(ee,   chair_ee).

% emp(Name, Dept, Salary)
emp(provost,   univ, 87000).
emp(dean_ceas, univ, 91000).
emp(chair_cs,  ceas, 95000).
emp(chair_ee,  ceas, 93000).
emp(prof1_cs,  cs,   65000).
emp(prof2_cs,  cs,   97000).
emp(prof1_ee,  ee,   90000).
emp(prof2_ee,  ee,   94000).
```

```
?- new_salary(chair_ee, Salary).
Salary = 94000.

?- new_salary(provost, Salary).
Salary = 97000.

?- total_raise(Cost).
Cost = 19000.
```

## Pitfall: sum counts derivations

A `sum` table adds the moded argument of every derivation, also if
two derivations give the same answer.  This is what we want when two
employees get the same raise.  It also means that overlapping clauses
count twice.  Below, the department heads are already employees, so
their salaries are added twice:

```wrong
:- table payroll(sum).

payroll(Salary) :-
    emp(_, _, Salary).
payroll(Salary) :-
    dept(_, Head),
    emp(Head, _, Salary).
```

```wrong
?- payroll(Total).
Total = 1078000.
```

With the first clause only, the total is 712,000.  A table without
a mode collects a _set_ of answers, where such overlap does no harm.

Adapted from David S. Warren, _Programming in Tabled Prolog_.
