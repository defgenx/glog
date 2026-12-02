-module(glog_config_file_test_ffi).

-export([default_handler_single_line/0]).

default_handler_single_line() ->
    {ok, #{formatter := {_, Config}}} = logger:get_handler_config(default),
    maps:get(single_line, Config, false).
