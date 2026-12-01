import gleam/dynamic.{type Dynamic}
import gleam/erlang/atom
import glog/level

// The Erlang logger only understands these atoms.
pub fn level_atoms_test() {
  assert to_dynamic(level.Emergency) == atom_named("emergency")
  assert to_dynamic(level.Alert) == atom_named("alert")
  assert to_dynamic(level.Critical) == atom_named("critical")
  assert to_dynamic(level.Error) == atom_named("error")
  assert to_dynamic(level.Warning) == atom_named("warning")
  assert to_dynamic(level.Notice) == atom_named("notice")
  assert to_dynamic(level.Info) == atom_named("info")
  assert to_dynamic(level.Debug) == atom_named("debug")
  assert to_dynamic(level.All) == atom_named("all")
  assert to_dynamic(level.None) == atom_named("none")
}

fn atom_named(name: String) -> Dynamic {
  atom.to_dynamic(atom.create(name))
}

@external(erlang, "glog_ffi", "to_dynamic")
fn to_dynamic(a: a) -> Dynamic
