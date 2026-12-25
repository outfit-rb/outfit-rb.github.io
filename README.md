# Outfit's documentation site

Outfit's documentation is at [outfit.setdef.com/docs](https://outfit.setdef.com/docs/). This repository has the [settings](.config/rdoculous/config.kdl) that [RDoculous](https://github.com/setdef/RDoculous) builds it with, and the code that sends each visitor of [outfit-rb.github.io](https://outfit-rb.github.io/) to the same page there. The pages are in [outfit-rb/.github](https://github.com/outfit-rb/.github), so change them there.

When the pages or the settings change, the [Pages workflow](.github/workflows/pages.yml) builds the documentation, and fails if a link between two pages leads nowhere.

## Build the documentation

Check out outfit-rb/.github beside this repository, install [mise](https://mise.jdx.dev), and run:

```sh
mise install
mise x -- bin/site
```

Then open `site/index.html`. For a checkout of outfit-rb/.github elsewhere, run `mise x -- bin/site PATH/TO/.github`. The build has the pages as the checked-out commit has them, so commit a change to see it.

To then write the pages that send visitors on, run `mise x -- bin/redirect`. It puts them in `redirect`, which the Pages workflow publishes.

## License

The code is under [AGPL-3.0-or-later](LICENSES/AGPL-3.0-or-later.txt), and this README under [CC-BY-SA-4.0](LICENSES/CC-BY-SA-4.0.txt). [`REUSE.toml`](REUSE.toml) gives the license of every file.

## How this was made

I use three words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I take responsibility for every diff. Code or prose I requested, an agent built with little or no review from me, in the style of a "dark factory."

The code, workflow, and this README were requested. Agents built them from my goals and decisions, with little review of the diffs. In place of review, outfit-rb.github.io is published only when every link between the documentation's pages leads somewhere. [declare-ai.org](https://declare-ai.org/1.0.0/total.html).
