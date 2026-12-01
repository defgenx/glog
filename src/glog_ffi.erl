-module(glog_ffi).

-export([
    to_dynamic/1,
    log/2,
    format/2,
    set_primary_config/2,
    set_handler_config/3
]).

to_dynamic(Value) ->
    Value.

log(Level, Report) ->
    logger:log(Level, Report),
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

set_primary_config(Key, Value) ->
    to_result(logger:set_primary_config(Key, Value)).

set_handler_config(HandlerId, Key, Value) ->
    to_result(logger:set_handler_config(HandlerId, Key, Value)).

to_result(ok) -> {ok, nil};
to_result({error, Reason}) -> {error, Reason}.
