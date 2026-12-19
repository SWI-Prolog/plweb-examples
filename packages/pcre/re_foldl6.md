<!-- unapproved -->
# Finding all matches of a regular expression

re_matchsub/4 finds only the first match and does not backtrack
over the others.  Collecting its solutions gives a single match:

```wrong
?- findall(N, ( re_matchsub("\\d+"/t, "1 and 22", M, []),
                N = M.0 ),
           Ns).
Ns = [1].
```

re_foldl/6 calls a predicate on every match, threading an
accumulator through the calls.  The flag `t` reads the matches as
Prolog terms, so numbers become numbers.

```prolog
:- use_module(library(pcre)).

sum_match(Match, Sum0, Sum) :-
    Sum is Sum0 + Match.0.

text_sum(Text, Sum) :-
    re_foldl(sum_match, "\\d+"/t, Text, 0, Sum, []).
```

```prolog
?- text_sum("1 apple, 22 pears and 300 figs", Sum).
Sum = 323.
```

To collect the matches in a list, build the list in reverse and
reverse it at the end:

```prolog
add_match(Match, Ms, [M|Ms]) :-
    M = Match.0.

text_numbers(Text, Numbers) :-
    re_foldl(add_match, "\\d+"/t, Text, [], Rev, []),
    reverse(Rev, Numbers).
```

```prolog
?- text_numbers("1 apple, 22 pears and 300 figs", Numbers).
Numbers = [1, 22, 300].
```
