# Stratified negation: following chains of duplicate issues

In an issue tracker, an issue can be closed as a duplicate of one or
more other issues, and people sometimes mark two issues as duplicates
of each other.  Starting from an issue, we want the issues where the
chains end: issues that only lead to issues that lead back to them.
reaches/2 is left-recursive and terminates on the cycles because it is
tabled.  An issue is *forwarded* if it reaches an issue that does not
reach back.

```
:- table reaches/2, forwarded/1, smaller_equivalent/1.

reaches(Issue, Other) :-
    duplicate(Issue, Other).
reaches(Issue, Other) :-
    reaches(Issue, Between),
    duplicate(Between, Other).

forwarded(Issue) :-
    reaches(Issue, Other),
    tnot(reaches(Other, Issue)).

issue_final(Issue, Final) :-
    reaches(Issue, Final),
    tnot(forwarded(Final)).

issue_canonical(Issue, Canonical) :-
    issue_final(Issue, Canonical),
    tnot(smaller_equivalent(Canonical)).

smaller_equivalent(Issue) :-
    reaches(Issue, Other),
    Other @< Issue,
    reaches(Other, Issue).

duplicate(10, 11).
duplicate(11, 12).
duplicate(12, 13).
duplicate(13, 12).
duplicate(10, 14).
duplicate(14, 15).
duplicate(15, 14).
duplicate(15, 16).
```

Issues 12 and 13 form a final cycle, and so does issue 16 on its own.
The cycle of 14 and 15 is not final: it leads on to 16.
issue_canonical/2 keeps one issue per final cycle, the smallest.

```
?- issue_final(10, Final).
Final = 12 ;
Final = 16 ;
Final = 13.

?- issue_canonical(10, Canonical).
Canonical = 12 ;
Canonical = 16 ;
false.

?- issue_canonical(14, Canonical).
Canonical = 16.
```

The program is *stratified*: no predicate depends on its own
negation.  forwarded/1 negates reaches/2, which does not depend on
forwarded/1, and so on.  The negated tables are therefore complete
before they are used, and every answer is true or false, never
undefined.  For the same reason `\+` instead of tnot/1 gives the same
answers here; tnot/1 requires the negated goal to be tabled, `\+` does
not.  `\+` is safe as long as the negated goal cannot depend on a table
that is still being computed.  When negation is part of a cycle, use
tnot/1: `\+` then raises an error, as shown for tnot/1.

Adapted from David S. Warren, _Programming in Tabled Prolog_.
