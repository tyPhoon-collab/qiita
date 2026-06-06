default:
    @just --list

init:
    qiita init

login:
    qiita login

pull:
    qiita pull

new basename:
    qiita new {{basename}}

top-tags pattern='':
    #!/usr/bin/env sh
    curl -fsSL 'https://qiita.com/api/v2/tags?page=1&per_page=100&sort=count' \
      | jq -r '.[].id' \
      | if [ -n "{{pattern}}" ]; then grep -i "{{pattern}}"; else cat; fi

top-tags-pick:
    #!/usr/bin/env sh
    curl -fsSL 'https://qiita.com/api/v2/tags?page=1&per_page=100&sort=count' \
      | jq -r '.[].id' \
      | fzf

tag-info tag:
    #!/usr/bin/env sh
    json=$(curl -fsSL "https://qiita.com/api/v2/tags/{{tag}}") || {
        echo "{{tag}} not found"
        exit 1
    }
    echo "$json" | jq -r '"\(.id) exists (items: \(.items_count), followers: \(.followers_count))"'

preview:
    qiita preview

publish:
    qiita publish --all

publish-pick:
    #!/usr/bin/env sh
    file="$(fd --type f --extension md . public | fzf)"
    [ -n "$file" ] || exit 0
    basename="$(basename "$file" .md)"
    qiita publish "$basename"
