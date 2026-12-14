<!-- unapproved -->
<!-- review: use string(Key) rather than Key -->
# Extracting a single value from a file

To find one item in a file you can describe the content before it as
string//1 and the content after it as remainder//1.  phrase_from_file/2
reads the file lazily, so remainder//1 does not read the rest of the
file.  The cut stops the search at the first match.  This example
reads a value from a CMake cache file, which has lines like
`CMAKE_BUILD_TYPE:STRING=Release`.  The grammar requires a newline
before the key.  That is fine here because the first line of a CMake
cache file is a comment.

```
:- use_module(library(dcg/basics)).

cmake_cache_value(File, Key, Value) :-
    atom_codes(Key, KeyCodes),
    phrase_from_file(cache_value(KeyCodes, Codes), File),
    atom_codes(Value, Codes).

cache_value(Key, Value) -->
    string(_), "\n", Key, ":",
    string_without("=\n", _Type), "=",
    !,
    string_without("\n", Value),
    remainder(_).
```

Given `CMakeCache.txt`:

```text
# This is the CMakeCache file.
//Choose the type of build
CMAKE_BUILD_TYPE:STRING=Release
//Install path prefix
CMAKE_INSTALL_PREFIX:PATH=/usr/local
SWIPL_PACKAGES_X:BOOL=ON
```

```
?- cmake_cache_value('CMakeCache.txt', 'CMAKE_BUILD_TYPE',
                     Type).
Type = 'Release'.
?- cmake_cache_value('CMakeCache.txt', 'NO_SUCH_KEY', Value).
false.
```

The grammar must describe the _whole_ file.  If remainder//1 is left
out, the match fails unless the file ends with the matched text:

```wrong
?- phrase_from_file((string(_), "Release"), 'CMakeCache.txt').
false.
```

```
?- phrase_from_file((string(_), "Release", remainder(_)),
                    'CMakeCache.txt').
true ;
false.
```

The `false` after `;` shows that string//1 keeps looking for more
matches.  This is why cache_value//2 above has a cut.
