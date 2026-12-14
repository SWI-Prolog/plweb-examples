/*  Part of SWI-Prolog examples

    Copyright (C): 2026, SWI-Prolog Solutions b.v.
    SPDX-License-Identifier: 0BSD
*/

:- module(example_md,
          [ parse_example/4             % +Text, -Program, -Queries, -DataFiles
          ]).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(yall)).

/** <module> Parse an example file

See check_examples.pl for the format.
*/

                 /*******************************
                 *        PARSE MARKDOWN        *
                 *******************************/

%!  parse_example(+Text, -Program, -Queries, -DataFiles) is det.
%
%   Program is a list of strings (program blocks), Queries a list of
%   query(Query, ExpectedLines, Check) and DataFiles a list of
%   File-Content.

parse_example(Text, Program, Queries, DataFiles) :-
    split_string(Text, "\n", "", Lines),
    blocks(Lines, "", Blocks),
    foldl(classify, Blocks, [], RevItems),
    reverse(RevItems, Items),
    convlist([program(P), P]>>true, Items, Program),
    convlist([queries(Q), Q]>>true, Items, QueryLists),
    append(QueryLists, Queries),
    convlist([file(F,C), F-C]>>true, Items, DataFiles).

%!  blocks(+Lines, +PrevNonBlank, -Blocks) is det.
%
%   Find the fenced code blocks.  PlDoc accepts ``` or ~~~, optionally
%   followed by a single word.  Each block is block(Info, Before,
%   BodyLines), where Before is the last non-blank line before it.

blocks([], _, []).
blocks([Line|Rest], Before, [block(Info, Before, Body)|Blocks]) :-
    fence(Line, Fence, Info),
    !,
    body(Rest, Fence, Body, Rest1),
    blocks(Rest1, "", Blocks).
blocks([Line|Rest], Before0, Blocks) :-
    (   normalize_space(string(""), Line)
    ->  Before = Before0
    ;   Before = Line
    ),
    blocks(Rest, Before, Blocks).

fence(Line, Fence, Info) :-
    member(Fence, ["```", "~~~"]),
    string_concat(Fence, Info0, Line),
    normalize_space(string(Info), Info0),
    \+ sub_string(Info, _, _, _, " "),
    \+ sub_string(Info, _, _, _, "`"),
    !.

body([], _, [], []).
body([Line|Rest], Fence, [], Rest) :-
    normalize_space(string(Fence), Line),
    !.
body([Line|Rest0], Fence, [Line|Body], Rest) :-
    body(Rest0, Fence, Body, Rest).

classify(block(Info, Before, Body), Items0, Items) :-
    (   memberchk(Info, ["", "prolog", "wrong"])
    ->  (   member(L, Body), string_concat("?-", _, L)
        ->  parse_queries(Body, Queries),
            Items = [queries(Queries)|Items0]
        ;   atomic_list_concat(Body, '\n', Program0),
            atom_string(Program0, Program),
            Items = [program(Program)|Items0]
        )
    ;   Info == "text",
        data_file_name(Before, File)
    ->  atomic_list_concat(Body, '\n', Content0),
        string_concat(Content0, "\n", Content),
        Items = [file(File, Content)|Items0]
    ;   Items = Items0
    ).

%!  data_file_name(+Line, -File) is semidet.
%
%   True when Line ends in a colon and its last `quoted` word names a
%   relative file below the session directory.

data_file_name(Line, File) :-
    normalize_space(string(L), Line),
    string_concat(_, ":", L),
    split_string(L, "`", "", Parts),    % quoted parts have odd index
    length(Parts, N),
    N >= 3,
    N mod 2 =:= 1,                      % balanced backquotes
    Index is N - 2,
    nth0(Index, Parts, File0),
    File0 \== "",
    \+ sub_string(File0, _, _, _, " "),
    \+ is_absolute_file_name(File0),
    split_string(File0, "/", "", Segments),
    \+ memberchk("..", Segments),
    atom_string(File, File0).

%!  parse_queries(+Lines, -Queries) is det.

parse_queries([], []).
parse_queries([Line|Rest0], [query(Query, Answer, Check)|Queries]) :-
    string_concat("?-", Q0, Line),
    !,
    query_lines(Q0, Rest0, QLines0, Rest1),
    maplist(strip, QLines0, QLines),    % keep spaces inside the query
    atomic_list_concat(QLines, ' ', Q1),
    atom_string(Q1, Q2),
    (   string_concat(Q3, "% unchecked", Q2)
    ->  strip(Q3, Query),
        Check = false
    ;   Query = Q2,
        Check = true
    ),
    answer_lines(Rest1, Answer, Rest),
    parse_queries(Rest, Queries).
parse_queries([_|Rest], Queries) :-
    parse_queries(Rest, Queries).

strip(String, Stripped) :-
    split_string(String, "", " \t", [Stripped]).

query_lines(Line, Rest, [Line], Rest) :-
    query_end(Line),
    !.
query_lines(Line, [Next|Rest0], [Line|Lines], Rest) :-
    !,
    query_lines(Next, Rest0, Lines, Rest).
query_lines(Line, [], [Line], []).

query_end(Line) :-
    split_string(Line, "", " \t", [L0]),
    (   sub_string(L0, B, _, _, "%")    % strip a trailing comment
    ->  sub_string(L0, 0, B, _, L1),
        split_string(L1, "", " \t", [L])
    ;   L = L0
    ),
    string_concat(_, ".", L).

answer_lines([], [], []).
answer_lines([Line|Rest], [], [Line|Rest]) :-
    string_concat("?-", _, Line),
    !.
answer_lines([Line|Rest0], [Line|Answer], Rest) :-
    answer_lines(Rest0, Answer, Rest).
