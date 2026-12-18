<!-- unapproved -->
# Generating text with `==>/2` DCG rules

DCG rules written with `==>` use single sided unification, like
`=>/2` rules.  This suits grammars that _generate_ text from a term:
a rule is selected by the term, and a term that the grammar does not
cover raises an error instead of failing.  Below, a grammar writes
sections of settings in the INI format:

```
:- use_module(library(dcg/basics)).

ini([]) ==> [].
ini([Section|Sections]) ==>
    section(Section),
    ini(Sections).

section(Name-Settings) ==>
    "[", atom(Name), "]\n",
    settings(Settings).

settings([]) ==> [].
settings([Key=Value|Settings]) ==>
    atom(Key), "=", value(Value), "\n",
    settings(Settings).

value(Value), number(Value) ==> number(Value).
value(Value), atom(Value) ==> atom(Value).
value(Value), string(Value) ==>
    { string_codes(Value, Codes) },
    "\"", string(Codes), "\"".

write_ini(Sections) :-
    phrase(ini(Sections), Codes),
    format("~s", [Codes]).
```

A guard after the head, such as `number(Value)`, selects between rules
for the same term pattern.  The guard is not translated as a DCG
body.

```
?- write_ini([server-[port=8080, host=localhost],
              log-[file="server.log"]]).
[server]
port=8080
host=localhost
[log]
file="server.log"
true.
```

A value or setting that the grammar does not cover is reported at the
nonterminal that has no rule for it.  With `-->` rules, write_ini/1
would just fail:

```
?- catch(write_ini([server-[port=[80, 8080]]]),
         error(E, _), true).
E = existence_error(matching_rule, value([80, 8080], _, _)).
?- catch(write_ini([server-[port]]), error(E, _), true).
E = existence_error(matching_rule, settings([port], _, _)).
```

The two extra arguments in the error are the difference list of the
DCG translation.  For parsing, `==>` is of little use: the arguments
of a parser are output, and the input list must be unified with the
grammar.  See also [`=>/2` rules](</examples/core/ssu>).
