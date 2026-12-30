# PhillyBands

This is a Phoenix LiveView app that allows users to search for bands in the Philadelphia area.

## Setup

To setup the app locally:

  * Run `mix setup` to install and setup dependencies
  * Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

## Deploying to Heroku

Heroku deployments use the Docker configuration in `heroku.yml` because the HashNuke classic buildpack does not support Heroku-24. Set the app to the container stack, then deploy as usual:

```sh
heroku stack:set container --app APP_NAME
git push heroku main
```

Configure `DATABASE_URL` and `SECRET_KEY_BASE` on the Heroku app before deploying. The release phase runs database migrations, and the web process starts the Phoenix release.

## Populating data in the app

There is a job that will call the API on WXPN's site and populate the database with the results. After you start the server with `iex -S mix phx.server`, run the job like this:

```elixir
PhillyBands.Events.FetchJob.run
```
