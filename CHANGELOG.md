=== Unreleased
* Enhancements
  * Covered missing, empty and invalid configuration files with specs
  * Specified include_yml, multi-file loading and ERB through load
  * Added CONTRIBUTING.md with setup, test commands and the pull-request workflow
* Fixes
  * Removed the RubyGems release rake task, which contradicted the GitHub-only release process
  * Pointed the gem homepage at this repository and pinned the development dependencies
  * Corrected the missing quote in the README's require example
  * Raised a named `EmptyConfigurationError` naming the file instead of a bare `TypeError` when a configuration file is empty
  * Evaluated hostname configuration files as ERB, matching the other loading paths

=== Version 1.2.1
* Enhancements
  * Added RuboCop with a clean run and a lint job in CI
  * Tested on Ruby 3.3, 3.4 and 4.0, declared required_ruby_version >= 3.3 and dropped EOL Ruby 3.2
  * Documented ERB support, block and lambda defaults, nested access and a worked example in the README
  * Documented the GitHub-only release process in RELEASING.md
* Fixes
  * Pointed the CI badge at main
  * Ran CI on every branch push so pull requests get checks
  * Pinned yml_reader to ~> 0.7
  * Renamed ChangeLog to CHANGELOG.md
  * Added frozen_string_literal pragmas to lib
  * Ignored .ruby-lsp/
  * Corrected the installation instructions to install from git, not the 2017 RubyGems release
  * Routed pull requests to the maintainer via CODEOWNERS

=== Version 1.2.0
* Enhancements
  * Dropped EOL Ruby versions (2.6, 2.7, 3.0) from CI and added 3.2 to 3.4
  * Bumped deprecated GitHub Actions (checkout, upload-artifact) from v2 to v4
  * Expanded RSpec unit tests from 1 to 45 tests covering all modules, edge cases, and file-loading strategies
* Fixes
  * Removed obsolete Ruby 1.9 SimpleCov guard from spec_helper

=== Version 1.1.0
* Fixes & Updates
  * Updated dependencies
  * Added data and a test to cover an array of arrays
  * Linted files and small refactoring

=== Version 1.0
* Fixes
  * Fixed issue when ERB was not being evaluated when using ENV to specify file

=== Version 0.15 / 2017-03-08
* Enhancements
  * Added support for Arrays (Thanks TheSpartan1980)

  === Version 0.14 / 2017-3-4
* Enhancements
  * Added support for Float as value (Thanks Carlos Gutierrez)

=== Version 0.13 / 2016-10-19
* Enhancements
  * Added support for Symbols as values (Thanks Justin Watts)

=== Version 0.12 / 2015-02-24
* Enhancements
  * Added ability to receive boolean values from the yml (Thanks Steve Jackson)

=== Version 0.11 / 2014-12-19
* Added require for socket in order to elminate possible error (Thanks Doug Morgan)

=== Version 0.10 / 2014-6-1
* Enhancements
  * Can now include ERB in yml file due to changes in yml_reader

=== Version 0.9 / 2013-3-2
* Enhancements
  * Fixed so no longer reading file when using default
  * Removed some print statements

=== Version 0.8 / 2013-3-28
* Enhancements
  * Added ability to provide default values for any element (Thanks Peter Hartman)

=== Version 0.7 / 2013-1-1
* Enhancements
  * Added a to_hash method to Node
  * Added check to see if yml file named after hostname exists.

=== Version 0.6 / 2012-11-14
* Fixes
  * Fixed a problem where it would not return an integer (Thanks Steve Jackson)

=== Version 0.5 / 2012-7-29
* Fixes
  * Fixed problem when using FIG_NEWTON_FILE without first calling load

=== Version 0.4 / 2012-6-9
* Fixes
  * Updated yml_reader dependency to fix issue with using default directory
  * Made change to the way files are read - default directory and file work properly now.

=== Version 0.3 / 2012-5-22
* Enhancements
  * Added support for reading filename from environment variable FIG_NEWTON_FILE

=== Version 0.2 / 2012-5-16
* Enhancements
  * Added support for nested hashes

=== Version 0.1 / 2012-5-3
* Initial Release
