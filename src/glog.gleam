import gleam/dict.{type Dict}
import gleam/dynamic.{type Dynamic}
import gleam/erlang/atom.{type Atom}
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import glog/arg.{type Args}
import glog/field.{type Field, type Fields}
import glog/level.{
  type ConfigLevel, type Level, Alert, Critical, Debug, Emergency, Info, Notice,
  Warning,
}

/// A Gleam implementation of Erlang logger
/// Glog is the current "state" of the log to print
pub opaque type Glog {
  Glog(fields: Dict(Atom, Dynamic))
}

/// Initializes a new Glog representation
///
/// ### Usage
/// ```gleam
/// import glog.{type Glog}
///
/// let logger: Glog = glog.new()
/// ```
pub fn new() -> Glog {
  Glog(fields: dict.new())
}

/// Initializes a new Glog representation with fields
pub fn new_with(with: Option(Fields)) -> Glog {
  case with {
    Some(fields) ->
      new()
      |> add_fields(fields)
    None -> new()
  }
}

/// Finds if a field exists from its key
pub fn has_field(logger: Glog, key: String) -> Bool {
  result.is_ok(get_field(logger, key))
}

/// Fetches a field if it exists from its key
pub fn get_field(logger: Glog, key: String) -> Result(Field, Nil) {
  // `atom.get` never creates an atom: a lookup must not grow the atom table.
  use key_atom <- result.try(atom.get(key))
  logger.fields
  |> dict.get(key_atom)
  |> result.map(fn(value) { field.Field(key, value) })
}

/// Adds a key/value to the current log
///
/// ### Usage
/// ```gleam
/// import glog.{type Glog}
///
/// let logger: Glog = glog.new()
/// logger
/// |> glog.add("foo", "bar")
/// |> glog.add("woo", "zoo")
/// ```
pub fn add(logger: Glog, key: String, value: any) -> Glog {
  Glog(
    logger.fields
    |> dict.insert(atom.create(key), to_dynamic(value)),
  )
}

/// Adds a Field to the current log
///
/// ### Usage
/// ```gleam
/// import glog.{type Glog}
/// import glog/field
///
/// let logger: Glog = glog.new()
/// logger
/// |> glog.add_field(field.new("foo", "bar"))
/// ```
pub fn add_field(logger: Glog, f: Field) -> Glog {
  Glog(
    logger.fields
    |> dict.insert(atom.create(field.key(f)), field.value(f)),
  )
}

/// Adds a Result to the current log
///
/// ### Usage
/// ```gleam
/// import glog.{type Glog}
///
/// let logger: Glog = glog.new()
/// logger
/// |> glog.add_result("foo", Ok("foo"))
/// ```
pub fn add_result(logger: Glog, key: String, r: Result(a, b)) -> Glog {
  case r {
    Ok(v) ->
      logger
      |> add(key, v)

    Error(e) ->
      logger
      |> add_error(e)
  }
}

/// Adds an Option to the current log
///
/// ### Usage
/// ```gleam
/// import gleam/option.{Some}
/// import glog.{type Glog}
///
/// let logger: Glog = glog.new()
/// logger
/// |> glog.add_option("foo", Some("foo"))
/// ```
pub fn add_option(logger: Glog, key: String, o: Option(a)) -> Glog {
  case o {
    Some(v) ->
      logger
      |> add(key, v)
    None -> logger
  }
}

/// Adds an error key to the current log
///
/// ### Usage
/// ```gleam
/// import glog.{type Glog}
///
/// let logger: Glog = glog.new()
/// logger
/// |> glog.add_error("foo")
/// ```
pub fn add_error(logger: Glog, error: a) -> Glog {
  logger
  |> add("error", error)
}

/// Adds Fields to the current log
///
/// ### Usage
/// ```gleam
/// import glog.{type Glog}
/// import glog/field
///
/// let logger: Glog = glog.new()
/// logger
/// |> glog.add_fields([field.new("foo", "bar"), field.new("woo", "zoo")])
/// ```
pub fn add_fields(logger: Glog, f: Fields) -> Glog {
  Glog(fields: dict.merge(logger.fields, fields_to_dynamic(f)))
}

