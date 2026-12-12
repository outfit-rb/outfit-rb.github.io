# Outfit's documentation site

What builds [outfit-rb.github.io](https://outfit-rb.github.io): [RDoculous](https://github.com/setdef/RDoculous), from the docs in [outfit-rb/.github](https://github.com/outfit-rb/.github), the repository that also holds the organization's profile. The site's main page is that profile, `profile/README.md`, so github.com/outfit-rb and the site show the same text, and each page of `docs/` is at its path under `trunk/`, such as `trunk/docs/how-to/install-with-mise_md.html`.

The docs describe the releases of [outfit-rb/builds](https://github.com/outfit-rb/builds), so the site also has the docs of each of its minor versions, such as `v1.2/` for the newest of `v1.2.0`, `v1.2.1`, and so on: outfit-rb/.github's docs and profile as they stood when outfit-rb/builds tagged that release.

To build the site, check out outfit-rb/.github beside this repository, with its whole history, install [mise](https://mise.jdx.dev), and run:

```sh
mise install
mise x -- bin/site
```

Then open `site/index.html`. To build from a checkout of outfit-rb/.github elsewhere, give its path: `mise x -- bin/site PATH/TO/.github`. The site holds trunk's docs as they are in that checkout, changes you haven't committed included. `bin/site` reads outfit-rb/builds' release tags from GitHub. `mise.lock` pins RDoculous and Ruby, with the SHA-256 of each platform's download.

RDoculous's settings for the site are in [`.config/rdoculous/config.kdl`](.config/rdoculous/config.kdl). `mise x -- bin/check` runs the tests.

The code that builds the site is under [AGPL-3.0-or-later](LICENSES/AGPL-3.0-or-later.txt), and this README under [CC-BY-SA-4.0](LICENSES/CC-BY-SA-4.0.txt). [`REUSE.toml`](REUSE.toml) gives the license of every file.
