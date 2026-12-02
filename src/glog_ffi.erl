-module(glog_ffi).

-export([
    to_dynamic/1,
    log/2,
    format/2,
    format_report/2,
    set_primary_config/2,
    set_handler_config/3,
    load_config_file/1
]).

%% The kernel settings `logger:reconfigure/0` reads.
-define(LOGGER_KEYS, [logger, logger_level, logger_metadata, logger_sasl_compatible]).

to_dynamic(Value) ->
    Value.

%% A report_cb set in the handler's formatter config takes precedence over this one.
log(Level, Report) ->
    logger:log(Level, Report, #{report_cb => fun ?MODULE:format_report/2}),
    nil.

%% A bad template must not crash the caller: logger itself reports it instead.
format(Format, Args) ->
    try
        unicode:characters_to_binary(io_lib:format(Format, Args))
    catch
        error:_ ->
            unicode:characters_to_binary(
                io_lib:format("FORMAT ERROR: ~tp - ~tp", [Format, Args])
            )
    end.

format_report(Report, Config) when is_map(Report) ->
    {Message, Fields} =
        case maps:take(msg, Report) of
            {Msg, Rest} -> {[format_pair(msg, Msg, Config)], Rest};
            error -> {[], Report}
        end,
    Pairs = [format_pair(K, V, Config) || {K, V} <- lists:sort(maps:to_list(Fields))],
    lists:join($\n, Message ++ Pairs);
format_report(Report, Config) ->
    format_term(Report, Config).

format_pair(Key, Value, Config) ->
    [format_key(Key, Config), ": ", format_value(Value, Config)].

format_key(Key, _Config) when is_atom(Key) ->
    atom_to_binary(Key);
format_key(Key, Config) ->
    format_term(Key, Config).

format_value(Value, Config) when is_binary(Value) ->
    case unicode:characters_to_binary(Value) of
        Binary when is_binary(Binary) -> Binary;
        _ -> format_term(Value, Config)
    end;
format_value(Value, Config) ->
    format_term(Value, Config).

format_term(Term, Config) ->
    Options =
        case maps:get(chars_limit, Config, unlimited) of
            unlimited -> [];
            Limit -> [{chars_limit, Limit}]
        end,
    P =
        case maps:get(single_line, Config, false) of
            true -> "~0tP";
            false -> "~tP"
        end,
    Depth =
        case maps:get(depth, Config, unlimited) of
            unlimited -> -1;
            D -> D
        end,
    io_lib:format(P, [Term, Depth], Options).

set_primary_config(Key, Value) ->
    to_result(logger:set_primary_config(Key, Value)).

set_handler_config(HandlerId, Key, Value) ->
    to_result(logger:set_handler_config(HandlerId, Key, Value)).

to_result(ok) -> {ok, nil};
to_result({error, Reason}) -> {error, Reason}.

%% Serialised: concurrent loads would interleave their kernel env writes.
load_config_file(Path) ->
    global:trans({?MODULE, self()}, fun() -> do_load_config_file(Path) end, [node()]).

do_load_config_file(Path) ->
    case file:consult(Path) of
        {ok, [Config]} ->
            case kernel_logger_env(Config) of
                {ok, Env} -> reconfigure(Env);
                {error, _} = Error -> Error
            end;
        {ok, _} ->
            {error, {invalid_config, expected_one_list}};
        {error, _} = Error ->
            Error
    end.

kernel_logger_env(Config) when is_list(Config) ->
    case lists:all(fun is_app_env/1, Config) of
        true ->
            Kernel = proplists:get_value(kernel, Config, []),
            {ok, [{K, V} || {K, V} <- Kernel, lists:member(K, ?LOGGER_KEYS)]};
        false ->
            {error, {invalid_config, expected_app_env_list}}
    end;
kernel_logger_env(_) ->
    {error, {invalid_config, expected_app_env_list}}.

is_app_env({App, Env}) -> is_atom(App) andalso is_list(Env);
is_app_env(_) -> false.

%% A failed reconfigure leaves only logger's bootstrap handler, and rebuilding
%% from the kernel env would drop what was configured at runtime: put back
%% the running configuration itself.
reconfigure(Env) ->
    PreviousEnv = [{K, V} || K <- ?LOGGER_KEYS, {ok, V} <- [application:get_env(kernel, K)]],
    Running = logger:get_config(),
    set_logger_env(Env),
    case logger:reconfigure() of
        ok ->
            {ok, nil};
        {error, Reason} ->
            set_logger_env(PreviousEnv),
            restore(Running),
            {error, Reason}
    end.

restore(#{primary := Primary, proxy := Proxy, handlers := Handlers, module_levels := ModuleLevels}) ->
    [_ = logger:remove_handler(Id) || Id <- logger:get_handler_ids()],
    _ = logger:set_primary_config(Primary),
    _ = logger:set_proxy_config(Proxy),
    logger:unset_module_level(),
    [_ = logger:set_module_level(Module, Level) || {Module, Level} <- ModuleLevels],
    [_ = logger:add_handler(Id, Module, maps:without([id, module], Config))
     || #{id := Id, module := Module} = Config <- Handlers],
    ok.

set_logger_env(Env) ->
    [application:unset_env(kernel, K, [{persistent, true}]) || K <- ?LOGGER_KEYS],
    [application:set_env(kernel, K, V, [{persistent, true}]) || {K, V} <- Env],
    ok.