/// Prints Emergency log with current fields stored and the given message
///
/// Calling this function return a new Glog. Old Glog can still be used.
///
/// ### Usage
/// ```gleam
/// import glog.{type Glog}
///
/// let logger: Glog = glog.new()
/// logger
/// |> glog.emergency("er")
/// ```
pub fn emergency(logger: Glog, message: String) -> Glog {
  log(logger, Emergency, message)
}

/// Prints Emergency log with current fields stored and the given message template and values
///
/// Calling this function return a new Glog. Old Glog can still be used.
///
/// ### Usage
/// ```gleam
/// import glog.{type Glog}
/// import glog/arg
///
/// let logger: Glog = glog.new()
/// logger
/// |> glog.emergencyf("~s is the new ~s", [arg.new("foo"), arg.new("bar")])
/// ```
pub fn emergencyf(logger: Glog, string: String, values: Args) -> Glog {
  logf(logger, Emergency, string, values)
}

/// Prints Alert log with current fields stored and the given message
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn alert(logger: Glog, message: String) -> Glog {
  log(logger, Alert, message)
}

/// Prints Alert log with current fields stored and the given message template and values
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn alertf(logger: Glog, string: String, values: Args) -> Glog {
  logf(logger, Alert, string, values)
}

/// Prints Critical log with current fields stored and the given message
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn critical(logger: Glog, message: String) -> Glog {
  log(logger, Critical, message)
}

/// Prints Critical log with current fields stored and the given message template and values
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn criticalf(logger: Glog, string: String, values: Args) -> Glog {
  logf(logger, Critical, string, values)
}

/// Prints Error log with current fields stored and the given message
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn error(logger: Glog, message: String) -> Glog {
  log(logger, level.Error, message)
}

/// Prints Error log with current fields stored and the given message template and values
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn errorf(logger: Glog, string: String, values: Args) -> Glog {
  logf(logger, level.Error, string, values)
}

/// Prints Warning log with current fields stored and the given message
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn warning(logger: Glog, message: String) -> Glog {
  log(logger, Warning, message)
}

/// Prints Warning log with current fields stored and the given message template and values
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn warningf(logger: Glog, string: String, values: Args) -> Glog {
  logf(logger, Warning, string, values)
}

/// Prints Info log with current fields stored and the given message
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn info(logger: Glog, message: String) -> Glog {
  log(logger, Info, message)
}

/// Prints Info log with current fields stored and the given message template and values
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn infof(logger: Glog, string: String, values: Args) -> Glog {
  logf(logger, Info, string, values)
}

/// Prints Notice log with current fields stored and the given message
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn notice(logger: Glog, message: String) -> Glog {
  log(logger, Notice, message)
}

/// Prints Notice log with current fields stored and the given message template and values
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn noticef(logger: Glog, string: String, values: Args) -> Glog {
  logf(logger, Notice, string, values)
}

/// Prints Debug log with current fields stored and the given message
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn debug(logger: Glog, message: String) -> Glog {
  log(logger, Debug, message)
}

/// Prints Debug log with current fields stored and the given message template and values
///
/// Calling this function return a new Glog. Old Glog can still be used.
pub fn debugf(logger: Glog, string: String, values: Args) -> Glog {
  logf(logger, Debug, string, values)
}

// Private function handling the print logic for any level
fn log(logger: Glog, lvl: Level, message: String) -> Glog {
  let new_logger =
    logger
    |> add("msg", message)
  log_with_fields(lvl, new_logger.fields)

  logger
}

// Private function handling the printf logic for any level
fn logf(logger: Glog, lvl: Level, string: String, values: Args) -> Glog {
  log(logger, lvl, sprintf(string, args_to_dynamic(values)))
}

// Transforms Args to a Dynamic list
fn args_to_dynamic(args: Args) -> List(Dynamic) {
  args
  |> list.map(arg.value)
}

