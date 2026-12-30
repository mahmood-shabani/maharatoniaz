# Maharat O Niaz Web App

The Flutter Web build is deployed as Cloudflare Workers Static Assets at
`https://maharatoniaz.ir/app/`.

The Worker uses the more-specific `/app` and `/app/*` routes. Cloudflare's
route precedence keeps the existing site Worker responsible for the rest of
`maharatoniaz.ir`.

The static asset base path and Flutter build base href must both remain
`/app`. Do not change the existing legal/site Worker route.

Deploy through the GitHub Actions workflow
`Build and deploy Maharat O Niaz Web`. It uses the existing Supabase URL and
publishable key repository secrets, plus a `CLOUDFLARE_API_TOKEN` secret with
Workers Scripts: Edit, Workers Routes: Edit, and Zone: Read permissions.

A push to `main` that changes this directory or the Flutter web sources starts
validation, a production web build, and the Cloudflare deployment step.
