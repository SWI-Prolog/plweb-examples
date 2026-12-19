<!-- unapproved -->
# Finding files in a directory tree

directory_member/3 enumerates the entries of a directory.  With
`recursive(true)` it walks the whole tree.  The other options filter
the results, e.g., by extension or file type.  `hidden(false)` skips
entries starting with a dot, such as `.git`.

Given `project/src/main.pl`:

```text
:- initialization(main, main).
```

Given `project/src/util/lists.pl`:

```text
:- module(lists, []).
```

Given `project/.git/hooks/check.pl`:

```text
:- initialization(halt).
```

Given `project/README.md`:

```text
# Project
```

The order in which directory_member/3 returns the entries depends on
the file system.  Sort the result if the order matters:

```prolog
?- findall(File,
           directory_member(project, File,
                            [ recursive(true),
                              extensions([pl]),
                              hidden(false)
                            ]),
           _Files0),
   sort(_Files0, Files).
Files = ['project/src/main.pl', 'project/src/util/lists.pl'].
```

The members are paths relative to the current directory if the
directory is relative.  directory_file_path/3 and
relative_file_name/3 from the same library help to work with such
paths:

```prolog
?- directory_file_path(Dir, Base, 'project/src/util/lists.pl').
Dir = 'project/src/util',
Base = 'lists.pl'.

?- relative_file_name('project/src/util/lists.pl',
                      'project/src/main.pl', Relative).
Relative = 'util/lists.pl'.
```

make_directory_path/1 creates a directory and its missing parents,
and succeeds if the directory already exists:

```prolog
?- make_directory_path('build/out'),
   copy_file('project/src/main.pl', 'build/out'),
   exists_file('build/out/main.pl').
true.
```
