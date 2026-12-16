# Tabling a left-recursive grammar

Arithmetic operators such as `-` and `/` associate to the left:
`10-4-3` means `(10-4)-3`.  The grammar rule that says this directly,
`expr --> expr, "-", term`, is left-recursive: plain Prolog calls
`expr//1` again without consuming input and runs out of stack.  Tabling
the non-terminals makes the natural grammar terminate.

```
:- use_module(library(dcg/basics)).

:- table expr//1, term//1.

expr(X+Y) --> expr(X), "+", term(Y).
expr(X-Y) --> expr(X), "-", term(Y).
expr(X)   --> term(X).

term(X*Y) --> term(X), "*", factor(Y).
term(X/Y) --> term(X), "/", factor(Y).
term(X)   --> factor(X).

factor(X) --> number(X).
factor(X) --> "(", expr(X), ")".

string_expr(String, Expr) :-
    string_codes(String, Codes),
    phrase(expr(Expr), Codes).
```

The parse tree is built with the correct associativity, so evaluating
it gives the expected value:

```
?- string_expr("10-4-3", Expr), Value is Expr.
Expr = 10-4-3,
Value = 3.

?- string_expr("2*(3+4)-1", Expr).
Expr = 2*(3+4)-1.

?- string_expr("2*", Expr).
false.
```

The usual way to avoid left recursion in plain Prolog is to make the
rule right-recursive.  This terminates, but now `-` associates to the
right and the value is wrong:

```wrong
right_expr(X-Y) --> number(X), "-", right_expr(Y).
right_expr(X)   --> number(X).
```

```wrong
?- phrase(right_expr(Expr), `10-4-3`), Value is Expr.
Expr = 10-(4-3),
Value = 9 ;
false.
```

A tabled non-terminal creates a table for each input list it is
called with, and each table holds the remaining input.  This is fine
for an expression or a line of text, but the time grows
quadratically with the length of the input.
