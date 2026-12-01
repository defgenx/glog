import gleam/dynamic
import gleam/erlang/atom
import gleam/option.{None, Some}
import gleeunit
import glog
import glog/arg
import glog/field
import glog/level

pub fn main() {
  gleeunit.main()
}

pub fn has_field_test() {
  assert !glog.has_field(glog.new(), "foo")
}

pub fn get_field_test() {
  assert glog.get_field(glog.new(), "foo") == Error(Nil)

  assert glog.new()
    |> glog.add("foo", "bar")
    |> glog.get_field("foo")
    == Ok(field.new("foo", "bar"))
}

pub fn lookup_does_not_create_atoms_test() {
  let key = "glog_test_key_that_is_never_added"

  assert !glog.has_field(glog.new(), key)
  assert glog.get_field(glog.new(), key) == Error(Nil)
  assert atom.get(key) == Error(Nil)
}

pub fn new_with_test() {
  assert glog.new_with(None) == glog.new()

  assert glog.new_with(Some([field.new("foo", "bar")]))
    |> glog.has_field("foo")
}

pub fn add_test() {
  assert glog.new()
    |> glog.add("foo", "bar")
    |> glog.has_field("foo")
}

pub fn add_overrides_existing_key_test() {
  assert glog.new()
    |> glog.add("foo", "bar")
    |> glog.add("foo", 42)
    |> glog.get_field("foo")
    == Ok(field.new("foo", 42))
}

pub fn add_field_test() {
  assert glog.new()
    |> glog.add_field(field.new("foo", "bar"))
    |> glog.has_field("foo")
}

pub fn add_fields_test() {
  assert glog.new()
    |> glog.add_fields([field.new("foo", "bar"), field.new("woo", "zoo")])
    |> glog.has_field("woo")
}

pub fn add_error_test() {
  assert glog.new()
    |> glog.add_error("foo")
    |> glog.get_field("error")
    == Ok(field.Field("error", dynamic.string("foo")))
}

pub fn add_result_test() {
  assert glog.new()
    |> glog.add_result("foo", Ok("foo"))
    |> glog.has_field("foo")

  let logger =
    glog.new()
    |> glog.add_result("foo", Error("foo"))

  assert glog.has_field(logger, "error")
  assert !glog.has_field(logger, "foo")
}

pub fn add_option_test() {
  assert glog.new()
    |> glog.add_option("foo", Some("foo"))
    |> glog.has_field("foo")

  assert !{
    glog.new()
    |> glog.add_option("foo", None)
    |> glog.has_field("foo")
  }
}

pub fn add_and_add_field_equality_test() {
  assert glog.new() |> glog.add_field(field.new("foo", "bar"))
    == glog.new() |> glog.add("foo", "bar")
}

pub fn add_fields_and_add_field_equality_test() {
  assert glog.new() |> glog.add_fields([field.new("foo", "bar")])
    == glog.new() |> glog.add_field(field.new("foo", "bar"))
}

pub fn log_returns_logger_without_msg_test() {
  let logger =
    glog.new()
    |> glog.add("foo", "bar")

  assert glog.debug(logger, "hello") == logger
  assert !glog.has_field(glog.debug(logger, "hello"), "msg")
}

pub fn logf_with_bad_template_does_not_crash_test() {
  assert glog.debugf(glog.new(), "~s and ~s", [arg.new("one")]) == glog.new()
}

pub fn set_primary_log_level_test() {
  let previous = primary_level()

  assert glog.set_primary_log_level(level.Level(level.Info)) == Ok(Nil)
  assert primary_level() == atom.create("info")
  assert glog.set_primary_log_level(level.All) == Ok(Nil)
  assert primary_level() == atom.create("all")
  assert glog.set_primary_log_level(level.None) == Ok(Nil)
  assert primary_level() == atom.create("none")

  set_primary_level(previous)
}

pub fn set_handler_log_level_test() {
  assert glog.set_handler_log_level("default", level.Level(level.Debug))
    == Ok(Nil)
}

pub fn set_handler_log_level_unknown_handler_test() {
  let assert Error(_) =
    glog.set_handler_log_level("glog_unknown_handler", level.All)
}

pub fn set_default_config_test() {
  assert glog.set_default_config() == Ok(Nil)
}

fn primary_level() -> atom.Atom {
  map_get(atom.create("level"), get_primary_config())
}

@external(erlang, "logger", "get_primary_config")
fn get_primary_config() -> dynamic.Dynamic

@external(erlang, "maps", "get")
fn map_get(key: atom.Atom, map: dynamic.Dynamic) -> atom.Atom

@external(erlang, "logger", "set_primary_config")
fn do_set_primary_level(key: atom.Atom, value: atom.Atom) -> atom.Atom

fn set_primary_level(value: atom.Atom) -> Nil {
  do_set_primary_level(atom.create("level"), value)
  Nil
}
