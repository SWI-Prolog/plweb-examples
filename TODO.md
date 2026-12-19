# Examples wanted

Libraries that provide functionality to applications and have few or no
examples yet.  Contributions are welcome: pick an item, write the
example following the style guide in [README.md](README.md) and open a
pull request.  Tick the item off when the example is merged.

The numbers in parentheses count the files of a corpus of Prolog code
that use the library's predicates (see `tools/targets.pl`).  They are
a rough measure of how much people need the library.

The list is ordered by priority, judged by three questions:

  - How many people need it?  Tasks every application meets (JSON,
    HTTP, files, processes) come before specialised ones.
  - Does an example help people find the library?  People search for
    "regular expression" or "read a file line by line", not for
    library(pcre) or library(readutil).
  - Does an example help people use it?  Libraries with many options
    or that only work in combination with others (an HTTP JSON API
    needs four) are hard to learn from the reference documentation
    alone.

Many examples can be _task oriented_ (in `usage/`): "Read a JSON file"
shows a few predicates of several libraries working together.  Such
examples are often more useful than one example per predicate.

## Examples that need a server or the network

The checker runs each example in a fresh toplevel without network
access to other machines.  An example that needs a server can often
start one in the session itself, e.g., an HTTP server on a free port
(`http_server(http_dispatch, [port(Port)])`, marked `% unchecked`
as the port differs between runs), and refer to it in later queries
as `$Port`.  Otherwise, mark queries that need an external service
with `% unchecked`.

## Priority 1: everyday tasks

Tasks many applications need, where an example makes the difference
between finding and using the library or giving up.  Roughly in order.

  - [x] library(json) (288): json_read_dict/2,3, atom_json_dict/3,
        json_write_dict/2,3, the `value_string_as` and `tag` options,
        converting between JSON and Prolog terms.  Task: read a JSON
        file, change it, write it back.  _Why:_ JSON is the first
        format most applications meet, and the choice between dicts
        and the classic term representation confuses newcomers.
  - [x] library(http/http_open) (105): GET with headers and status,
        POST of JSON or a form, `status_code(Code)`, following
        redirects, reading JSON with library(http/http_json).  Can be
        checked against a server started in the same session.
        _Why:_ calling a web API is a common need, and http_open/3
        has many options spread over several libraries.
  - [x] A JSON web service: library(http/http_dispatch) (552),
        library(http/http_parameters) (237) and
        library(http/http_json) (265): http_handler/3 with `prefix`
        and `method`, http_parameters/2,3 with types and defaults,
        http_read_json_dict/2, reply_json_dict/1,2, error replies.
        _Why:_ Prolog as a service is a key use case, and no single
        library documents how the pieces fit together.
  - [x] library(sgml) (314) with library(xpath) (40): load_html/3 and
        load_xml/3 from a file, string or stream, the `space` and
        `dialect` options, and extracting data with xpath/3:
        elements, attributes, text, positions and conditions.  Task:
        scrape a table from an HTML page.  _Why:_ the xpath/3 syntax
        is hard to guess from its documentation.
  - [ ] library(process) (349): process_create/3 capturing output and
        exit status, feeding input, process_wait/2, process_kill/1,
        environment.  Task: run a command and read its output.
        _Why:_ commonly needed, and easy to get wrong (pipes that are
        never closed, deadlocks on large output).
  - [ ] library(readutil) (556) and library(filesex) (490): reading a
        file line by line with read_line_to_string/2, reading a whole
        file, read_file_to_terms/3, directory_file_path/3,
        make_directory_path/1, directory_member/3 (recursive walks
        with a file type filter), copy_file/2, relative_file_name/3.
        _Why:_ basic tasks people search for in words, not by
        library name.
  - [ ] library(pcre) (90): re_match/2, re_matchsub/3,4 with named
        groups, re_replace/4, re_split/3, re_foldl/6, compile options.
        _Why:_ people coming from other languages look for regular
        expressions first.
  - [ ] library(csv) (120): the write side (csv_write_file/3,
        csv_write_stream/3), csv_read_file_row/3 for large files and
        the options (separator, `functor`, `match_arity`, `convert`).
        _Why:_ the format of most data sets.
  - [ ] library(plunit) (4200): test units, options (`true(X == Y)`,
        `throws`, `fail`, `forall`), setup and cleanup, running tests.
        _Why:_ by far the most used library without examples.
  - [ ] library(main) (268): scripts with argv_options/3, typed
        options and argv_usage/1.  _Why:_ every script needs it and
        the typed options are little known.
  - [ ] library(error) (2394) and library(option) (1835): must_be/2
        types, raising the standard errors from your own predicates,
        option/2,3 with defaults, select_option/3,4,
        merge_options/3.  _Why:_ how to write a robust predicate
        with options, the style of the libraries themselves.
  - [ ] library(janus) (388): py_call/2,3 with modules, objects and
        keyword arguments, iterating with py_iter/2, data conversion.
        _Why:_ access to the Python ecosystem draws many new users.
  - [ ] library(semweb/rdf11) (1053): rdf_assert/3,4, rdf/3,4,
        rdf_has/3, literals with types and languages (`^^`, `@`),
        prefixes, graphs.  Task: load Turtle and query it.  Use
        rdf11, not the older library(semweb/rdf_db) it replaces.
        _Why:_ one of SWI-Prolog's strengths, and the old and new API
        are easily confused.
  - [ ] Hashes and identifiers: library(crypto) (95), library(sha)
        (39), library(uuid) (76), library(base64) (94):
        crypto_data_hash/3 (SHA-256, HMAC), hashing a file, random
        bytes, uuid/1,2, base64/2 and base64url/2.  _Why:_ small
        tasks that are hard to find in the crypto documentation.
  - [ ] library(time) (311): call_with_time_limit/2,3, alarm/3,4.
        _Why:_ simple and often needed, but few know it exists.
  - [ ] library(strings) (974): interpolate_string/4, dedent_lines/3,
        indent_lines/3 and the string quasi quotation.  _Why:_
        recent and little known.

