import gleam/dict.{type Dict}
import gleam/dynamic.{type Dynamic}
import gleam/erlang/atom.{type Atom}
import gleam/erlang/process
import gleam/int
import gleam/list
import glog
import glog/level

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

// Runtime changes are part of the previous config too: a rebuild from the
// kernel env alone would drop them.
pub fn load_config_file_rejected_keeps_runtime_changes_test() {
  let assert Ok(Nil) = glog.set_default_config()
  let assert Ok(Nil) = glog.set_primary_log_level(level.Level(level.Debug))
  let assert True =
    add_handler(
      atom.create("glog_test_runtime"),
      atom.create("logger_std_h"),
      dict.from_list([
        #(atom.create("level"), atom.to_dynamic(atom.create("none"))),
      ]),
    )
    == atom.create("ok")
  let bad_handler =
    "[{kernel, [{logger, [{handler, default, glog_no_such_module, #{}}]}]}].\n"

  let assert Error(_) =
    glog.load_config_file(write_config("bad_handler", bad_handler))
  assert primary_level() == atom.create("debug")
  assert has_handler("glog_test_runtime")
  assert default_handler_single_line()

  reset()
}

pub fn load_config_file_concurrent_loads_test() {
  let subject = process.new_subject()
  let configs = ["[].\n", valid_config, "[].\n", valid_config]

  list.index_map(configs, fn(config, i) {
    let path = write_config("concurrent_" <> int.to_string(i), config)
    process.spawn(fn() { process.send(subject, glog.load_config_file(path)) })
  })
  let results =
    list.map(configs, fn(_) {
      let assert Ok(result) = process.receive(subject, 5000)
      result
    })

  assert list.all(results, fn(result) { result == Ok(Nil) })
  assert has_handler("default")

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

@external(erlang, "glog_config_file_test_ffi", "default_handler_single_line")
fn default_handler_single_line() -> Bool

@external(erlang, "logger", "add_handler")
fn add_handler(id: Atom, module: Atom, config: Dict(Atom, Dynamic)) -> Atom

@external(erlang, "file", "write_file")
fn write_file(path: String, content: String) -> Atom

@external(erlang, "logger", "get_handler_ids")
fn get_handler_ids() -> List(Atom)

@external(erlang, "logger", "get_primary_config")
fn get_primary_config() -> Dynamic

@external(erlang, "maps", "get")
fn map_get(key: Atom, map: Dynamic) -> Atom
