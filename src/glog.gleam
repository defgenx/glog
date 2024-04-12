import gleam/erlang/atom.{type Atom}
import gleam/dict.{type Dict}
import gleam/result
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/dynamic.{type Dynamic}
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
/// import glog.{Glog}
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
  dict.has_key(logger.fields, atom.create_from_string(key))
}

/// Fetches a field if it exists from its key
pub fn get_field(logger: Glog, key: String) -> Result(Field, Nil) {
  logger.fields
  |> dict.get(atom.create_from_string(key))
  |> result.map(fn(value) { field.new(key, value) })
}

/// Adds a key/value to the current log
///
/// ### Usage
/// ```gleam
/// import glog.{type Glog}
///
/// let logger: Glog = glog.new()
/// logger
/// |> add("foo", "bar")
/// |> add("woo", "zoo")
/// ```
pub fn add(logger: Glog, key: String, value: any) -> Glog {
  Glog(
    logger.fields
    |> dict.insert(atom.create_from_string(key), dynamic.from(value)),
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
/// |> add_field(field.new("foo", "bar"))
/// ```
pub fn add_field(logger: Glog, f: Field) -> Glog {
  Glog(
    logger.fields
    |> dict.insert(atom.create_from_string(field.key(f)), field.value(f)),
  )
}

/// Adds a Result to the current log
///
/// ### Usage
/// ```gleam
/// import glog.{type Glog}
/// import glog/field
///
/// let logger: Glog = glog.new()
/// logger
/// |> add_result("foo", Ok("foo"))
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
/// import glog.{type Glog}
/// import glog/field
///
/// let logger: Glog = glog.new()
/// logger
/// |> add_option("foo", Some("foo"))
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
/// import glog/field
///
/// let logger: Glog = glog.new()
/// logger
/// |> add_error("foo")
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
/// |> add_fields([field.new("foo", "bar"), field.new("woo", "zoo")])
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
/// |> emergency("er")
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
///
/// let logger: Glog = glog.new()
/// logger
/// |> emergencyf("~p is the new ~p", [arg.new("foo"), arg.new("bar")])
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
  |> list.map(fn(a) { dynamic.from(arg.value(a)) })
}

// Transforms Fields to a Atom/Dynamic dict
fn fields_to_dynamic(fields: Fields) -> Dict(Atom, Dynamic) {
  dict.from_list(
    fields
    |> list.map(fn(f) {
      #(atom.create_from_string(field.key(f)), field.value(f))
    }),
  )
}

/// Sets log level for primary handler
pub fn set_primary_log_level(lvl: ConfigLevel) {
  set_primary_config_value(atom.create_from_string("lvl"), dynamic.from(lvl))
}

/// Sets log level for given handler
pub fn set_handler_log_level(handler: String, lvl: ConfigLevel) {
  set_handler_config_value(
    atom.create_from_string(handler),
    atom.create_from_string("lvl"),
    dynamic.from(lvl),
  )
}

/// Sets a default formatter for default handler
///
/// This function is what we want to recommend as default format or the lib
pub fn set_default_config() {
  set_handler_config_value(
    atom.create_from_string("default"),
    atom.create_from_string("formatter"),
    dynamic.from(#(
      dynamic.from(atom.create_from_string("logger_formatter")),
      dynamic.from(
        dict.from_list([
          #(
            atom.create_from_string("single_line"),
            atom.create_from_string("true"),
          ),
          #(
            atom.create_from_string("legacy_header"),
            atom.create_from_string("false"),
          ),
        ]),
      ),
    )),
  )
}

@external(erlang, "logger", "log")
fn log_with_fields(a: Level, b: Dict(Atom, Dynamic)) -> Nil

@external(erlang, "logger", "set_primary_config")
fn set_primary_config_value(a: Atom, b: Dynamic) -> Nil

@external(erlang, "logger", "set_handler_config")
fn set_handler_config_value(a: Atom, b: Atom, c: Dynamic) -> Nil

@external(erlang, "io_lib", "format")
fn sprintf(a: String, b: List(Dynamic)) -> String
