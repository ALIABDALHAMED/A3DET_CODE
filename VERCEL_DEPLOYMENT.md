# Deploying to Vercel

This ASP.NET Core app uses Vercel's **Container Runtime**, which is currently in beta. Vercel's default runtimes do not run ASP.NET Core directly.

## Deploy

1. Push the repository to GitHub and import it as a Vercel project.
2. Select the **Container** framework preset. If needed, use the Vercel CLI:
   `vercel project update --framework container --yes`
3. Set the project environment variables below for **Production**, **Preview**, and **Development** as appropriate.
4. Set `PORT` to `8080`. The container listens on this port by default.
5. Deploy. The root `Dockerfile` builds and runs the ASP.NET Core app.

## Required configuration

- The app runs on Vercel without a database by default, using an in-memory EF Core database.
- `ConnectionStrings__DefaultConnection`: optionally set this to a remotely hosted SQL Server reachable from Vercel. Do not use the local `.\SQLEXPRESS` connection from `appsettings.json`. Set `Database__Provider=SqlServer` and apply the EF Core migrations to that database before serving the app.
- `Database__Provider`: set to `InMemory` to force the database-free mode, or `SqlServer` to use the configured hosted SQL Server connection.
- `ASPNETCORE_ENVIRONMENT`: set to `Production` for production deployments.

Vercel terminates HTTPS before forwarding requests to the container. The app trusts the forwarded protocol header when Vercel sets `VERCEL=1`, so HTTPS redirects and generated URLs use the external HTTPS scheme. The container must only receive traffic through Vercel's ingress for this proxy trust configuration.

## Before production

- Configure real secrets in Vercel's environment settings, not in committed JSON: email SMTP credentials, OAuth client credentials, and Stripe keys if those features are used. The Stripe keys in the checked-in settings are placeholders.
- Profile images are currently written to `wwwroot/uploads/profile-images`. Container files are not durable across redeployments or instances; move uploads to persistent object storage before relying on them.
- ASP.NET Core Data Protection keys are not persisted by the app. Container replacement can invalidate existing authentication cookies; configure shared persistent key storage if users must remain signed in across deployments or instances.
- Exercise the SignalR chat hub on Vercel. Confirm its WebSocket and scaling behavior meets the app's needs; use a managed SignalR service or another host if it does not.
- Container Runtime is in beta and has Vercel Functions limits and scale-to-zero behavior. Review those limits against the app's background work and request durations.

For local Docker testing (with Docker installed):

```sh
docker build -t a3det-code .
docker run --rm -p 8080:8080 -e PORT=8080 \
  -e ConnectionStrings__DefaultConnection="YOUR_SQL_SERVER_CONNECTION_STRING" \
  a3det-code
```

The database must be reachable from the machine running the container.
