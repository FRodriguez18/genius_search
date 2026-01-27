# README
This is Genius Search, a Ruby on Rails application that provides a search interface for the Genius API.
It's flexible enough to support additional sources in the future, but currently only supports the aforementioned API.

## How to set up and run the project locally
1. Run `bundle install`
2. Run `bin/rails tailwindcss:install` to finish the Tailwind CSS installation.
3. Use `bin/dev` to run both the Rails server and the front-end build tool concurrently.
   1. This starts up Overmind running the processes defined in `Procfile.dev`.
   2. Alternatively, you can use `bin/rails server` to start the Rails server only.

## Running tests
`bundle exec rails test:prepare test`

## A few considerations
- The application uses Tailwind CSS for styling.
- The application is set up to use Hotwire (Turbo + Stimulus) for interactivity.
- RackAttack is only enabled in production for demonstrative purposes only.
- Overmind is used to manage multiple processes during development.
- Pinned minitest to < 6 due to compatibility issue with Rails 8.0.4 line filtering.