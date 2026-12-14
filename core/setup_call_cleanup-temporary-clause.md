<!-- unapproved -->
<!-- review: Using memberchk(X, List) with a ground list is poor style and slow.  Better create a fact holding the values you accept and call that.  That is faster as well as cleaner to say what the set is about -->
# Temporarily adding a clause: collecting messages

A common pattern is to add a clause for the duration of a goal.  Use
the clause reference from asserta/2 so that Cleanup removes exactly
that clause, even if Goal raises an exception.  The example below
installs a thread_message_hook/3 clause that collects the warnings and
errors printed by Goal instead of printing them.

```
:- thread_local collected/1.
:- meta_predicate collect_messages(0, -).

collect_messages(Goal, Messages) :-
    retractall(collected(_)),
    setup_call_cleanup(
        asserta((user:thread_message_hook(Term, Kind, _Lines) :-
                     memberchk(Kind, [warning, error]),
                     assertz(collected(Kind-Term))),
                Ref),
        once(Goal),
        erase(Ref)),
    findall(M, retract(collected(M)), Messages).
```

Given `bad.pl`:

```text
p(X) :- q.
q.
```

```
?- collect_messages(load_files(bad, []), Msgs).
Msgs = [warning-singletons((p(_):-q), ['X'])].
?- collect_messages(fail, Msgs).
false.
```

The same pattern is used to temporarily set a Prolog flag
(current_prolog_flag/2 and set_prolog_flag/2 in Setup, restore the
old value in Cleanup) or a global variable.
