//! Starter's core: everything without a window. The app crate draws it;
//! the CLI (`starter-core`) runs each part from a terminal.

pub mod config;
pub mod editing;
pub mod faces;
mod formatter_packs;
pub mod formatters;
mod grammar_packs;
pub mod grammars;
mod packs;
pub mod paths;
pub mod process;
pub mod update;
pub mod you;
