# docker-prune-sh

A small shell utility that lists and removes dangling Docker images and
stopped containers. Candidate sets are collected first, printed for review,
and only then removed after a confirmation prompt.

Run it directly from a checkout:

    bin/docker-prune --dry-run

Drop `--dry-run` to remove the listed objects, or pass `--force` in scripts
where no terminal is attached. Settings live in `config/prune.json`;
`include_volumes` also prunes unused volumes.

Exit codes: 0 clean or dry run, 1 aborted, 2 bad arguments, 3 missing docker
or unreadable config.

Tests run offline against a stub docker binary:

    tests/run-tests.sh
