# Tabling finite automata: from an NFA to a DFA

A regular expression compiler first builds a nondeterministic finite
automaton (NFA) with *epsilon moves*, moves that read no input.  It
then turns it into a deterministic automaton (DFA) whose states are
sets of NFA states.  Both steps are fixpoint computations, which
tabling handles directly.  Below is the NFA for `(a|b)*abb` that
Thompson's construction produces.

```
:- use_module(library(apply)).
:- use_module(library(yall)).

nfa_epsilon(0, 1).
nfa_epsilon(0, 7).
nfa_epsilon(1, 2).
nfa_epsilon(1, 4).
nfa_epsilon(3, 6).
nfa_epsilon(5, 6).
nfa_epsilon(6, 1).
nfa_epsilon(6, 7).

nfa_move(2, a, 3).
nfa_move(4, b, 5).
nfa_move(7, a, 8).
nfa_move(8, b, 9).
nfa_move(9, b, 10).

nfa_start(0).
nfa_final(10).
```

The *epsilon closure* of a state is the set of states reachable by
epsilon moves alone.  The definition is left-recursive: without the
table, it returns some states and then runs out of stack.  A DFA state is the closure of the start state, or
the target of a move from a DFA state.  setof/3 collects the targets
for each symbol: it backtracks over `Sym`, the only free variable.

```
:- table closure/2, dfa_state/1.

closure(S, S).
closure(S0, S) :-
    closure(S0, S1),
    nfa_epsilon(S1, S).

dfa_start(D) :-
    nfa_start(S0),
    setof(S, closure(S0, S), D).

dfa_state(D) :-
    dfa_start(D).
dfa_state(D) :-
    dfa_state(D0),
    dfa_move(D0, _, D).

dfa_move(D0, Sym, D) :-
    dfa_state(D0),
    setof(S, S0^S1^( member(S0, D0),
                     nfa_move(S0, Sym, S1),
                     closure(S1, S)
                   ), D).

dfa_final(D) :-
    dfa_state(D),
    nfa_final(F),
    memberchk(F, D).

dfa_accepts(String) :-
    string_chars(String, Chars),
    dfa_start(D0),
    foldl([Sym,S0,S]>>dfa_move(S0, Sym, S), Chars, D0, D),
    dfa_final(D).
```

The NFA has 11 states, so a DFA could have 2^11 states.  Only the
5 reachable sets are built:

```
?- dfa_state(D).
D = [0, 1, 2, 4, 7] ;
D = [1, 2, 3, 4, 6, 7, 8] ;
D = [1, 2, 4, 5, 6, 7] ;
D = [1, 2, 4, 5, 6, 7, 9] ;
D = [1, 2, 4, 5, 6, 7, 10].

?- dfa_accepts("babb").
true.

?- dfa_accepts("abba").
false.
```

setof/3 collects all answers of its goal at once, so the goal must
not depend on a table that is still being filled.  Here it calls
closure/2, which does not depend on dfa_state/1, so its tables are
complete when setof/3 runs.  Had the goal called dfa_state/1,
SWI-Prolog would have raised a *tabling dependency error*.

Adapted from David S. Warren, _Programming in Tabled Prolog_.
