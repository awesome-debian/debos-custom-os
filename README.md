# debos-custom-os

Template repository for building a custom Debian OS image via GitHub
Actions, using [debos](https://github.com/go-debos/debos). The actual build
logic (running `ghcr.io/go-debos/debos` — published directly by upstream's
own CI) lives in
[`debos-build-action`](https://github.com/rajasekharponakala/debos-build-action);
this repo just supplies `recipe.yaml` and calls it. Fork this, edit the
recipe, done — no Go code, no custom tooling to maintain here.

## Use this for your organisation

1. Click **Use this template** (or fork).
2. Add your SSH public key as a repository secret named
   `IMAGE_SSH_PUBLIC_KEY` (Settings → Secrets and variables → Actions).
   This is the key that logs into the built image — no default
   username/password is ever set.
3. Edit `recipe.yaml`:
   - `actions: apt: packages:` — add the packages your org needs.
   - `scripts/customize.sh` — add repos, config files, systemd units,
     branding, anything else.
   - `overlays/sudo/etc/sudoers.d/admin` — tighten/loosen sudo rules.
4. Push to `main`, or run the workflow manually (**Actions → Build custom
   Debian image → Run workflow**) to choose architecture (`amd64`/`arm64`/
   `armhf`), Debian suite, hostname and username per run.
5. Download the built rootfs tarball from the workflow run's **Artifacts**.

## What gets built

`recipe.yaml` produces a minbase Debian rootfs (`debootstrap`) with your
packages installed, an admin user with SSH-key-only login and passwordless
sudo, and your customisation script applied, packed as a `.tar.gz`.

That's a rootfs tarball, not a bootable disk image. To produce a flashable
`.img` (partitions, bootloader, kernel), add an `image-partition` +
`filesystem-deploy` stage — see the
[debos actions reference](https://pkg.go.dev/github.com/go-debos/debos/actions)
and the `image-partition`/`raw` examples in the
[debos test recipes](https://github.com/go-debos/debos/tree/main/tests) for
the extra actions needed. Not included here to keep the default build fast;
add it when you actually need a bootable image.

## Fresher package versions (optional)

Debian stable freezes packages at release. `scripts/customize.sh` has a
commented-out block that adds the
[latest-debs](https://latest-debs.github.io) apt repo, which repackages
fast-moving CLI tools (uv, neovim, lazygit, ripgrep, ...) within hours of
upstream release. Uncomment it and adjust the package list to pull those in.

## Multiple variants

For more than one image (e.g. `edge` vs `server`), copy `recipe.yaml` to
`recipe-<variant>.yaml` and add a matrix entry in
`.github/workflows/build.yml` that points `debos` at the right file with
`-t` overrides.
