# Outfit's documentation site

What builds [outfit-rb.github.io](https://outfit-rb.github.io): [RDoculous](https://github.com/setdef/RDoculous), from the docs in [outfit-rb/.github](https://github.com/outfit-rb/.github), the repository that also holds the organization's profile. The site's main page is that profile, `profile/README.md`, so github.com/outfit-rb and the site show the same text, and each page of `docs/` is at its path under the site's root, such as `docs/how-to/install-with-mise_md.html`. RDoculous also writes `latest/`, a copy of those pages, and `libraries/`, the scripts that draw the math and diagrams of a page. RDoculous writes trunk's pages under `trunk/`, so `bin/site` moves them to the root and shortens the `data-libraries` path of each by one folder, which leaves every path in the site inside its root.

To build the site, check out outfit-rb/.github beside this repository, install [mise](https://mise.jdx.dev), and run:

```sh
mise install
mise x -- bin/site
```

Then open `site/index.html`. To build from a checkout of outfit-rb/.github elsewhere, give its path: `mise x -- bin/site PATH/TO/.github`. The site holds the docs as the commit checked out there has them, so commit a change to see it. When a link between the site's pages, or to a heading on one, leads nowhere, `bin/site` prints it and fails, and leaves `site/` as it was. `mise.lock` pins RDoculous and Ruby, with the SHA-256 of each platform's download.

RDoculous's settings for the site are in [`.config/rdoculous/config.kdl`](.config/rdoculous/config.kdl). `mise x -- bin/check` runs the tests.

The code that builds the site is under [AGPL-3.0-or-later](LICENSES/AGPL-3.0-or-later.txt), and this README under [CC-BY-SA-4.0](LICENSES/CC-BY-SA-4.0.txt). [`REUSE.toml`](REUSE.toml) gives the license of every file.
