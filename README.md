# 🧹 gh-fork-scrub

Safely list and bulk-delete forked GitHub repositories without touching repos you originally created.

## Requirements
- GitHub CLI (`gh`) authenticated
- Delete permission:
  `gh auth refresh -h github.com -s delete_repo`

## Usage

Dry run (default, safe):
`./gh-fork-scrub.sh`

Actually delete forks:
`./gh-fork-scrub.sh --apply`

## Safety
- Only lists repos where `isFork` is true.
- Dry run by default.
- Requires typing `YES` before deletion.
