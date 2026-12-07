# String Workshop

**Ruby · Rails 5 · SQLite · Bootstrap 3 · local gem**

A server-rendered Rails app for shaping short texts step by step. Each transformation is previewed stage by stage, can be undone and redone, is saved to a library, and can be compared side by side with others. All text logic lives in [`string_craft`](gems/string_craft), a dependency-free Ruby gem developed in this repository.

## Requirements

- Ruby 2.3, installed with a user-level version manager (not the system Ruby), plus Bundler 1.x
- SQLite 3

## Run

```sh
cd src
bin/dev           # creates .env with a fresh secret, installs gems, prepares the DB, opens the browser
```

## Test

```sh
cd src && bin/rails test                  # app: models, services, HTTP journeys
cd gems/string_craft && rake test         # gem: pure-Ruby unit tests
```

## Layout

```
gems/string_craft/   the transformation library (operations, registry, pipeline)
src/                 the Rails application
  app/services/      CraftWorkshop (form state) and TextComparison
  app/models/        Craft (saved text + steps)
```

[How it works](docs/DEEP_DIVE.md)
