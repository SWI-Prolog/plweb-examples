<!-- unapproved -->
# Read a JSON file, change it and write it back

JSON objects are read as dicts.  Open the file explicitly as UTF-8,
the encoding JSON uses, and close it with setup_call_cleanup/3, also
if reading raises an error.

Given `server.json`:

```text
{ "host": "localhost",
  "port": 8080,
  "debug": false,
  "log": { "file": "server.log", "level": "info" },
  "users": [ "alice", "bob" ]
}
```

```prolog
:- use_module(library(json)).

json_file_dict(File, Dict) :-
    setup_call_cleanup(
        open(File, read, In, [encoding(utf8)]),
        json_read_dict(In, Dict),
        close(In)).

dict_json_file(Dict, File) :-
    setup_call_cleanup(
        open(File, write, Out, [encoding(utf8)]),
        ( json_write_dict(Out, Dict), nl(Out) ),
        close(Out)).
```

Strings are read as Prolog strings and `true`, `false` and `null` as
atoms.  Keys become atoms, so the values can be accessed with
functional notation on dicts:

```prolog
?- json_file_dict('server.json', Config),
   Port = Config.port,
   Level = Config.log.level.
Config = #{debug:false, host:"localhost",
           log: #{file:"server.log", level:"info"},
           port:8080, users:["alice", "bob"]},
Port = 8080,
Level = "info".
```

To change the file, compute a new dict with `put/2`, which also
accepts a path into nested objects, and write it back:

```prolog
?- json_file_dict('server.json', Config0),
   Config = Config0.put(#{port:8081, debug:true})
                   .put(log/level, "debug"),
   dict_json_file(Config, 'server.json').
Config0 = #{debug:false, host:"localhost",
            log: #{file:"server.log", level:"info"},
            port:8080, users:["alice", "bob"]},
Config = #{debug:true, host:"localhost",
           log: #{file:"server.log", level:"debug"},
           port:8081, users:["alice", "bob"]}.

?- json_file_dict('server.json', Config),
   Level = Config.log.level.
Config = #{debug:true, host:"localhost",
           log: #{file:"server.log", level:"debug"},
           port:8081, users:["alice", "bob"]},
Level = "debug".
```
