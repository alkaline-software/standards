//! The languages this product fetches a grammar for, each pack with its
//! size and SHA-256, and the release they are on. Written by the studio's
//! standards (`scripts/grammar-packs.R --rust`): run that again, edit
//! nothing here. A product that colors no code fetches none.

use crate::grammars::Grammar;

pub const RELEASE: &str = "https://github.com/alkaline-software/standards/releases/download/grammars-v1";

pub const GRAMMARS: &[Grammar] = &[];
