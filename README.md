# String Workshop

**Ruby 3.4 · Rails 8.1 · SQLite · Propshaft + import maps · local gem**

A server-rendered Rails app for shaping short texts step by step. Each transformation is previewed stage by stage, can be undone and redone, and saved as an immutable version. Any two versions can be compared with highlighted changes. All text logic lives in [`string_craft`](gems/string_craft), a dependency-free Ruby gem developed in this repository.

## Requirements

- Ruby 3.4, installed with a user-level version manager (not the system Ruby), plus Bundler
- SQLite 3

The gems are installed on first run. No Node and no bundled runtime.

## Run

```sh
cd src
bin/dev           # installs gems, prepares the DB, opens the browser
```

## Test

```sh
cd src && bin/rails test                  # app: models, services, HTTP journeys
cd gems/string_craft && rake test         # gem: pure-Ruby unit tests
```

## Layout

```
gems/string_craft/   the transformation library (operations, pipeline, diff engine)
src/                 the Rails application
  app/services/      CraftWorkshop (form state) and TextComparison
  app/models/        Craft (one saved version of a text)
```

[How it works](docs/DEEP_DIVE.md)
