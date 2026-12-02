import gleam/dynamic.{type Dynamic}
import gleam/erlang/atom.{type Atom}
import gleam/list
import glog

const valid_config =
  "[{kernel, [
  {logger_level, info},
  {logger, [
    {handler, default, logger_std_h, #{}},
    {handler, glog_test_extra, logger_std_h, #{level => none}}
  ]}
]},
{some_other_app, [{ignored, true}]}].
"

pub fn load_config_file_applies_logger_settings_test() {
  let path = write_config("valid", valid_config)

  assert glog.load_config_file(path) == Ok(Nil)
  assert primary_level() == atom.create("info")
  assert has_handler("glog_test_extra")

  reset()
}

// Settings the file leaves out take OTP's defaults, not the previous values.
pub fn load_config_file_resets_settings_left_out_test() {
  let config =
    "[{kernel, [
      {logger_level, debug},
      {logger, [{handler, glog_test_extra, logger_std_h, #{level => none}}]}
    ]}].\n"
  let assert Ok(Nil) = glog.load_config_file(write_config("debug", config))

  assert glog.load_config_file(write_config("empty", "[].\n")) == Ok(Nil)
  assert primary_level() != atom.create("debug")
  assert !has_handler("glog_test_extra")
  assert has_handler("default")
}

pub fn load_config_file_missing_file_test() {
  let assert Error(_) = glog.load_config_file("build/glog_no_such.config")
  assert has_handler("default")
}

pub fn load_config_file_syntax_error_test() {
  let path = write_config("syntax", "this is not erlang\n")

  let assert Error(_) = glog.load_config_file(path)
  assert has_handler("default")
}

pub fn load_config_file_not_an_app_list_test() {
  let assert Error(_) =
    glog.load_config_file(write_config("not_list", "{kernel, []}.\n"))
  let assert Error(_) =
    glog.load_config_file(write_config("two_terms", "[].\n[].\n"))
  assert has_handler("default")
}

// A rejected config must leave the previous one in place, not logger's
// bootstrap handler.
pub fn load_config_file_rejected_keeps_previous_config_test() {
  let assert Ok(Nil) =
    glog.load_config_file(write_config("valid", valid_config))
  let bad_handler =
    "[{kernel, [{logger, [{handler, default, glog_no_such_module, #{}}]}]}].\n"

  let assert Error(_) =
    glog.load_config_file(write_config("bad_handler", bad_handler))
  assert primary_level() == atom.create("info")
  assert has_handler("default")
  assert has_handler("glog_test_extra")

  reset()
}

fn reset() -> Nil {
  let assert Ok(Nil) = glog.load_config_file(write_config("empty", "[].\n"))
  Nil
}

fn write_config(name: String, content: String) -> String {
  let path = "build/glog_test_" <> name <> ".config"
  let assert True = write_file(path, content) == atom.create("ok")
  path
}

fn has_handler(id: String) -> Bool {
  list.contains(get_handler_ids(), atom.create(id))
}

fn primary_level() -> Atom {
  map_get(atom.create("level"), get_primary_config())
}

@external(erlang, "file", "write_file")
fn write_file(path: String, content: String) -> Atom

@external(erlang, "logger", "get_handler_ids")
fn get_handler_ids() -> List(Atom)

@external(erlang, "logger", "get_primary_config")
fn get_primary_config() -> Dynamic

@external(erlang, "maps", "get")
fn map_get(key: Atom, map: Dynamic) -> Atom
