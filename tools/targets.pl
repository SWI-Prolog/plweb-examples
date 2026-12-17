/*  Part of SWI-Prolog examples

    Copyright (C): 2026, SWI-Prolog Solutions b.v.
    SPDX-License-Identifier: 0BSD
*/

:- module(targets,
          [ targets/3                   % +Specs, -Targets, +Options
          ]).
:- use_module(library(main)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(option)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).
:- use_module(library(dcg/basics)).

/** <module> List predicates to write examples for

Usage:

    swipl tools/targets.pl [--missing] [--min=N] Target ...

Target is a library (`library(lists)`, `library(http/json)`), a Prolog
file or a directory, which is searched recursively for module files.
For each predicate exported by these modules it prints a line

    Name/Arity (or Name//Arity)  Library  Files  Examples

  - Files is the number of corpus files (see corpus.sh) that contain
    `Name(`.  It ignores the arity and counts the defining file and
    tests, so it is an upper bound used to rank the predicates.
  - Examples is the number of files in this repository that mention
    `Name(` or are named after the predicate.

Lines are sorted on Files, most used first.  With `--missing`, only
predicates without examples are listed.  `--min=N` drops predicates
used in fewer than N files.
*/

:- initialization(main, main).

main(Argv) :-
    argv_options(Argv, Specs, Options),
    (   Specs == []
    ->  argv_usage(debug)
    ;   true
    ),
    targets(Specs, Targets, Options),
    forall(member(t(PI, Lib, Files, Examples), Targets),
           format("~q\t~q\t~d\t~d~n", [PI, Lib, Files, Examples])).

opt_type(missing, missing, boolean).
opt_type(min,     min,     nonneg).
opt_type(corpus,  corpus,  file).

opt_help(missing, "Only list predicates without examples").
opt_help(min,     "Only list predicates used in at least this many files").
opt_help(corpus,  "File listing the corpus (default from corpus.sh)").
opt_help(help(usage), " [option ...] Target ...").

%!  targets(+Specs, -Targets, +Options) is det.
%
%   Targets is a list t(PI, Library, Files, Examples).

targets(Specs, Targets, Options) :-
    convlist(spec_term, Specs, Terms),
    foldl(spec_files, Terms, Files0, []),
    sort(Files0, Files),
    findall(PI-Lib, (member(F, Files), module_export(F, PI, Lib)), Pairs0),
    sort(Pairs0, Pairs),
    pairs_keys(Pairs, PIs),
    findall(Name, (member(PI, PIs), pi_name(PI, Name)), Names0),
    sort(Names0, Names),
    corpus_counts(Names, Counts, Options),
    example_texts(Texts),
    option(min(Min), Options, 0),
    findall(N-t(PI, Lib, N, E),
            ( member(PI-Lib, Pairs),
              pi_name(PI, Name),
              (   memberchk(Name-N, Counts) -> true ; N = 0 ),
              N >= Min,
              example_count(PI, Texts, E),
              \+ ( option(missing(true), Options), E > 0 )
            ),
            Scored),
    sort(1, @>=, Scored, Sorted),
    pairs_values(Sorted, Targets).

