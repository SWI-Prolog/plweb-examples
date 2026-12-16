# A tabled grammar over input positions

Tabling a grammar makes left recursion terminate, as shown in the
example _Tabling a left-recursive grammar_ for table/1.  Over a list,
however, a tabled grammar is slow on long input.  The non-terminal
`expr//1` is the predicate `expr(V, S0, S)`.  Each call variant gets
its own table, keyed by the input list `S0`, and each answer holds
the remainder `S`.  A call at position _i_ thus stores the _n-i_
codes that follow, and so do its answers.  Over all positions, time
and space grow with the square of the input length.

The cure is to describe positions with integers.  Below, the input is
a string that every non-terminal passes on, and the DCG arguments
are the offsets before and after a phrase.  `char//2` replaces the
list terminal: it reads one character with sub_string/5.  The
grammar evaluates sums, differences and products of digits.

```
:- table expr//2, term//2.

expr(T, V) --> expr(T, X), char(T, "+"), term(T, Y),
    { V is X+Y }.
expr(T, V) --> expr(T, X), char(T, "-"), term(T, Y),
    { V is X-Y }.
expr(T, V) --> term(T, V).

term(T, V) --> term(T, X), char(T, "*"), factor(T, Y),
    { V is X*Y }.
term(T, V) --> factor(T, V).

factor(T, V) --> char(T, C), { char_type(C, digit(V)) }.
factor(T, V) --> char(T, "("), expr(T, V), char(T, ")").

char(Text, C, I0, I) :-
    sub_string(Text, I0, 1, _, C),
    I is I0+1.

text_value(Text, Value) :-
    string_length(Text, Len),
    expr(Text, Value, 0, Len).
```

```
?- text_value("9-4-3", V).
V = 2.

?- text_value("2*(3+4)-1", V).
V = 13.
```

The tables now hold integers instead of lists.  The query below
evaluates an expression of 7,999 characters in a fraction of a
second.  The same grammar over a list of codes takes more than 30
times as long on half this input, and on this input it runs out of
table space.

```
?- length(_Ds, 4000), maplist(=("7"), _Ds),
   atomic_list_concat(_Ds, "-", _A),
   atom_string(_A, _Text),
   text_value(_Text, V).
V = -27986.
```

The non-terminals compute a value rather than a parse tree.  The
table for `expr(T, V, 0, I)` holds an answer for every prefix of the
input that is an expression; with trees, these answers grow with the
input and the tables become quadratic again.

The text is part of every call, so tables for different texts do not
clash and the program needs no global state.  Finding the table of a
call hashes the string, though, which becomes noticeable for texts of
tens of thousands of characters.  For such input, pass an atom and
read it with sub_atom/5: an atom is looked up in constant time.

The tables of a text stay until they are cleared:

```
?- abolish_table_subgoals(expr(_, _, _, _)),
   abolish_table_subgoals(term(_, _, _, _)).
true.
```

Adapted from David S. Warren, _Programming in Tabled Prolog_.
