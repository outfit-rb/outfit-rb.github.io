# Outfit's documentation site

What builds [outfit-rb.github.io](https://outfit-rb.github.io): RDoc, and `lib/outfit_docs.rb`, which adds what the docs need of RDoc: `<details>` blocks, and heading anchors that keep underscores, as GitHub renders them. The docs themselves are in [outfit-rb/.github](https://github.com/outfit-rb/.github), in `docs/`, beside the organization's profile.

To build the site, check out outfit-rb/.github beside this repository, run `bundle install`, then `bundle exec bin/site`, and open `site/index.html`. To build from a docs folder elsewhere, give its path: `bundle exec bin/site PATH/TO/docs`.

The code that builds the site is under [AGPL-3.0-or-later](LICENSES/AGPL-3.0-or-later.txt), and this README under [CC-BY-SA-4.0](LICENSES/CC-BY-SA-4.0.txt). [`REUSE.toml`](REUSE.toml) gives the license of every file.
