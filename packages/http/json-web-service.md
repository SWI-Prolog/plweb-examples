<!-- unapproved -->
# A JSON web service

A web service is built from several libraries:
library(http/http_server) runs the server and dispatches requests to
handlers, library(http/http_parameters) parses the query string and
library(http/http_json) reads and writes JSON.  The service below
lists books and accepts new ones.

```prolog
:- use_module(library(http/http_server)).
:- use_module(library(http/http_parameters)).
:- use_module(library(http/http_json)).

:- http_handler(root(api/books), books,
                [methods([get, post])]).

:- dynamic book/2.

book("The Art of Prolog", 1986).
book("The Craft of Prolog", 1990).

books(Request) :-
    memberchk(method(Method), Request),
    books(Method, Request).

books(get, Request) :-
    http_parameters(Request,
                    [ after(After, [integer, default(0)])
                    ]),
    findall(#{title:Title, year:Year},
            ( book(Title, Year), Year > After ),
            Books),
    reply_json_dict(Books).
books(post, Request) :-
    http_read_json_dict(Request, Book),
    (   _{title:Title, year:Year} :< Book,
        string(Title),
        integer(Year)
    ->  assertz(book(Title, Year)),
        reply_json_dict(Book, [status(201)])
    ;   reply_json_dict(#{error:"title and year required"},
                        [status(400)])
    ).
```

To try the service, we use a client based on http_open/3 that
returns the HTTP status and the JSON reply:

```prolog
:- use_module(library(http/http_open)).
:- use_module(library(json)).

api(Path, Options, Status, Reply) :-
    http_server_property(Port, goal(_)),
    format(atom(URL), "http://localhost:~w~w", [Port, Path]),
    setup_call_cleanup(
        http_open(URL, In,
                  [ status_code(Status),
                    request_header('Accept'='application/json')
                  | Options
                  ]),
        json_read_dict(In, Reply),
        close(In)).
```

Start the server on a free port of the local machine:

```prolog
?- http_server([port(localhost:_)]).   % unchecked
```

```prolog
?- api('/api/books?after=1987', [], Status, Reply).
Status = 200,
Reply = [#{title:"The Craft of Prolog", year:1990}].

?- api('/api/books',
       [post(json(#{title:"Clause and Effect", year:1997}))],
       Status, Reply).
Status = 201,
Reply = #{title:"Clause and Effect", year:1997}.

?- api('/api/books', [post(json(#{title:"Prolog"}))],
       Status, Reply).
Status = 400,
Reply = #{error:"title and year required"}.
```

The server checks the parameters and the method.  If the client
accepts JSON, as ours does, the errors are JSON too:

```prolog
?- api('/api/books?after=soon', [], Status, Reply).
Status = 400,
Reply = #{code:400, message:"Parameter \"after\" must be of type integer.  Found \"soon\"."}.

?- api('/api/books', [method(delete)], Status, Reply).
Status = 405,
Reply = #{code:405, location:"/api/books",
          message:"Method not allowed: DELETE",
          method:"DELETE"}.
```
