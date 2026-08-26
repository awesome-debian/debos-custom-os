# debos-custom-os

Template repository for building a custom Debian OS image via GitHub
Actions, using [debos](https://github.com/go-debos/debos). The actual build
logic (running `ghcr.io/go-debos/debos` — published directly by upstream's
own CI) lives in
[`debos-build-action`](https://github.com/awesome-debian/debos-build-action);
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

## Post-install app stack

Every image ships [`swecha`](https://code.swecha.org/ranjithraj/swecha-cli)
(AGPLv3), built fresh from source at CI time and dropped into
`/usr/local/bin`. It's a post-*install* tool, not a build-time one — after
the image boots, the admin user gets a login hint pointing at
`swecha apps status`, an interactive TUI that detects installed software
against a curated catalog and walks through installing what's missing
(browsers, office, dev tooling, ...), with commands auto-localized to
whatever package manager the image uses. A `.desktop` launcher is included
too, for recipes that add a graphical desktop on top of this template's
default headless base.

This bakes in Swecha's own opinionated tool catalog — right for Swecha's
images, not a generic "bring your own app list" mechanism. To swap in your
own catalog, fork `swecha-cli` and repoint the clone URL in
`.github/workflows/build.yml`.

## Fresher package versions (optional)

Debian stable freezes packages at release. `scripts/customize.sh` has a
commented-out block that adds the
[latest-debs](https://latest-debs.github.io) apt repo, which repackages
fast-moving CLI tools (uv, neovim, lazygit, ripgrep, ...) within hours of
upstream release. Uncomment it and adjust the package list to pull those in.

## Swecha AI OS (bootable ISO)

`.github/workflows/build-iso.yml` builds a separate, actual bootable
`.iso` — not the rootfs tarball above — using
[`live-build-iso-action`](https://github.com/awesome-debian/live-build-iso-action)
(Debian's own `live-build`, not debos; debos has no ISO/bootloader support).
It's a fixed product ("Swecha AI OS"), not a per-org template like
`recipe.yaml`:

- `iso/packages.list.chroot` + `iso/hooks/` — packages and the admin-user
  setup for the live filesystem.
- `overlays/sudo` + `overlays/swecha` are reused as-is for the ISO's
  includes (same sudo rule, same `swecha` app-stack CLI, same login hint).
- `branding/boot-splash.png` — the GRUB boot-menu background.
- `branding/plymouth/` — the animated boot splash (a Plymouth `script`
  theme built from `Swecha_Logo_English.png`).

Same `IMAGE_SSH_PUBLIC_KEY` secret as the tarball build. Runs on push to
`main` (when `iso/`, `branding/`, or `overlays/` change) or manually via
**Actions → Build Swecha AI OS ISO → Run workflow**.

## Multiple variants

For more than one image (e.g. `edge` vs `server`), copy `recipe.yaml` to
`recipe-<variant>.yaml` and add a matrix entry in
`.github/workflows/build.yml` that points `debos` at the right file with
`-t` overrides.
