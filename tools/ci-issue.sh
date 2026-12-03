#!/usr/bin/env bash
# Signale un résultat des workflows dans une issue de T1000A : commente l'issue ouverte de même titre, sinon la crée.
#   tools/ci-issue.sh "<titre>" <fichier du message>
# Dans Actions, GH_TOKEN et GITHUB_REPOSITORY sont fournis ; à la main, le dépôt est celui du répertoire courant (gh).
set -euo pipefail
if [ $# -ne 2 ]; then
  echo "usage : $0 \"<titre>\" <fichier du message>" >&2
  exit 2
fi
title=$1 body=$2
repo=${GITHUB_REPOSITORY:-$(gh repo view --json nameWithOwner --jq .nameWithOwner)}
# Titre passé à jq comme variable (--arg) : guillemets ou barres obliques inverses ne cassent pas la recherche
num=$(gh issue list --repo "$repo" --state open --limit 100 --json number,title |
      jq -r --arg t "$title" 'map(select(.title == $t)) | first | .number // empty')
if [ -n "$num" ]; then
  gh issue comment "$num" --repo "$repo" --body-file "$body"
else
  gh issue create --repo "$repo" --title "$title" --body-file "$body"
fi
