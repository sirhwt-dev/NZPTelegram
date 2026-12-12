#!/data/data/com.termux/files/usr/bin/bash
# update-nzp.sh - put the newest NZ:P web build into the Telegram mini app repo and push it.
#   bash update-nzp.sh            (repo = ~/NZPTelegram)
#   bash update-nzp.sh /path/repo
set -e
REPO="${1:-$HOME/NZPTelegram}"
SRC="$HOME/nzpweb"

[ -d "$REPO/.git" ] || { echo "Repo not found: $REPO"; exit 1; }

echo "== 1/3  downloading the newest NZ:P web build"
if [ -d "$SRC/.git" ]; then
  git -C "$SRC" pull --ff-only
else
  git clone --depth 1 https://github.com/nzp-team/nzp-team.github.io "$SRC"
fi

echo "== 2/3  copying it into $REPO/game"
rm -rf "$REPO/game"
mkdir -p "$REPO/game"
cd "$SRC"
for f in *; do
  # CNAME / _config.yml belong to nzp.gay and would break your own GitHub Pages site
  case "$f" in CNAME|_config.yml) continue ;; esac
  cp -r "$f" "$REPO/game/"
done
echo "game files: $(ls "$REPO/game" | tr '\n' ' ')"
du -sh "$REPO/game"
find "$REPO/game" -type f -size +95M -exec echo "WARNING: bigger than GitHub's 100 MB limit:" {} \;

cd "$REPO"
if [ -n "$NO_PUSH" ]; then echo "NO_PUSH set: not committing"; exit 0; fi
echo "== 3/3  commit + push"
git add -A
git commit -m "Update NZ:P web build" || echo "(nothing changed)"
git push
echo "Done. Wait 1-3 minutes for GitHub Pages, then reopen the mini app."
