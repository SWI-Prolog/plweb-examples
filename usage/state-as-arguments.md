<!-- unapproved -->
# Passing state as arguments

The first choice for data that changes during a computation is to
pass it as an argument: the old state goes in, the new state comes
out.  The state is an ordinary term on the Prolog stacks.  This needs
no declarations, backtracking restores the old state for free, and the
code is reentrant and thread-safe.

Below, a small interpreter runs assignments.  The variables of the
program are kept in a dict that foldl/4 passes from one statement to
the next:

```
:- use_module(library(apply)).

run(Statements, Env) :-
    foldl(exec, Statements, #{}, Env).

exec(Var = Expr, Env0, Env) :-
    eval(Expr, Env0, Value),
    put_dict(Var, Env0, Value, Env).

eval(N, _, N) :-
    number(N),
    !.
eval(Var, Env, Value) :-
    atom(Var),
    !,
    get_dict(Var, Env, Value).
eval(A+B, Env, Value) :-
    eval(A, Env, VA),
    eval(B, Env, VB),
    Value is VA+VB.
eval(A*B, Env, Value) :-
    eval(A, Env, VA),
    eval(B, Env, VB),
    Value is VA*VB.
```

```
?- run([x = 2, y = x*3, x = x+y], Env).
Env = #{x:8, y:6}.
```

Updating the state creates a new term: the old one is unchanged.  So
both are available, which makes it easy to compare states or to
undo a step:

```
?- run([x = 2], Env0),
   exec(x = x+1, Env0, Env).
Env0 = #{x:2},
Env = #{x:3}.
```

put_dict/4 copies the dict, which is fine for a few dozen keys.  For
large maps, use library(assoc) or library(rbtrees): their updates
take logarithmic time.  If many predicates must pass the state, a
DCG can pass it for you, and grouping several values in one term keeps
the argument lists short.
