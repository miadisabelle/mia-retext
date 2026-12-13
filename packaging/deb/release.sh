#!/usr/bin/env bash
# Upload the tested build as a GitHub Release. The Miadi Orchestration Kit
# pins the release asset and publishes it to apt.sanctuaireagentique.com.
#   bash packaging/deb/release.sh
#
# Preconditions: bash packaging/deb/build.sh has produced
# dist/miadi-retext_<version>_amd64.deb for DEBIAN/control's Version. This script
# does not build. The tag is v<version>, made at HEAD if it does not exist.
#
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/../.."

package=$(sed -n 's/^Package: //p' "$here/miadi-retext/DEBIAN/control")
version=$(sed -n 's/^Version: //p' "$here/miadi-retext/DEBIAN/control")
arch=$(sed -n 's/^Architecture: //p' "$here/miadi-retext/DEBIAN/control")
tag="v$version"
repo_slug=$(git remote get-url origin | sed -E 's#.*[:/]([^/]+/[^/]+)(\.git)?$#\1#; s#\.git$##')
deb="$here/dist/${package}_${version}_${arch}.deb"

if [[ ! -f "$deb" ]]; then
	echo "Missing $deb: run bash packaging/deb/build.sh first." >&2
	exit 1
fi
built=$(dpkg-deb -f "$deb" Version)
if [[ "$built" != "$version" ]]; then
	echo "$deb is version $built, control says $version: rebuild." >&2
	exit 1
fi
if gh release view "$tag" --repo "$repo_slug" >/dev/null 2>&1; then
	url=$(gh release view "$tag" --repo "$repo_slug" --json assets \
		-q ".assets[] | select(.name == \"$(basename "$deb")\") | .url")
	if [[ -n "$url" ]]; then
		printf '%s\n' "$url"
		exit 0
	fi
	gh release upload "$tag" --repo "$repo_slug" "$deb" >&2
	printf 'https://github.com/%s/releases/download/%s/%s\n' "$repo_slug" "$tag" "$(basename "$deb")"
	exit 0
fi

if ! git rev-parse "$tag" >/dev/null 2>&1; then
	git tag -a "$tag" -m "$package $version"
fi
git push origin "$tag"

prev_tag=$(git tag -l 'v*-mia*' --sort=-v:refname | grep -vx "$tag" | head -1 || true)
if [[ -n "$prev_tag" ]]; then
	notes=$(git log --pretty=format:'- %s (%h)' "${prev_tag}..${tag}")
else
	notes="ReText $(sed -n 's/^version = "\(.*\)"$/\1/p' pyproject.toml) with the upstream commits after it, through $(git rev-parse --short "$tag^{commit}"), packaged for apt.sanctuaireagentique.com."
fi
notes="$notes

\`\`\`
sudo apt install $package
\`\`\`
(after adding the repository: https://apt.sanctuaireagentique.com)"

gh release create "$tag" --repo "$repo_slug" --title "$package $version" --notes "$notes" "$deb" >&2
printf 'https://github.com/%s/releases/download/%s/%s\n' "$repo_slug" "$tag" "$(basename "$deb")"
