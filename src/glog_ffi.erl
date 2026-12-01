-module(glog_ffi).

-export([
    to_dynamic/1,
    log/2,
    format/2,
    format_report/2,
    set_primary_config/2,
    set_handler_config/3
]).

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
