# Portfolio

Rafee's personal site, live at https://sayyidrafee.com. It is one page: a name and tagline,
four selected projects (Siera, Dignition, Thya and NalarX) with their stacks and links, and contact
links. Next.js exports it as static files, and the live site serves them from the Nginx image built
here.

## Stack

- Bun 1.5.0
- Next.js 16 and React 19
- Static export to out/
- Vercel static hosting or an Nginx Docker image
- Oxlint, Oxfmt, TypeScript, and the Next.js production build

## Local setup

```bash
cp .env.example .env.local
bun ci
bun run dev
```

Open http://localhost:3000. The dev server and the build both need SITE_URL. For a
deployment, set it to the site's canonical URL.

## Commands

| Command              | Purpose                                                          |
| -------------------- | ---------------------------------------------------------------- |
| bun run dev          | Start the development server                                     |
| bun run build        | Create the static export in out/                                 |
| bun run format:check | Check formatting with Oxfmt                                      |
| bun run lint         | Run Oxlint with the Next.js, React, and accessibility plugins    |
| bun run typecheck    | Run TypeScript without emitting files                            |
| bun run quality      | Run formatting, linting, type checking, and the production build |

There is no CMS, database, API route, test runner, or browser automation in this repository.

## Editing content

`src/app/(frontend)/content.ts` holds the name, role, tagline, intro, projects, and contact links.
The page, the metadata, and the JSON-LD all read it. Two things live elsewhere:

- `WorkMock.tsx` draws each project's preview. Its numbers are made up.
- `opengraph-image.png` and `opengraph-image.alt.txt` repeat the name, role, and tagline, so update
  them by hand when those change.

## Static build

```bash
SITE_URL=https://portfolio.example.com bun run build
```

The build must produce out/index.html, out/404.html, out/robots.txt, and out/sitemap.xml.

## Docker

The image builds the static export with Bun and serves it with Nginx:

```bash
docker build --build-arg SITE_URL=https://portfolio.example.com -t portfolio .
docker run --rm -p 3000:3000 portfolio
```

For a local container:

```bash
docker compose up --build
```

Security headers are configured in both vercel.json and nginx/default.conf so the two hosting paths
have the same baseline behavior.

## Vercel

Connect this repository to the Vercel project and set SITE_URL in the Vercel project environment.
Vercel then runs bun ci and bun run build, and serves the generated static output without a function
or database.
Require the `CI / Quality gates` and `CI / Image build` checks in GitHub branch protection if merges
to `main` must pass the quality workflow first.

## CI and Dokploy image flow

The CI workflow runs format, lint, typecheck, static build, and Docker build quality gates for pull
requests and `main`. The Docker build runs in its own job beside the others. Vercel can deploy
independently through its Git integration.

The GHCR publish job in the CI workflow is opt-in. Set the GitHub repository variable
`PUBLISH_IMAGE=true` to enable it. It runs only on `main`, after both check jobs pass, and wraps the
export the quality gates built instead of building it again.

The image builds with `SITE_URL=https://sayyidrafee.com`, which ends up in the canonical URL, Open
Graph tags, JSON-LD, robots.txt, and the sitemap. To publish for another domain, set the
`DOKPLOY_SITE_URL` repository variable. A `SITE_URL` set on the running container has no effect.

Images are published for `linux/amd64` and `linux/arm64`, so ARM servers can pull them too. The
image names are:

- ghcr.io/sayyidrafeed/portfolio:main
- ghcr.io/sayyidrafeed/portfolio:sha-<commit>

To redeploy automatically after each publish, turn on Auto Deploy for the application in Dokploy
and store its deploy webhook URL (Deployments tab) as the repository secret `DOKPLOY_WEBHOOK_URL`.
The publish job posts to that URL once the image is pushed, and Dokploy pulls the configured
image again. Without the secret the step is skipped.

Configure Dokploy to pull the GHCR image. The main tag is convenient for automatic updates. A SHA
tag is immutable and is preferred when a deployment needs an exact rollback target. If the GHCR
package is private, configure a read-only registry token in Dokploy. No registry credentials belong
in this repository.
