/// Severity of a log event, as defined by the Erlang logger (RFC 5424).
pub type Level {
  /// System is unusable
  Emergency
  /// Action must be taken immediately
  Alert
  /// Critical conditions
  Critical
  /// Error conditions
  Error
  /// Warning conditions
  Warning
  /// Normal but significant conditions
  Notice
  /// Informational messages
  Info
  /// Debug-level messages
  Debug
}

/// Level threshold accepted by a logger or handler configuration.
///
/// ### Usage
/// ```gleam
/// import glog
/// import glog/level
///
/// glog.set_primary_log_level(level.Level(level.Info))
/// glog.set_primary_log_level(level.All)
/// ```
pub type ConfigLevel {
  /// Let events of this level and every more severe level through
  Level(Level)
  /// Let every event through
  All
  /// Drop every event
  None
}