pi_name(Name/_, Name).
pi_name(Name//_, Name).

spec_term(Spec, Term) :-
    catch(term_string(Term, Spec), _, fail),
    compound(Term),
    !.
spec_term(Spec, Spec).

spec_files(Spec, Files, Tail) :-
    compound(Spec),
    !,
    absolute_file_name(Spec, File,
                       [ file_type(prolog), access(read) ]),
    Files = [File|Tail].
spec_files(Dir, Files, Tail) :-
    exists_directory(Dir),
    !,
    findall(F, directory_member(Dir, F,
                                [ recursive(true), extensions([pl]) ]),
            Fs),
    append(Fs, Tail, Files).
spec_files(File, [File|Tail], Tail).

%!  module_export(+File, -PI, -Library) is nondet.
%
%   PI is exported from the module File.  The module header is the
%   first term of the file, possibly after an encoding directive.  PI is Name/Arity or Name//Arity.

module_export(File, PI, Lib) :-
    catch(setup_call_cleanup(
              open(File, read, In),
              module_header(In, Exports),
              close(In)),
          _, fail),
    is_list(Exports),
    library_spec(File, Lib),
    member(Export, Exports),
    export_pi(Export, PI).

%   The module header may be preceded by :- encoding(Enc).

module_header(In, Exports) :-
    read_term(In, Term, [syntax_errors(quiet)]),
    (   Term = (:- module(_, Exports))
    ->  true
    ;   Term = (:- encoding(_))
    ->  module_header(In, Exports)
    ).

export_pi(Name/Arity, Name/Arity) :- atom(Name), integer(Arity).
export_pi(Name//Arity, Name//Arity) :- atom(Name), integer(Arity).

library_spec(File, Lib) :-
    file_name_extension(Base, _, File),
    (   file_name_on_path(Base, Lib0),
        Lib0 = library(_)
    ->  Lib = Lib0
    ;   atomic_list_concat(Parts, /, Base),
        append(_, [library|Rest], Parts),
        Rest \== []
    ->  atomic_list_concat(Rest, /, Path),
        term_to_atom(Spec, Path),
        Lib = library(Spec)
    ;   Lib = Base
    ).

%!  corpus_counts(+Names, -Counts, +Options) is det.
%
%   Counts is a list Name-NumberOfFiles.  This uses a single pass of
%   grep over the corpus.

corpus_counts([], [], _) :- !.
corpus_counts(Names, Counts, Options) :-
    corpus_file(Corpus, Options),
    atomic_list_concat(Names, '|', Alt),
    format(string(Regex), "(^|[^A-Za-z0-9_])(~w)\\(", [Alt]),
    setup_call_cleanup(
        process_create(path(sh),
                       [ '-c', 'tr "\\n" "\\0" < "$1" | xargs -0 grep -o -H -E -- "$2" || true',
                         sh, Corpus, Regex ],
                       [ stdout(pipe(Out)), stderr(null) ]),
        read_matches(Out, Matches),
        close(Out)),
    sort(Matches, Unique),              % File-Name, once per file
    pairs_values(Unique, Found),
    msort(Found, Sorted),
    clumped(Sorted, Counts).

read_matches(In, Matches) :-
    read_line_to_string(In, Line),
    (   Line == end_of_file
    ->  Matches = []
    ;   match(Line, File, Name)
    ->  Matches = [File-Name|Rest],
        read_matches(In, Rest)
    ;   read_matches(In, Matches)
    ).

match(Line, File, Name) :-
    sub_string(Line, Sep, _, _, ":"),
    !,
    sub_string(Line, 0, Sep, _, File),
    Start is Sep+1,
    sub_string(Line, Start, _, 0, Match0),
    string_codes(Match0, Codes),
    phrase(name_in_match(NameCodes), Codes),
    atom_codes(Name, NameCodes).

name_in_match(Name) -->
    (   [C], { \+ code_type(C, csym) } -> [] ; [] ),
    string_without(`(`, Name),
    "(".

corpus_file(Corpus, Options) :-
    option(corpus(Corpus), Options),
    !.
corpus_file(Corpus, _) :-
    getenv('EXAMPLES_CORPUS', Corpus),
    !.
corpus_file(Corpus, _) :-
    expand_file_name('~/.cache/swipl-examples/corpus.txt', [Corpus]),
    (   exists_file(Corpus)
    ->  true
    ;   format(user_error, "No corpus: run tools/corpus.sh~n", []),
        halt(1)
    ).

%!  example_texts(-Texts) is det.
%
%   Texts is a list Base-Text for all example files in this repository.

example_texts(Texts) :-
    module_property(targets, file(Me)),
    file_directory_name(Me, ToolDir),
    file_directory_name(ToolDir, Repo),
    findall(Base-Text,
            ( directory_member(Repo, F,
                               [ recursive(true), extensions([md]) ]),
              \+ sub_atom(F, _, _, _, '/.'),
              file_base_name(F, Name),
              file_name_extension(Base, md, Name),
              Base \== 'README',
              read_file_to_string(F, Text, [encoding(utf8)])
            ),
            Texts).

example_count(Name//Arity, Texts, Count) :-
    !,
    example_count(Name/Arity, Texts, Count).
example_count(Name/Arity, Texts, Count) :-
    atom_concat(Name, Arity, NameArity),
    format(string(Call), "~w(", [Name]),
    aggregate_all(count,
                  ( member(Base-Text, Texts),
                    (   Base == Name
                    ;   Base == NameArity
                    ;   sub_string(Text, _, _, _, Call)
                    )
                  ),
                  Count).