// Transforms Fields to a Atom/Dynamic dict
fn fields_to_dynamic(fields: Fields) -> Dict(Atom, Dynamic) {
  dict.from_list(
    fields
    |> list.map(fn(f) { #(atom.create(field.key(f)), field.value(f)) }),
  )
}

/// Sets the level of the primary logger, applied before any handler
///
/// Returns the logger's error when the configuration is rejected.
///
/// ### Usage
/// ```gleam
/// import glog
/// import glog/level
///
/// let assert Ok(Nil) = glog.set_primary_log_level(level.Level(level.Info))
/// ```
pub fn set_primary_log_level(lvl: ConfigLevel) -> Result(Nil, Dynamic) {
  set_primary_config_value(atom.create("level"), config_level_to_dynamic(lvl))
}

/// Sets the level of the given handler
///
/// Returns the logger's error when the handler does not exist or the
/// configuration is rejected.
///
/// ### Usage
/// ```gleam
/// import glog
/// import glog/level
///
/// let assert Ok(Nil) = glog.set_handler_log_level("default", level.All)
/// ```
pub fn set_handler_log_level(
  handler: String,
  lvl: ConfigLevel,
) -> Result(Nil, Dynamic) {
  set_handler_config_value(
    atom.create(handler),
    atom.create("level"),
    config_level_to_dynamic(lvl),
  )
}

/// Replaces the logger configuration with the one in an Erlang config file,
/// as `ERL_FLAGS='-config <file>'` would at boot
///
/// Only the logger settings of the `kernel` section are applied
/// (`logger_level`, `logger`, `logger_metadata` and
/// `logger_sasl_compatible`). Settings the file leaves out go back to their
/// defaults, and handlers added or changed at runtime, including by
/// `set_default_config`, are replaced. When the file cannot be read or is
/// rejected, the logger keeps its previous configuration.
///
/// ### Usage
/// ```erlang
/// %% logger.config
/// [{kernel, [
///   {logger_level, info},
///   {logger, [
///     {handler, default, logger_std_h, #{
///       formatter => {logger_formatter, #{single_line => true}}
///     }}
///   ]}
/// ]}].
/// ```
///
/// ```gleam
/// import glog
///
/// let assert Ok(Nil) = glog.load_config_file("logger.config")
/// ```
pub fn load_config_file(path: String) -> Result(Nil, Dynamic) {
  do_load_config_file(path)
}

// The logger expects a bare level atom, not the `{level, Level}` tuple.
fn config_level_to_dynamic(lvl: ConfigLevel) -> Dynamic {
  case lvl {
    level.Level(severity) -> to_dynamic(severity)
    level.All | level.None -> to_dynamic(lvl)
  }
}

/// Sets the recommended formatter on the `default` handler: one line per
/// event, without the legacy header
pub fn set_default_config() -> Result(Nil, Dynamic) {
  set_handler_config_value(
    atom.create("default"),
    atom.create("formatter"),
    to_dynamic(#(
      atom.create("logger_formatter"),
      dict.from_list([
        #(atom.create("single_line"), to_dynamic(True)),
        #(atom.create("legacy_header"), to_dynamic(False)),
      ]),
    )),
  )
}

@external(erlang, "glog_ffi", "log")
fn log_with_fields(a: Level, b: Dict(Atom, Dynamic)) -> Nil

@external(erlang, "glog_ffi", "set_primary_config")
fn set_primary_config_value(a: Atom, b: Dynamic) -> Result(Nil, Dynamic)

@external(erlang, "glog_ffi", "set_handler_config")
fn set_handler_config_value(
  a: Atom,
  b: Atom,
  c: Dynamic,
) -> Result(Nil, Dynamic)

@external(erlang, "glog_ffi", "format")
fn sprintf(a: String, b: List(Dynamic)) -> String

@external(erlang, "glog_ffi", "load_config_file")
fn do_load_config_file(path: String) -> Result(Nil, Dynamic)

@external(erlang, "glog_ffi", "to_dynamic")
fn to_dynamic(a: a) -> Dynamic
