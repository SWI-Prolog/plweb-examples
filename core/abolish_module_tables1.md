# Clearing the tables of a module after reloading its data

A module may table several predicates to cache results derived from
data it loads.  When it reloads the data, all these tables are out of
date.  abolish_module_tables/1 clears every table of the module in
one call, without touching the tables of other modules.

```
:- module(org_chart, [load_staff/1, manages/2, team_size/2]).
:- use_module(library(csv)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).

:- dynamic reports_to/2.                % Employee, Manager
:- table manages/2, team_size/2.

manages(Manager, Employee) :-
    reports_to(Employee, Manager).
manages(Manager, Employee) :-
    reports_to(Mid, Manager),
    manages(Mid, Employee).

team_size(Manager, Size) :-
    aggregate_all(count, manages(Manager, _), Size).

load_staff(File) :-
    csv_read_file(File, Rows,
                  [functor(reports_to), arity(2)]),
    retractall(reports_to(_, _)),
    maplist(assertz, Rows),
    abolish_module_tables(org_chart).
```

Given `staff-2025.csv`:

```text
anna,ceo
bob,anna
carol,anna
```

Given `staff-2026.csv`:

```text
anna,ceo
bob,anna
carol,bob
dave,ceo
erin,dave
```

```
?- load_staff('staff-2025.csv'), team_size(ceo, N).
N = 3.

?- load_staff('staff-2026.csv'), team_size(ceo, N).
N = 5.

?- team_size(anna, N).
N = 2.
```

Without the call to abolish_module_tables/1, the second query would
still answer `N = 3`.

abolish_module_tables/1 only clears the tables of the module itself.
It does not follow dependencies: if a tabled predicate in another
module calls team_size/2, its table keeps the answers computed from
the old data.  Clear such tables as well, for example using
abolish_table_subgoals/1.

Declaring the dynamic predicate and all tabled predicates that depend
on it `incremental` (see table/1) keeps all tables up to date, also
across modules.  It invalidates the dependent tables on every assert
and retract, though.  When all data is replaced at once and no other
module tables results derived from it, clearing the tables once is
simpler.
