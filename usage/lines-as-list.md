# Read all lines to a list

```
file_lines(File, Lines) :-
    setup_call_cleanup(open(File, read, In),
       stream_lines(In, Lines),
       close(In)).

stream_lines(In, Lines) :-
    read_string(In, _, Str),
    string_lines(Str, Lines).
```

This loads all lines to memory as strings.  string_lines/2 removes the
newline at the end of the last line, so there is no empty string at the
end of the list.

Given `words.txt`:

```text
aardvark
abacus
abandon
abbey
```

```
?- file_lines("words.txt", Lines).
Lines = ["aardvark", "abacus", "abandon", "abbey"].
```
