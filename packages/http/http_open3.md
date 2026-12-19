<!-- unapproved -->
# Calling a JSON web API

http_open/3 opens a URL as a stream.  Reading the reply with
json_read_dict/2 gives a dict.  Close the stream with
setup_call_cleanup/3, also if reading the reply fails.

```prolog
:- use_module(library(http/http_open)).
:- use_module(library(http/http_json)).
:- use_module(library(json)).

get_json(URL, Reply) :-
    setup_call_cleanup(
        http_open(URL, In,
                  [ request_header('Accept'='application/json')
                  ]),
        json_read_dict(In, Reply),
        close(In)).
```

library(http/http_json) adds the `json(Data)` form to the `post`
option, which sends Data as a JSON document:

```prolog
post_json(URL, Data, Reply) :-
    setup_call_cleanup(
        http_open(URL, In, [post(json(Data))]),
        json_read_dict(In, Reply),
        close(In)).
```

By default, http_open/3 raises an exception if the server replies
with an error status.  Use the `status_code` option to handle the
status yourself:

```prolog
get_json(URL, Status, Reply) :-
    setup_call_cleanup(
        http_open(URL, In, [status_code(Status)]),
        (   Status == 200
        ->  json_read_dict(In, Reply)
        ;   Reply = null
        ),
        close(In)).
```

To try this without a service on the internet, we add a handler that
replies with the request method and data, and start a server on a
free port of the local machine:

```prolog
:- use_module(library(http/http_server)).

:- http_handler(root(echo), echo, []).

echo(Request) :-
    memberchk(method(Method), Request),
    (   Method == post
    ->  http_read_json_dict(Request, Data)
    ;   Data = null
    ),
    reply_json_dict(#{method:Method, data:Data}).
```

```prolog
?- http_server([port(localhost:Port)]).   % unchecked
?- format(atom(_URL), "http://localhost:~w/echo",
          [$Port]).                       % unchecked
```

```prolog
?- get_json($_URL, Reply).
Reply = #{data:null, method:"get"}.

?- post_json($_URL, #{name:"Ann", age:42}, Reply).
Reply = #{data: #{age:42, name:"Ann"}, method:"post"}.

?- atom_concat($_URL, "/nothere", _Missing),
   get_json(_Missing, Status, Reply).
Status = 404,
Reply = null.
```
