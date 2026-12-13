# miadi-retext (apt package)

`sudo apt install miadi-retext` installs this fork's ReText from
`https://apt.sanctuaireagentique.com`, the repository that also serves
`parallel-code` and the `miadi-*` packages. Add the repository first:

```bash
curl -fsSL https://apt.sanctuaireagentique.com/sanctuaire-agentique.gpg \
  | sudo tee /usr/share/keyrings/sanctuaire-agentique.gpg >/dev/null
echo "deb [signed-by=/usr/share/keyrings/sanctuaire-agentique.gpg] https://apt.sanctuaireagentique.com stable main" \
  | sudo tee /etc/apt/sources.list.d/sanctuaire-agentique.list
sudo apt update && sudo apt install miadi-retext
```

| | |
|---|---|
| replaces | the distribution's `retext` and the former `mia-retext` package. Installing `miadi-retext` keeps the `retext` command and user settings |
| runs | `/usr/bin/retext` → `/usr/lib/miadi-retext/venv/bin/retext` |
| venv | built by `postinst` from `/usr/share/miadi-retext/wheels` with `--no-index`, for the host's `python3` (3.10 to 3.14); rebuilt when a package installs `/usr/bin/python3`; removed by `prerm` |
| wheels | ReText built from this checkout, and PyQt6, Markups, Markdown, docutils, Pygments, pyenchant, chardet pinned in `wheels/requirements.txt` |
| not included | the WebEngine preview (`PyQt6-WebEngine`) |

Ubuntu 22.04 has no PyQt6 and only Markups 3, so ReText 8 cannot use the
distribution's Python packages there.

## Version

`Version:` in `miadi-retext/DEBIAN/control` is `<upstream>-mia<N>`. `<upstream>`
must equal `pyproject.toml`'s version, or `build.sh` stops. Bump `N` for a change
of ours; after merging an upstream release, set `<upstream>` to it and `N` to 1.

## Build, test, release

```bash
bash packaging/deb/build.sh                          # -> packaging/deb/dist/miadi-retext_<version>_amd64.deb
bash packaging/deb/test-install.sh packaging/deb/dist/miadi-retext_<version>_amd64.deb   # docker: ubuntu:22.04, ubuntu:24.04
bash packaging/deb/release.sh                        # GitHub Release v<version> with the tested .deb
```

`build.sh` needs `python3` with pip, Qt's `lrelease` (Ubuntu: `qt6-l10n-tools`)
and `dpkg-deb`. The GitHub Release hosts the package, which is about 105 MB.
After uploading it, update `packages/miadi/deb/prep/miadi-retext.release` in
the Orchestration Kit with the version and the SHA-256 of the uploaded `.deb`.
The kit includes that exact artifact in its build and publishes it to the signed
APT index. Follow the [kit's Retext release steps](https://github.com/jgwill/miadi-orchestration-kit/tree/main/packages/miadi/deb#miadi-retext)
to finish publishing and verify an APT install.
