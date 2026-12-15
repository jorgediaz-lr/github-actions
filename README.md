# Github Actions for jorgediaz-lr

## Workflows
### [Sync liferay-portal fork](https://github.com/jorgediaz-lr/github-actions/blob/master/.github/workflows/sync-liferay-portal.yml)

This is a cron job, scheduled hourly, that syncs [jorgediaz-lr/liferay-portal](https://github.com/jorgediaz-lr/liferay-portal) to [liferay/liferay-portal](https://github.com/liferay/liferay-portal). GitHub can delay or skip scheduled runs, so several hours can pass between them.

After syncing, it runs [`scripts/changes.sh`](scripts/changes.sh) against the commits added since the last checked one and opens a GitHub issue (titled `Changes: <tickets>`) in `jorgediaz-lr/liferay-portal` when either of these is detected:

- **Changes in team folders:** commits that touch modules owned by `@liferay-database-infra` in [`.github/CODEOWNERS`](https://github.com/liferay/liferay-portal/blob/master/.github/CODEOWNERS).
- **`CompanyThreadLocal` usages:** commits that add or remove calls to `CompanyThreadLocal.set*`, `CompanyThreadLocal.lock`, or `CompanyThreadLocal.forEach` anywhere in the repo (test files are excluded).

The issue also lists the pull requests that sent those commits.

If there are no new commits, the check is skipped. Otherwise, [`scripts/fetch-commits.sh`](scripts/fetch-commits.sh) downloads only those commits, the files they change and `CODEOWNERS`, because a full checkout of `liferay-portal` takes about one minute.

The last checked commit is saved in [`state/liferay-portal/master`](state/liferay-portal/master), and each run starts from it. Syncing the fork manually is safe: those commits are still checked in the next run. The file is only updated after the check succeeds, so a failed run is retried from the same commit.

If that file is missing, empty, or has a commit that is not in the history of the fork's `master`, the run starts from the fork's `master` as it was before syncing, and the issue includes a warning because earlier commits may have been skipped.
