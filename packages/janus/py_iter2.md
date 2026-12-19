<!-- unapproved -->
# Iterating over a Python generator

py_iter/2 backtracks over the values of a Python iterator, such as a
generator, a `range` or the result of a function from `itertools`.
The values are produced one by one, so the iterator may be long or
even infinite.

```prolog
?- findall(X, py_iter(itertools:permutations([a, b, c], 2), X),
           Pairs).
% Interactive session; added `.` to Python `sys.path`
Pairs = [a-b, a-c, b-a, b-c, c-a, c-b].
```

The generator below yields the words of a text in lower case.

Given `words.py`:

```text
import re

def words(text):
    for m in re.finditer(r"\w+", text):
        yield m.group(0).lower()
```

```prolog
:- use_module(library(janus)).

text_word(Text, Word) :-
    py_iter(words:words(Text), Word).
```

```prolog
?- text_word("The cat saw THE hat", Word).
Word = the ;
Word = cat ;
Word = saw ;
Word = the ;
Word = hat.

?- aggregate_all(count, text_word("The cat saw THE hat", the),
                 Count).
Count = 2.
```

Stopping early, e.g., with once/1 or limit/2, leaves the rest of the
generator unused:

```prolog
?- once(text_word("one two three", Word)).
Word = one.
```

Python finds `words.py` because an interactive session adds the
current directory to the module search path.  Programs use
py_add_lib_dir/1 to add a directory, or py_module/2 to define a
module from a string.
