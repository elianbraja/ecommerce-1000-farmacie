# Candy Shop E-Commerce

A modern e-commerce platform built with Ruby on Rails 8 and Hotwire.

## Features

- Product catalog with detail pages
- Shopping cart with real-time updates (Turbo Streams)
- Responsive design with TailwindCSS
- Service layer architecture for clean business logic

## Quick Start

```bash
bundle install
bin/rails db:create db:migrate
bin/rails db:seed
bin/dev
```

Visit `http://localhost:3000`

## Tech Stack

- Ruby on Rails 8.1
- Hotwire (Turbo + Stimulus)
- TailwindCSS
- SQLite3
- RSpec

## Testing

```bash
bundle exec rspec
```

## License

MIT
