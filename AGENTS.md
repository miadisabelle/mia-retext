# Retext releases

This repo owns the ReText fork and builds the `miadi-retext` Debian package.
Use [packaging/deb/README.md](packaging/deb/README.md) to bump the version, build
and test the package, and upload the tested `.deb` to its GitHub Release.

The [Miadi Orchestration Kit](https://github.com/jgwill/miadi-orchestration-kit/tree/main/packages/miadi/deb#miadi-retext)
owns APT distribution. Finish each release by updating its
`packages/miadi/deb/prep/miadi-retext.release` pin, publishing through the kit,
and verifying `apt install miadi-retext` and the installed `retext` command.
The source and distribution work are linked in miadisabelle/mia-retext#1 and
jgwill/miadi-orchestration-kit#251.
