# Dotfiles

Desktop configuration, themes, and wallpapers. Browser profiles, application
sessions, clipboard history, notification history, and credentials belong in
private local storage and must never be committed.

## Private configuration

The Eww weather widget reads `OPENWEATHER_API_KEY` and `WEATHER_CITY` from its
environment. The Hyprland shell weather widget uses `WEATHER_CITY`; the Python
weather widget uses `WEATHER_LOCATION_ID`. Unconfigured weather widgets stay
empty. Set these values privately in the environment of the desktop session
that launches the widgets. Do not put real credentials in tracked configuration.

Noctalia's personal city and avatar are unset, and weather is disabled by default.
Configure them locally. Vesktop themes and quick CSS are retained, but its
account settings and session data are excluded.

The root `.gitignore` permits only the reviewed configuration directories.
Review a new application's files before adding it to that list. Never force-add
ignored files. Keep downloaded web pages and personal documents out of wallpapers.

## Checks before committing

Install [Gitleaks](https://github.com/gitleaks/gitleaks), then enable the local hook:

```sh
git config core.hooksPath .githooks
sh scripts/check-sensitive-files.sh --history
gitleaks git --log-opts=--all --redact=100 --no-banner .
```

For a home-directory checkout managed with the `dotfiles` alias, configure the
hooks with `dotfiles config core.hooksPath "$HOME/.githooks"`. The commit hook
checks staged changes; the push hook and GitHub Actions scan the full history.

## After the history cleanup

Existing clones contain the old history. Re-clone, or carefully transfer local
changes onto the cleaned branch; do not merge or push an old branch back into
this repository. Removing published data cannot invalidate credentials already
copied by someone else. Revoke exposed tokens, invalidate affected sessions,
and change exposed saved passwords. See GitHub's
[sensitive-data removal guide](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository)
for remaining cached views and other copies.
