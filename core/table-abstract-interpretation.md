# Tabling as the fixpoint engine of an abstract interpreter

An abstract interpreter runs a program on abstract values to find
properties that hold for all inputs.  Below, the values of a tiny
while-language are replaced by their sign: `neg`, `zero` or `pos`.
exec/3 reads like a concrete interpreter, but eval/3 may now return
several signs, and with finitely many abstract states a loop revisits
the same state.  Tabling exec/3 turns the interpreter into a fixpoint
computation that finds all reachable exit states and terminates.

```
:- table exec/3.

exec((A, B), S0, S) :-
    exec(A, S0, S1),
    exec(B, S1, S).
exec(X := E, S0, S) :-
    eval(E, S0, V),
    put_dict(X, S0, V, S).
exec(while(C, Body), S0, S) :-
    (   holds(C, S0)
    ->  exec(Body, S0, S1),
        exec(while(C, Body), S1, S)
    ;   S = S0
    ).

holds(X > 0, S) :-
    get_dict(X, S, pos).

eval(N, _, Sign) :-
    integer(N),
    V is sign(N),
    sign_value(Sign, V).
eval(X, S, Sign) :-
    atom(X),
    get_dict(X, S, Sign).
eval(A*B, S, Sign) :-
    eval(A, S, SA),
    eval(B, S, SB),
    sign_value(SA, VA),
    sign_value(SB, VB),
    V is VA*VB,
    sign_value(Sign, V).
eval(A-B, S, Sign) :-
    eval(A, S, SA),
    eval(B, S, SB),
    sign_value(SA, VA),
    sign_value(SB, VB),
    (   VA =:= VB, VA =\= 0          % e.g., pos-pos: any sign
    ->  sign_value(Sign, _)
    ;   V is sign(VA-VB),
        sign_value(Sign, V)
    ).

sign_value(neg, -1).
sign_value(zero, 0).
sign_value(pos, 1).

program(factorial,
        ( f := 1,
          while(n > 0, ( f := f*n, n := n-1 ))
        )).

program_run(Name, S0, S) :-
    program(Name, Stmt),
    exec(Stmt, S0, S).
```

The state is a dict that maps each variable to its sign.  Running
the factorial program for each sign of the input `n` shows that `f`
is positive on exit.  The analysis is safe, not exact: as `pos-pos`
may have any sign, it also reports a negative `n` after the loop.

```
?- sign_value(N, _),
   setof(S, program_run(factorial, #{n:N}, S), States).
N = neg,
States = [#{f:pos, n:neg}] ;
N = zero,
States = [#{f:pos, n:zero}] ;
N = pos,
States = [#{f:pos, n:neg}, #{f:pos, n:zero}].

?- forall(( sign_value(N, _),
            program_run(factorial, #{n:N}, S)
          ),
          get_dict(f, S, pos)).
true.
```

Without the table, exec/3 for a positive `n` returns the same exit
states over and over, because the loop body can always lead back to
`n` being positive.  Collecting them with setof/3 then runs out of
stack.

Based on an idea from David S. Warren, _Programming in Tabled Prolog_.
