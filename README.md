# FigNewton

[![CI](https://github.com/TheSpartan1980/fig_newton/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/TheSpartan1980/fig_newton/actions/workflows/ci.yml)

Manages configuration for test suites. It is common to need different configuration information for different test
environments. For example, the base_url or database login information might change when you move from development to a
test environment. FigNewton makes it simple to create and use this information.

Additionally you can also use FigNewton to load data into your tests, allowing greater flexibility when changes need to
be made as the data is stored centrally.

## Installation

This repository is a fork of [cheezy/fig_newton](https://github.com/cheezy/fig_newton) and is not published to RubyGems.
The `fig_newton` gem on RubyGems is version 1.0 from 2017, so installing from there does not give you this code.
FigNewton supports Ruby 3.3 and newer.

Add this line to your application's Gemfile:

```ruby
gem 'fig_newton', git: 'https://github.com/TheSpartan1980/fig_newton.git'
```

And then execute:

```bash
bundle install
```

## Usage

Using FigNewton is as simple as specifying a directory to use, loading a file from that directory, and then calling
methods on the module that match the keys in the file. Let's look at an example.

By default the FigNewton gem will look for files in the *config/environments* directory. If you wish to use a different
directory you simply set the correct directory like this:

```ruby
FigNewton.yml_directory = 'other_directory'
```

FigNewton by default will try and read a file named `default.yml` but you can name your _yml_ files anything you want.
Let's assume that we have files named ci.yml, test.yml, and system_test.yml in that directory. All we need to do is call
the `load` method in order to begin using a file:

````ruby
FigNewton.load('system_test.yml')
````

You can also specify a comma separated list of file names:

```ruby
FigNewton.load('english_messages.yml,spanish_messages.yml,french_messages.yml')
```

Before you can access the data in the yml file(s) you will need to `require 'fig_newton'` in your RSpec `spec_helper` or
Cucumber `env.rb`. Then you can simply begin calling methods on the `FigNewton` module that match the keys in your yml
file(s).

Let's assume the system_test.yml file contains the following entries:

    base_url:  http://system_test.mycompany.com
    database_user: cheezy
    database_password: secret

In our code we can call methods that match the keys. Here is an example PageObject where we are using the `base_url`
entry:

````ruby

class MyPage
  include PageObject

  page_url "#{FigNewton.base_url}/my_page.html"
end
````

We can also supply default values which will be returned if the property does not exist:

````ruby

class MyPage
  include PageObject

  page_url "#{FigNewton.base_url("http://cheezyworld.com")}/my_page.html"
end
````

Missing keys can also be supplied by a block, which receives the key name. An explicit default wins over the block:

```ruby
FigNewton.database_password('fallback') { |key| "generated_#{key}" }
FigNewton.database_password { |key| "generated_#{key}" }
```

A lambda or proc is passed the same way:

```ruby
fallback = ->(key) { "generated_#{key}" }
FigNewton.database_password(&fallback)
```

A key with no value, default or block raises `NoMethodError`.

Nested hashes come back wrapped in `FigNewton::Node`, so their keys are methods too:

```ruby
# database:
#   host: db.internal
FigNewton.database.host
```

If you have an environment variable `FIG_NEWTON_FILE` set then it will read that file by default. This makes it easy to
set the environment via your `cucumber.yml` file like this:

````
default:  FIG_NEWTON_FILE=local.yml --color --format pretty
ci:       FIG_NEWTON_FILE=ci.yml --color --format pretty
test:     FIG_NEWTON_FILE=test.yml --color --format pretty
staging:  FIG_NEWTON_FILE=staging.yml --color --format pretty
````

When you run the cucumber command you can easily select the correct profile which in turn will select the correct
configuration file for your environment.

Another way to set the file to use is to create a file based on the hostname of the computers on which it will run. For
example, if we have an environment named _development.mydomain.com_ and another environment named _test.mydomain.com_
and yet another named _systemtest.mydomain.com_ we can create files named the same as the domain with the yml extension.

## ERB in YAML files

Files read through `FigNewton.load` — including the `default.yml` fallback — and files named by `FIG_NEWTON_FILE` are
evaluated as ERB before the YAML is parsed, so they can read the environment or compute values at load time:

```yaml
base_url: <%= ENV.fetch('BASE_URL', 'http://localhost:3000') %>
```

`include_yml` inserts another file at that point. The content is inserted verbatim, so indent it to fit:

```yaml
shared:
<%= include_yml('shared.yml') %>
```

A file selected by hostname is the exception: it is read with `YAML.load_file` and is **not** evaluated as ERB.

## Worked example

`config/environments/default.yml`:

```yaml
base_url: <%= ENV.fetch('BASE_URL', 'http://localhost:3000') %>
retries: 3
database:
  host: <%= ENV.fetch('DB_HOST', 'localhost') %>
  port: 5432
```

Load it once in your `spec_helper.rb` or Cucumber `env.rb`:

```ruby
require 'fig_newton'

FigNewton.load('default.yml')
```

Then read values anywhere in your code:

```ruby
FigNewton.base_url             # => "http://localhost:3000"
FigNewton.retries              # => 3
FigNewton.database.host        # => "localhost"
FigNewton.database.port        # => 5432

FigNewton.timeout('30')                        # => "30"
FigNewton.timeout { |key| "#{key} is not set" } # => "timeout is not set"
FigNewton.timeout(&->(key) { "no #{key}" })     # => "no timeout"
```

Run the suite with `BASE_URL=https://ci.example.com` and `FigNewton.base_url` returns
`"https://ci.example.com"` instead, because the file is rendered as ERB as it is loaded.

## Contributing

1. Fork it
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Added some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create new Pull Request

## Code of Conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
