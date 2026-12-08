# Per-command summary — moved verbatim from the SKILL.md body

The flat rule applies to every command below: state exactly what will be lost, get explicit confirmation, and wait for the user's answer before running it. Exact flags, blast radius, and the safe/scoped alternative for each: `references/docker-cli-destructive-commands.md`.

- **`docker system prune`** — deletes stopped containers, unused networks, dangling images, and build cache; `-a` also deletes unused tagged images, and `--volumes` also deletes unused *anonymous* volumes (named volumes are untouched — deleting those needs a separate `docker volume rm`).
- **`docker rmi` / `docker image rm`** — deletes a specific image; see the reference for `-f`'s exact (partly unverified) override behavior on multi-tag/referenced images.
- **`docker image prune -a`** — deletes every image not referenced by any container, running or stopped, not just dangling ones.
- **`docker network rm`** — deletes the specifically named network(s) passed as arguments; see the reference for how its `-f` flag differs from `docker context rm -f` below.
- **`docker network prune`** — deletes every custom network not attached to a container.
- **`docker builder prune`** — clears the BuildKit cache; `-a`/`--all` also removes internal helper/frontend images and cache shared with other build outputs, forcing a cold rebuild for anyone using that cache.
- **`docker buildx rm`** — removes a builder *instance*, distinct from the cache `docker builder prune` clears — see the reference for flag details.
- **`docker context rm`** — deletes a context's local connection config; doesn't affect remote resources but may not be trivially reconstructable. Unlike `docker network rm -f` above, `docker context rm -f` genuinely forces removal even if the context is currently in use.
- **`docker volume rm` / `docker volume prune`** (standalone, no Compose project in play) — deletes volume data directly and irreversibly; `docker volume prune -a`/`--all` widens the default anonymous-only scope to named volumes too. For a Compose project's own volumes, use `docker-compose-patterns` instead (see Related skills); for a volume declared `external: true` in a compose.yaml but not managed by that Compose project, this skill's guidance applies since Compose won't touch it via `down -v`.
