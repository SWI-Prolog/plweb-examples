<!-- unapproved -->
# Pages of results with offset/2 and limit/2

offset/2 skips the first solutions of a goal.  Together with limit/2
it returns one page of results, like `OFFSET` and `LIMIT` in SQL:

```
:- use_module(library(solution_sequences)).

% post(Date, Title)
post(date(2026,1,5),  "New year").
post(date(2026,2,1),  "Tabling").
post(date(2026,3,9),  "Dicts").
post(date(2026,4,2),  "Threads").
post(date(2026,5,7),  "Strings").

page(Page, Size, Title) :-
    Skip is (Page-1)*Size,
    limit(Size, offset(Skip, newest_first(Title))).

newest_first(Title) :-
    order_by([desc(Date)], post(Date, Title)).
```

```
?- findall(T, page(1, 2, T), Ts).
Ts = ["Strings", "Threads"].
?- findall(T, page(3, 2, T), Ts).
Ts = ["New year"].
?- findall(T, page(4, 2, T), Ts).
Ts = [].
```

Put limit/2 outside offset/2.  The other way around, limit/2 first
takes a page from the start, and offset/2 skips part of that:

```wrong
?- findall(X, offset(2, limit(3, member(X, [a,b,c,d,e]))), L).
L = [c].
```

```
?- findall(X, limit(3, offset(2, member(X, [a,b,c,d,e]))), L).
L = [c, d, e].
```

offset/2 still computes the solutions it skips.  Pages only make
sense if the goal returns its solutions in a fixed order, which
order_by/2 ensures.

## Pages without starting over: findnsols/4

page/3 runs the goal again for every page, and offset/2 computes all
skipped solutions again.  findnsols/4 returns the solutions in
chunks.  On backtracking it continues where it left off:

```
?- findnsols(2, T, newest_first(T), Page).
Page = ["Strings", "Threads"] ;
Page = ["Dicts", "Tabling"] ;
Page = ["New year"].
```

If the pages are requested one at a time, for example by a web
client, you cannot backtrack between requests.  Run findnsols/4 in
an engine instead, keep the engine, for example in the HTTP session,
and ask it for the next page using engine_next/2:

```
?- engine_create(P, findnsols(2, T, newest_first(T), P), _E),
   engine_next(_E, Page1),
   engine_next(_E, Page2),
   engine_destroy(_E).
Page1 = ["Strings", "Threads"],
Page2 = ["Dicts", "Tabling"].
```
