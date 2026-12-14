<!-- unapproved -->
# Building request URLs from a base URL

Web service clients often keep one base URL and add an endpoint and
query parameters to it for each request.  A relative path is resolved
against the path of the base URL.  Parameter values are encoded as
needed.

```
api_url(Endpoint, Params, URL) :-
    uri_edit([path(Endpoint), search(Params)],
             'https://api.example.com/v2/', URL).
```

```
?- api_url('users/42', [fields=name, limit=10], URL).
URL = 'https://api.example.com/v2/users/42?fields=name&limit=10'.
?- api_url(search, [q='hello world & more'], URL).
URL = 'https://api.example.com/v2/search?q=hello%20world%20%26%20more'.
?- api_url('/status', [], URL).
URL = 'https://api.example.com/status'.
```

The trailing `/` of the base URL matters.  Relative paths resolve as
they do in a browser, so without the slash the last segment is
replaced:

```
?- uri_edit(path(users), 'https://api.example.com/v2', URL).
URL = 'https://api.example.com/users'.
```
