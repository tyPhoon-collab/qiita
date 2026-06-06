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
