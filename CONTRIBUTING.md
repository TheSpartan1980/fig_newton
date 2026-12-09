# Contributing to FigNewton

This is the maintained fork of [cheezy/fig_newton](https://github.com/cheezy/fig_newton), which has
had no commits since 2017. Issues and pull requests go here, not upstream.

## Before you start

- **Open an issue first.** Bugs, behaviour changes and features all need one, so the discussion
  happens before the code. Pull requests reference it with `Closes #n`.
- **Ruby 3.3 or newer.** The gemspec declares `required_ruby_version >= 3.3` and CI runs 3.3, 3.4 and
  4.0.
- **This gem is not published to RubyGems.** Installation is from git; see `README.md`.

## Set up

```sh
git clone https://github.com/TheSpartan1980/fig_newton.git
cd fig_newton
bundle install
```

## Run the tests

```sh
bundle exec rake            # specs and features, what CI runs
bundle exec rake spec       # RSpec only
bundle exec rake features   # Cucumber only
```

Both halves matter: the specs cover the loader and its fallbacks, and the features run the real
`require`-and-read flow from a consumer's point of view.

Before pushing, run the linter:

```sh
bundle exec rubocop
```

CI fails on any offense, so a clean local run is what keeps the matrix green.

## Style

- RuboCop with `rubocop-rspec` is the only style authority; the rules are in `.rubocop.yml`. Do not
  add inline disables without a comment explaining why the rule does not apply.
- Library files carry `# frozen_string_literal: true`.
- Specs use a real temporary directory and the real YAML parser rather than stubbing them. A test
  that mocks the loader proves the mock works, not the loader.
- Configuration keys are read through `method_missing`, so a new public method needs a reason; the
  `Style/MissingRespondToMissing` disable is deliberate.

## Pull requests

1. Branch off `main`: `feat/…`, `fix/…`, `docs/…` or `chore/…`.
2. Keep one topic per pull request; a drive-by fix belongs in its own.
3. Describe **why** in the body, and include the command output that proves the change — test
   counts, the failing message before and after.
4. Link the issue with `Closes #n` so merging closes it, and add one type label and one area label.
5. Merging is the maintainer's call; a green check run is necessary but not sufficient.

## Releasing

Releases are cut by the maintainer: a version bump, a `CHANGELOG.md` entry and a GitHub tag. There
is no `gem push`. The steps and the reason are in [`RELEASING.md`](RELEASING.md).
