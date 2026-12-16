# Classifying answers as true or undefined

Under the Well Founded Semantics an answer of a tabled predicate is
true, false or *undefined*.  A program sees no difference between
true and undefined answers: both succeed.  call_delays/2 tells them
apart: the condition is `true` for a true answer.

Below, applications for a grant are checked against facts that are
not all verified yet.  An unverified fact is written using
undefined/0, so that every conclusion that depends on it is undefined
as well.

```
:- use_module(library(wfs)).

:- table eligible/1, resident/1, insured/1.

eligible(Person) :-
    resident(Person),
    insured(Person).

resident(ann).
resident(bob).
resident(eve) :- undefined.     % not yet verified

insured(ann).
insured(bob) :- undefined.      % not yet verified
insured(eve).

applicant(ann).
applicant(bob).
applicant(eve).
applicant(joe).

applicant_status(Person, Status) :-
    applicant(Person),
    findall(Condition,
            call_delays(eligible(Person), Condition),
            Conditions),
    conditions_status(Conditions, Status).

conditions_status([], rejected).
conditions_status([true], accepted).
conditions_status([Condition], pending) :-
    Condition \== true.
```

```
?- applicant_status(ann, Status).
Status = accepted.

?- applicant_status(bob, Status).
Status = pending.

?- applicant_status(joe, Status).
Status = rejected.
```

Without call_delays/2, `bob` and `eve` would be accepted.  Note the
findall/3: call_delays/2 behaves as call/1, so an undefined answer
stays undefined.  Calling it directly in an if-then-else would make
the status of `bob` undefined as well.  findall/3 only keeps the
condition, which makes the status definite.

The toplevel uses call_delays/2 to print an undefined answer and the
reason why:

```
?- eligible(bob).
% WFS residual program
    eligible(bob) :-
        insured(bob).
    insured(bob) :-
        undefined.
eligible(bob).
```

delays_residual_program/2 turns a condition into these clauses, so a
program can find the facts that block an application:

```
?- findall(Fact,
           ( call_delays(eligible(eve), Condition),
             delays_residual_program(Condition, Program),
             member((Fact :- undefined), Program)
           ),
           Facts).
Facts = [resident(eve)].
```
