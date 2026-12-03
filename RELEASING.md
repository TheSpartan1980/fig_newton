# Releasing FigNewton

FigNewton is not published to RubyGems. The `fig_newton` gem there is version 1.0 from 2017 and belongs to the
original authors. A release in this repository is therefore a version bump, a changelog entry and a GitHub tag —
there is no gem server to push to.

## Version numbers

`lib/fig_newton/version.rb` holds `FigNewton::VERSION` and is the single source of truth. `CHANGELOG.md` repeats the
same numbers under `=== Version X.Y.Z`.

Follow semantic versioning:

- **patch** for fixes that change no behaviour
- **minor** for compatible new behaviour
- **major** for breaking changes

## Release steps

1. Start from a green `main`. Run `bundle exec rubocop`, `bundle exec rspec spec` and `bundle exec cucumber` on Ruby
   3.3, 3.4 and 4.0.
2. Move the `Unreleased` section of `CHANGELOG.md` under a new `=== Version X.Y.Z` heading.
3. Update `FigNewton::VERSION` in `lib/fig_newton/version.rb`.
4. Commit as `Release X.Y.Z`.
5. Tag the commit and push the tag:

   ```bash
   git tag vX.Y.Z
   git push origin vX.Y.Z
   ```

6. Create the GitHub release from that tag, using the changelog section as the body.

`gem build fig_newton.gemspec` is worth running before step 5 as a gemspec smoke test, even though the result is
never published.

## What is not part of the process

- `gem push`, RubyGems credentials and `gem signin`. The gem name on RubyGems belongs to the original authors.
- `rubygems_mfa_required` in the gemspec. RuboCop asks for it; it only matters if the gem is ever published under a
  different name.

## Current state

`1.2.0` is in `lib/fig_newton/version.rb` and `CHANGELOG.md` but was never tagged. The most recent tag and release are
`v1.1.0` (2022-04-07), so either tag the commit that finished 1.2.0 as `v1.2.0`, or bump to `1.2.1` and release that
instead.