## Priority 2: common tasks

  - [ ] library(http/html_write) (1312): html//1, reply_html_page/2,3,
        html_post//2, html_meta/1, writing reusable page components.
  - [ ] library(http/html_head) (113): html_resource/2 and
        html_requires//1 for CSS and JavaScript.
  - [ ] library(http/http_session) (334): session data, login state,
        http_session_assert/1, http_session_data/1.
  - [ ] library(http/websocket) (71): http_upgrade_to_websocket/3,
        ws_send/2, ws_receive/2,3, a client with http_open_websocket/3.
        Task: an echo or chat server.
  - [ ] library(persistency) (50): persistent/1, db_attach/2,
        db_sync/1, storing facts across sessions.
  - [ ] library(settings) (530): declaring settings, set_setting/2,
        load_settings/1, save_settings/0.
  - [ ] library(yaml) (11): yaml_read/2 and yaml_write/2,3, e.g., a
        configuration file.
  - [ ] library(json_schema) (19): json_validate/3, compiling a schema
        once with json_compile_schema/3 and checking with json_check/3.
  - [ ] library(odbc) (118): odbc_connect/3, odbc_query/3,4, prepared
        statements, transactions (`% unchecked`).
  - [ ] library(redis) (269): redis/2,3, keys, hashes, pub/sub, and
        library(redis_streams) (30) for message queues
        (`% unchecked` or a local Redis).
  - [ ] library(socket) (656): a TCP client and server with
        tcp_connect/3 and tcp_bind/2, tcp_accept/3, reading lines,
        a thread per connection.  Task: a line-based echo server.
  - [ ] library(ssl) (61): an HTTPS server, a TLS client with
        certificate verification, ssl_context/3 options.
  - [ ] library(dcg/basics) (5140): the missing number and text
        non-terminals (float//1, digits//1, xinteger//1,
        nonblanks//1, ...).  Task: parse a log file.
  - [ ] library(dcg/high_order) (432): sequence//2,3,5 and
        optional//2 for lists with separators.
  - [ ] library(debug) (2742): debug/3 topics, assertion/1.
  - [ ] library(thread) (145): concurrent/3, first_solution/3,
        call_in_thread/2 (concurrent_maplist and concurrent_forall
        have examples).
  - [ ] library(thread_pool) (38): thread_pool_create/3,
        thread_create_in_pool/4.
  - [ ] library(random) (701): random/1, random_between/3,
        random_member/2, random_permutation/2, seeding for
        reproducible results.
  - [ ] library(ugraphs) (198): building graphs, top_sort/2,
        reachable/3, transitive_closure/2.
  - [ ] library(heaps) (57): a priority queue, e.g., for Dijkstra.
  - [ ] library(rbtrees) (246), library(assoc) (669),
        library(ordsets) (962), library(pairs) (423): the predicates
        without examples (rb_lookup/3, list_to_assoc/2,
        ord_union/3 variants, group_pairs_by_key/2, ...).
  - [ ] library(nb_set) (40): collecting distinct values in a
        failure driven loop.
  - [ ] library(archive) (60) and library(zlib) (53): listing and
        extracting archives, reading an entry as a stream,
        archive_extract/3, gzopen/3.
  - [ ] library(unicode) (36): normalization (unicode_nfc/2, ...),
        unicode_property/2, graphemes.
  - [ ] library(pengines) (188): pengine_rpc/3 to a SWISH or other
        pengine server, a pengine application.
  - [ ] library(sandbox) (26): safe_goal/1 to check user supplied
        goals.
  - [ ] library(listing) (1491), library(pprint) (71) and
        library(ansi_term) (189): portray_clause/1,2, print_term/2
        options, ansi_format/3 and hyperlinks.
  - [ ] library(prolog_stack) (96): backtraces in error messages.
  - [ ] library(prolog_wrap) (48): wrap_predicate/4 for tracing or
        caching calls.
  - [ ] library(lazy_lists) (56): lazy_list/2 over a stream,
        lazy_findall/3.
  - [ ] library(json_rpc_client), library(json_rpc_server) (24): a
        JSON-RPC server and a client talking to it over a pipe or
        socket.

## Priority 3: specialised

Useful to fewer people, or already easy to use from the reference
documentation.

  - [ ] library(sgml_write) (84): xml_write/3 and html_write/3,
        including namespaces.
  - [ ] library(semweb/turtle) (28): rdf_load/2 of Turtle,
        rdf_save_turtle/2.
  - [ ] library(semweb/sparql_client) (10): sparql_query/3 against
        a public endpoint (`% unchecked`).
  - [ ] library(protobufs) (23): protobuf_message/2,3, reading and
        writing messages.
  - [ ] library(c14n2) (8): canonical XML.
  - [ ] library(http/http_client) (80): http_get/3, http_post/4 and
        http_read_data/3 with the JSON and form converters (new code
        should use http_open/3).
  - [ ] library(http/js_write) (124): js_script//1 and the javascript
        quasi quotation.
  - [ ] library(http/hub) (52): broadcasting over many websockets.
  - [ ] library(http/sse) (20): server-sent events.
  - [ ] library(http/http_cors) (24): enabling CORS for an API.
  - [ ] library(http/http_authenticate) (18): basic authentication with
        a password file.
  - [ ] library(http/http_unix_daemon) (13): running a server as a
        service, the command line options.
  - [ ] library(http/graphql) (11): querying a GraphQL service.
  - [ ] library(udp_broadcast) (17): more than the existing example:
        udp_peer_add/2 and message exchange.
  - [ ] library(stomp) (123): connecting to a message broker.
  - [ ] library(paxos) (50): replicated key-value storage.
  - [ ] library(mqi) (7): calling Prolog from another language.
  - [ ] library(bdb) (57): bdb_open/4, bdb_put/3, bdb_get/3,
        bdb_enum/3.
  - [ ] library(optparse) (52): the older alternative to
        library(main).
  - [ ] library(unix) (325): fork/1, exec/1, pipe/2, wait/2.
  - [ ] library(uid) (59): user_info/2, getuid/1.
  - [ ] library(zip) (30): resources in a saved state.
  - [ ] library(memfile) (435): memory files as temporary streams.
  - [ ] library(www_browser) (25): www_open_url/1 (`% unchecked`).
  - [ ] library(syslog) (4), library(rlimit) (7).
  - [ ] library(uniname) (4), library(unicode_security) (20):
        character names, confusable identifiers.
  - [ ] library(porter_stem) (19), library(snowball) (6),
        library(double_metaphone) (6), library(isub) (4): tokenizing,
        stemming, sounds-like matching and string similarity.  Task:
        fuzzy search over a list of names.
  - [ ] library(utf8) (21): utf8_codes//1.
  - [ ] library(quasi_quotations) (35): defining your own quasi
        quotation syntax.
  - [ ] library(md5) (8), library(hash_stream) (20), library(crypt)
        (6): MD5, hashing while reading or writing a stream, password
        hashes.
  - [ ] library(crypto) (95), the rest: symmetric encryption with
        crypto_data_encrypt/6 and crypto_data_decrypt/6, RSA and
        Ed25519 signatures.
  - [ ] library(jpl) (147): creating Java objects, calling methods.
  - [ ] library(graphviz) (8): computing a graph layout.
  - [ ] library(prolog_xref) (323), library(prolog_source) (129),
        library(prolog_colour) (51): analysing source code, e.g., to
        build tools.
  - [ ] library(prolog_coverage) (32): measuring test coverage.
  - [ ] library(prolog_pack) (150): installing and inspecting packs
        from a program.
