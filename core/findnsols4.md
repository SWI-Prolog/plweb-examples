<!-- unapproved -->
# Solutions in batches with findnsols/4

findnsols/4 is findall/3 for at most N solutions.  On backtracking
it returns the next batch, continuing where it left off, so the goal
is never started again.

```
% product(Id, Name)
product(1, "chair").
product(2, "desk").
product(3, "lamp").
product(4, "shelf").
product(5, "stool").

store_products :-
    forall(findnsols(2, Id, product(Id, _), Ids),
           format("Storing ~w~n", [Ids])).
```

```
?- findnsols(2, Name, product(_, Name), Names).
Names = ["chair", "desk"] ;
Names = ["lamp", "shelf"] ;
Names = ["stool"].
```

store_products/0 processes the products in batches, as you would
for a bulk insert into a database:

```
?- store_products.
Storing [1,2]
Storing [3,4]
Storing [5]
true.
```

For only the first batch, for example to limit the size of a
response, wrap the call in once/1.  Otherwise findnsols/4 leaves a
choice point for the next batch:

```
?- once(findnsols(3, Name, product(_, Name), Names)).
Names = ["chair", "desk", "lamp"].
```

## One page per request: findnsols/4 in an engine

If the pages are requested one at a time, for example by a web
client, you cannot backtrack between requests.  Run findnsols/4 in
an engine instead, keep the engine, for example in the HTTP session,
and ask it for the next page using engine_next/2:

```
?- engine_create(P, findnsols(2, N, product(_, N), P), _E),
   engine_next(_E, Page1),
   engine_next(_E, Page2),
   engine_destroy(_E).
Page1 = ["chair", "desk"],
Page2 = ["lamp", "shelf"].
```
