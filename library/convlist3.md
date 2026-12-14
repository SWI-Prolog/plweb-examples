<!-- unapproved -->
# Parsing the lines that parse with convlist/3

convlist/3 maps each element with a goal and drops the elements for
which the goal fails.  This makes it a good fit for reading input in
which some lines are headers, blank or malformed.

Given `scores.csv`:

```text
name,score
alice, 82
bob, n/a

carol, 95
```

```
:- use_module(library(apply)).
:- use_module(library(readutil)).

file_scores(File, Scores) :-
    read_file_to_string(File, String, []),
    split_string(String, "\n", "\r", Lines),
    convlist(score_line, Lines, Scores).

score_line(Line, Name-Score) :-
    split_string(Line, ",", " ", [NameS, ScoreS]),
    number_string(Score, ScoreS),
    atom_string(Name, NameS).
```

The header, the line for `bob` and the empty lines fail in
score_line/2 and are skipped:

```
?- file_scores('scores.csv', Scores).
Scores = [alice-82, carol-95].
```

With maplist/3 the first line that does not parse makes the whole
call fail:

```
?- maplist(score_line, ["alice, 82", "bob, n/a"], Scores).
false.
```

convlist/3 is deterministic: it uses only the first solution of the
goal for each element.
