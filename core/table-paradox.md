# The barber paradox: an undefined answer

The barber shaves everyone who does not shave himself.  Does the
barber shave himself?  If he does, he should not; if he does not, he
should.  Without tabling, Prolog recurses on this question until it runs out
of stack.  With tabling and
tnot/1 the answer is *undefined* under the [Well Founded
Semantics](</pldoc/man?section=WFS>).

```
:- table shaves/2.

shaves(john, john).
shaves(bill, bill).
shaves(barber, Person) :-
    person(Person),
    tnot(shaves(Person, Person)).

person(john).
person(bill).
person(barber).
```

The residual program is the rule that defines the answer in terms of
its own negation.  The questions about John and Bill have a definite
answer.

```
?- shaves(barber, barber).
% WFS residual program
    shaves(barber, barber) :-
        tnot(shaves(barber, barber)).
shaves(barber, barber).

?- shaves(barber, john).
false.
```

With `\+` instead of tnot/1, the question raises an error: `\+` cannot
wait for the table of `shaves(barber, barber)`, which it is computing
itself.

```wrong
:- table naf_shaves/2.

naf_shaves(barber, Person) :-
    person(Person),
    \+ naf_shaves(Person, Person).
```

```wrong
?- naf_shaves(barber, barber).
ERROR: Illegal cut in naf_shaves/2: it prunes a call to an incomplete table
```

## Do not leave out person/1

Without person/1, the variable in tnot/1 may be unbound.  tnot/1 then
asks whether *nobody* shaves himself, which is false because John
does.  The general question gives no answers, while the specific one
is still undefined.

```wrong
:- table loose_shaves/2.

loose_shaves(john, john).
loose_shaves(barber, Person) :-
    tnot(loose_shaves(Person, Person)).
```

```wrong
?- loose_shaves(barber, Person).
false.

?- loose_shaves(barber, barber).
% WFS residual program
    loose_shaves(barber, barber) :-
        tnot(loose_shaves(barber, barber)).
loose_shaves(barber, barber).
```

Adapted from David S. Warren, _Programming in Tabled Prolog_.
