# Outfit's documentation site

The code that builds [outfit-rb.github.io](https://outfit-rb.github.io/) with [RDoculous](https://github.com/setdef/RDoculous). To use Outfit's rubies, read [the documentation](https://github.com/outfit-rb/.github/blob/trunk/docs/README.md). Its pages, and the site's main page, are in [outfit-rb/.github](https://github.com/outfit-rb/.github), so change them there.

## Build the site

Check out outfit-rb/.github beside this repository, install [mise](https://mise.jdx.dev), and run:

```sh
mise install
mise x -- bin/site
```

Then open `site/index.html`. For a checkout of outfit-rb/.github elsewhere, run `mise x -- bin/site PATH/TO/.github`. The site shows the docs as the checked-out commit has them, so commit a change to see it. `mise x -- bin/check` runs the tests.

## License

The code is under [AGPL-3.0-or-later](LICENSES/AGPL-3.0-or-later.txt), and this README under [CC-BY-SA-4.0](LICENSES/CC-BY-SA-4.0.txt). [`REUSE.toml`](REUSE.toml) gives the license of every file.

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

The code, tests, workflow, and this README were requested. Agents built them from my goals and decisions, with little review of the diffs. In place of review, the site is published only when the tests run every line and branch of the code, and every link between its pages leads somewhere. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
