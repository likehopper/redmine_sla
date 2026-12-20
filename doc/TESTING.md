# Testing

## Version 3.7.3 validation (issue #115, 2026-12-18 to 2026-12-20)

The behavior-changing source from merged PRs #116 and #117 passed the full
plugin suites on Redmine 5.1.12 / Ruby 3.2.11 / Rails 6.1.7.10, Redmine 6.1.4 /
Ruby 3.4.11 / Rails 7.2.3.2, and Redmine 7.0.1 / Ruby 4.0.7 / Rails 8.1.3.1,
each with a fresh PostgreSQL 17.12 test database. Core, standalone, system and
documentation suites ran in each cell: respectively 1,541 tests and 16,643,
16,619 and 17,282 assertions, with zero failures or errors and one existing
bigint-schema skip per cell. The new two-order helper regression test first
failed on 3.7.2 with the reported `column_value` error and then passed on the
fix. These runs precede the version/changelog/credit-only 3.7.3 edits.

On Redmine 7.0.4 / Ruby 4.0.10 / Rails 8.1.4.1 / PostgreSQL 17.12, with the
actual Additionals `4.8.0-main` source at `2834832b`, the core issue-list and
issue-page functional tests passed (3 tests, 64 assertions) with the 3.7.3
release candidate. The version consistency suite passed after fixture setup
(6 tests, 13 assertions), and the standalone cooperation test passed (2 tests,
10 assertions). With 3.7.2 in the same environment, the issue-column helper
failed in the Additionals/SLA call chain; with the fix, Redmine's subject,
Additionals' category and SLA respect-icon rendering all succeeded. No
MariaDB/MySQL cells, published Additionals 4.8.0 archive, or production
deployment were tested for this release.

## Version 3.7.2 validation (issue #110, 2026-12-11 to 2026-12-14)

Source: `fix/issue-110-status-order`, based on `b5ebfcc` (3.7.1) with the
changes for issue #110 (migration 031, journal order in the views and in
`sla_get_spent`, explanation order, fixtures and tests), committed afterwards
as `64bc1a4`. The test snapshot contained 881 files; its loaded-source SHA-256
was `31c82e9a538e336ca150d0c6dae7906f7bef53be234b017b93ab6fb94490d033`. Only
this report was added to that commit afterwards.

The nine-cell matrix and the upgrade test below cover that commit only. The
other 3.7.2 changes were not part of them:

- The zero-term fix of the issue SLA block was validated separately on Redmine
  7.0.1/PostgreSQL 17.12: `SlaIssueBlockTest` passed (12 tests, 107
  assertions), and its new test failed with an error 500 on the previous view.
- On the merged branch (`a4c0c02`), `SlaIssueBlockTest` and
  `SlaStatusHistoryTest` passed together on Redmine 7.0.1/PostgreSQL 17.12
  (18 tests, 123 assertions).
- The README credits and the version and release-note edits do not change SLA
  behavior.

### Issue SLA block on the release source (2026-12-14)

`SlaIssueBlockTest`, which includes the zero-term test, ran on the nine cells
with the `release/3.7.2` source at `60d50c0` (881 files, loaded-source SHA-256
`bf6c04bd7c98ca23dd351bedb3224af2bce59f25d9db8d303ed40c265ad95f26`). Each cell
used fresh migrations 001-031 and the fixture build on a disposable database,
then ran the test with seed 0. MySQL and MariaDB kept the strict SQL modes of
the matrix below.

| Redmine | Ruby | Rails | PostgreSQL 17.12 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.12 | 3.2.11 | 6.1.7.10 | 12 / 99 | 12 / 99 | 12 / 99 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 12 / 99 | 12 / 99 | 12 / 99 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 12 / 107 | 12 / 107 | 12 / 107 |

Cells record tests / assertions, with zero failures, errors or skips. The rest
of the suites were not rerun on the release source.

### Regression test against the previous SQL

The new fixture closes a bug, then makes seven status changes in one minute.
With the views and `sla_get_spent` of 3.7.1 and the new tests, the regression
tests failed on Redmine 7.0.1 on all three engines: PostgreSQL (expected 30,
got 548580), MariaDB (30 vs 0 and 90 vs 120) and MySQL (30 vs 548550). Two
status changes in one minute did not fail with the previous SQL: the databases
kept small tied groups in insertion order. This is why the fixture uses seven
changes.

### Nine-cell matrix (2026-12-11)

The nine cells used isolated disposable databases and the 3.7.0 matrix harness
(fresh migrations 001-031, fixture build, then core, standalone, Chromium system,
and documentation suites with seed 0). The plugin was copied from the frozen
source into each Redmine image; no mounted development checkout was tested.
Memory limits were set on each container, without swap.

| Redmine | Ruby | Rails | PostgreSQL 17.12 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.12 | 3.2.11 | 6.1.7.10 | 1537 / 16617 | 1537 / 16598 | 1537 / 16598 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1537 / 16593 | 1537 / 16574 | 1537 / 16574 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1537 / 17250 | 1537 / 17230 | 1537 / 17230 |

Cells record tests / assertions. Total: **13,833 tests / 151,264 assertions**,
zero failures or errors. Skips: 1 per PostgreSQL cell (the bigint-schema-only
test) and 6 per MariaDB/MySQL cell (PostgreSQL-only tests, the bigint test among
them). Each cell ran 1,388 core, 32 standalone, 39 system and 78 documentation
tests. MySQL retained `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES` and
`STRICT_ALL_TABLES`; MariaDB retained `STRICT_TRANS_TABLES` and
`STRICT_ALL_TABLES`. The complete effective modes were captured per cell in the
test runtime metadata.

The host crashed during the matrix. The Redmine 5.1.12 MariaDB and MySQL cells
had passed their core, standalone and system suites; only their documentation
suites were rerun on a new database. All other cells ran completely after the
crash. Documentation screenshots were generated by the suites but not visually
reviewed or copied into the repository.

### Upgrade from 3.7.1 (2026-12-12)

Each of the nine cells installed 3.7.1 on a new database, loaded the test
fixtures, and added synthetic issues: two 300-event histories and two pairs of
issues with tied status changes, each with a control issue whose changes are in
different minutes. It filled all caches with 3.7.1, replaced the plugin files
with the snapshot above and applied migration 031, then checked the data and
recalculated the caches.

| Redmine | PostgreSQL 17.12 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- |
| 5.1.12 | 53 / 241 | 53 / 231 | 53 / 231 |
| 6.1.4 | 53 / 241 | 53 / 231 | 53 / 231 |
| 7.0.1 | 53 / 244 | 53 / 234 | 53 / 234 |

Cells record unit tests / assertions after the upgrade (status history,
reopened issue, issue-list preload, spent cache, cache preservation and
freshness, concurrency, cache and plugin boot tests), with zero failures or
errors; 1 skip per PostgreSQL cell and 4 per MariaDB/MySQL cell. Each cell
also passed 20 data checks, with the same results on every cell:

- Migration 031 was the only new migration. It redeployed `sla_get_spent` and
  both views with the `journal_seq` column, and left `sla_get_level` unchanged.
- It deleted 6 `sla_cache_spents` rows, those of the 3 issues with tied status
  events (one test fixture and the two synthetic tie issues). The 78
  `sla_caches` rows and the 144 other `sla_cache_spents` rows were unchanged.
- After a complete recalculation, the 144 other spent times were identical to
  3.7.1.
- The issue with seven changes in one minute was wrong with 3.7.1 on every
  cell, about 121,230 to 121,320 minutes; on Redmine 7.0.1/MariaDB one of its
  two values was wrong (`[60, 121290]`). After the upgrade it gave `[30, 90]`,
  as its control issue.
- The issue with two changes in one minute was already correct with 3.7.1, by
  chance, and stayed correct.

On the first run, the three MariaDB cells failed one harness check: it compared
the stored function text with the source, but MariaDB keeps `''` escaped in that
text and MySQL does not. The check was corrected to accept both forms and the
three MariaDB cells were rerun on new databases. The six other cells passed with
the first, stricter check.

These upgrades used disposable databases. No live installation was upgraded, and
no production deployment or CI run was performed.

## Version 3.7.1 validation matrix (issue #111, 2026-12-10)

Source: `fix/issue-111-bigint`, based on `75e0e0f` with the changes
for issue #111 and the README cleanup. The test snapshot contained 880
files; its loaded-source SHA-256 was
`374dbf357f64a5f7bcf40cd06cadf79e2998b16e484aa919f23dd5c0f5acb427`.
This matrix report and the bigint-schema-only regression test below were added
afterwards. The application code is unchanged; the nine-cell matrix was not
rerun for that additional test, which skips on its original integer schemas.
The subsequent 3.7.1 version and release-note edits were not part of this
matrix; they do not change SLA behavior.
The nine cells used isolated disposable databases and the 3.7.0 matrix harness
(fresh migrations 001-030, fixture build, then core, standalone, Chromium system,
and documentation suites with seed 0). The plugin was copied from the frozen
source into each Redmine image; no mounted development checkout was tested.

| Redmine | Ruby | Rails | PostgreSQL 17.12 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.12 | 3.2.11 | 6.1.7.10 | 1533 / 16547 | 1533 / 16531 | 1533 / 16531 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1533 / 16523 | 1533 / 16507 | 1533 / 16507 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1533 / 17180 | 1533 / 17163 | 1533 / 17163 |

Cells record tests / assertions. Total: **13,797 tests / 150,652 assertions**,
zero failures or errors in the final runs, and 24 expected PostgreSQL-only
skips on MariaDB/MySQL. Each cell ran 1,384 core, 32 standalone, 39 system and
78 documentation tests. MySQL retained `ONLY_FULL_GROUP_BY`,
`STRICT_TRANS_TABLES`, and `STRICT_ALL_TABLES`; MariaDB retained
`STRICT_TRANS_TABLES` and `STRICT_ALL_TABLES`. The complete effective modes were
captured per cell in the test runtime metadata.

The first Redmine 7/PostgreSQL core run failed in the new regression test: its
`assert_equal` expected `nil`, which Rails 8 requires to be `assert_nil`. The
assertion was corrected and the entire cell passed on a new database. The
Redmine 5/6 PostgreSQL core suites were rerun with the final test source and
passed. Other completed suites used the same application code; the earlier
test assertion was skipped on MariaDB/MySQL. Documentation screenshots were
generated by the suites but not visually reviewed or copied into the repository.

An additional PostgreSQL 17/Redmine 7 upgrade check started from the 3.7.0
plugin schema, loaded fixtures, then applied migration 030 with the new source.
It passed a one-test, seven-assertion check of populated caches and preserved
all **72** cache rows while changing `sla_caches.issue_id` from `integer` to
`bigint`. The post-migration check confirmed the `bigint` function signature.
This does not prove a live upgrade or a Redmine installation whose `issues.id`
contains values above the 32-bit range. No production deployment or CI run was
performed.

### Reproduction on a real bigint issue column

An additional isolated Redmine 7.0.1/PostgreSQL 17.12 run changed the core
`issues.id` column to `bigint` after Redmine migrations and before plugin
installation. With the new plugin, fresh migrations 001-030 and the
`SlaIssueQueryPreloadTest` suite passed: **8 tests, 38 assertions, zero failures,
errors or skips**. The test verifies an actual SLA issue-list preload and cache
lookup against a bigint `issues.id` column.

The upgrade path started from the 3.7.0 plugin on the same bigint core schema.
Its original `SELECT sla_get_level(issues.id, false) ...` query reproduced
`PG::UndefinedFunction: function sla_get_level(bigint, boolean) does not exist`.
After replacing the plugin files and applying migration 030, the same targeted
suite passed: **8 tests, 38 assertions**, with `issues.id` still `bigint`.
These runs used a later frozen test snapshot than the nine-cell matrix; the
application code was identical. An attempt to create an issue above the 32-bit
ID range through Redmine 7's model failed in its nested-set handling because
another core integer field could not hold that ID; values above that range are
therefore not claimed as end-to-end validated here.

## Version 3.7.0 release matrix

Validated on **2026-11-25** in isolated local containers with disposable
databases. Source snapshot: `release/3.7.0` at `16f95f7`; the following commit
only records this matrix. Each cell checked that the loaded plugin files match
the frozen snapshot.

| Redmine | Ruby | Rails | PostgreSQL 17.12 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.12 | 3.2.11 | 6.1.7.10 | 1532 / 16540 | 1532 / 16531 | 1532 / 16531 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1532 / 16516 | 1532 / 16507 | 1532 / 16507 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1532 / 17173 | 1532 / 17163 | 1532 / 17163 |

Cells record **tests / assertions**. Total: **13,788 tests / 150,631
assertions**, zero failures or errors in the recorded runs, and 18 expected
PostgreSQL-only skips on MariaDB/MySQL. Each combination ran 1,383
unit/functional/integration/API tests, 32 standalone icon/HTML tests, 39
Chromium system tests and 78 documentation tests, in that order with seed 0,
after migrating a fresh database (migrations 001-029). Rails session SQL modes:
MySQL `ONLY_FULL_GROUP_BY, NO_AUTO_VALUE_ON_ZERO, STRICT_TRANS_TABLES,
STRICT_ALL_TABLES, NO_ZERO_IN_DATE, NO_ZERO_DATE, ERROR_FOR_DIVISION_BY_ZERO,
NO_ENGINE_SUBSTITUTION`; MariaDB `NO_AUTO_VALUE_ON_ZERO, STRICT_TRANS_TABLES,
STRICT_ALL_TABLES, ERROR_FOR_DIVISION_BY_ZERO, NO_AUTO_CREATE_USER,
NO_ENGINE_SUBSTITUTION`.

The test images were rebuilt for this matrix from the official Redmine images
(Chromium, Liberation fonts, test gem group, `pg` and `mysql2`), because the
images of the previous matrices were no longer available. Redmine 5.1.13 is no
longer published as an image, so the 5.1 cells use **5.1.12**; both lack
`ApplicationRecord`, the case the new base model class handles.

One retry: on Redmine 7.0.1/MySQL, the first system run failed once in the
intermittent `SlaIconUrlPrefixTest` (`.title-sla-settings` not found after saving
the settings under a URL mount), as in the 3.6.4 matrix. The cell was rerun on a
fresh database: the system and documentation suites passed, and the core and
standalone suites kept their first, passing run.

New regression test: `SlaAttributeLabelTest` checks that the SLA models inherit
`SlaApplicationRecord` and resolve attribute names from the Redmine core and
plugin `field_*` translations in English and French. On Redmine 6.1.4, making two
models inherit `ActiveRecord::Base` again makes its four tests fail (French
validation message "Project doit être renseigné(e)"). The documentation
screenshots of this release come from Redmine 6.1.4/PostgreSQL documentation
runs of the branch before the version bump; only the captures whose text changed
(checked by OCR and visually) were replaced. No upgrade test on a populated
database (no new migration), no production deployment and no CI execution were
performed.

## Version 3.6.4 release matrix

Validated on **2026-11-20** in isolated local containers with disposable
databases. Source snapshot: `release/3.6.4` at `ee50f59`; the two following
commits only replace the five calendar holiday list screenshots (taken from this
matrix) and record this matrix. Each cell checked that the loaded plugin files
match the frozen snapshot.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1528 / 16509 | 1528 / 16500 | 1528 / 16500 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1528 / 16485 | 1528 / 16476 | 1528 / 16476 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1528 / 17142 | 1528 / 17132 | 1528 / 17132 |

Cells record **tests / assertions**. Total: **13,752 tests / 150,352
assertions**, zero failures or errors in the recorded runs, and 18 expected
PostgreSQL-only skips on MariaDB/MySQL. Each combination ran 1,379
unit/functional/integration/API tests, 32 standalone icon/HTML tests, 39
Chromium system tests and 78 documentation tests, in that order with seed 0,
after migrating a fresh database (migrations 001-029). SQL modes are those of
the 3.6.2 matrix below.

One retry: on Redmine 7.0.1/MariaDB, the first system run failed once in the
intermittent `SlaIconUrlPrefixTest` (`.title-sla-settings` not found after saving
the settings under a URL mount; the capture shows the saved settings page). The
suite was rerun on a fresh database and passed, followed by the documentation
suite; the core and standalone suites kept their first, passing run. A first
matrix of the previous snapshot `ed59f8c` (icon fix only) also passed after the
same test failed once on Redmine 5.1.13/PostgreSQL and once on Redmine
7.0.1/PostgreSQL. This test now fails often enough to deserve a fix.

New regression tests: `SlaQueryStableOrderTest` sorts each of the ten list
queries on a column other than id and checks that the SQL ends with the row id
(removing one tie-breaker makes it fail), and pages through the calendar
holidays, whose fixtures share dates, checking order and coverage (failing on
3.6.3 code, whose default sort named a missing column). The admin menu
alignment is covered by the system icon tests: removing the new Redmine 5 rule
makes them fail (icon 20 px inside the link).

A separate, uncommitted browser probe compared the SLA admin entry with the
native "Information" entry and counted the icons of the holiday action links on
Redmine 5.1.13, 6.1.4 and 7.0.1 (PostgreSQL), with the default theme and with
rules copied from a FontAwesome-based theme. With the 3.6.3 code, Redmine 5 under
those rules indented the entry by 20 px; with the fix the entry is aligned on all
three versions. Under the font rules on Redmine 6 and 7, the theme glyph remains
next to Redmine's native icons, as it does on core links such as "New project".
No upgrade test on a populated database (no new migration), no production
deployment and no CI execution were performed.

## Version 3.6.3 release matrix

Validated on **2026-11-20** in isolated local containers with disposable
databases. Source snapshot: `release/3.6.3` at `7430297`; the following commit
only records this matrix. Each cell checked that the loaded plugin files match
the frozen snapshot.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1517 / 16463 | 1517 / 16454 | 1517 / 16454 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1517 / 16439 | 1517 / 16430 | 1517 / 16430 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1517 / 17095 | 1517 / 17085 | 1517 / 17085 |

Cells record **tests / assertions**. Total: **13,653 tests / 149,935
assertions**, zero failures or errors in the recorded runs, and 18 expected
PostgreSQL-only skips on MariaDB/MySQL. Each combination ran 1,368
unit/functional/integration/API tests, 32 standalone icon/HTML tests, 39
Chromium system tests and 78 documentation tests, in that order with seed 0,
after migrating a fresh database (migrations 001-029). SQL modes are those of
the 3.6.2 matrix below.

One retry: on Redmine 6.1.4/PostgreSQL, the first system run failed once in
`SlaIconUrlPrefixTest` (`.title-sla-settings` not found after saving the
settings under a URL mount; the capture shows the saved page). This test was
already intermittent on 3.6.0. The cell was rerun on a fresh database: its
system and documentation suites passed; core and standalone kept their first,
passing run. Redmine 7.0.1/PostgreSQL, not started before the stop, then ran in
full and passed.

New regression tests cover the Explain page for `match = false` schedules
(unit and functional, both failing on 3.6.2 code) and the response/resolution
results of the EXAMPLE-05 scenarios (documentation). The committed issue
screenshots and EXAMPLE-05 explanations come from a Redmine 6.1.4/PostgreSQL
documentation run of this source and were compared visually with the previous
ones. No upgrade test on a populated database (no new migration), no
production deployment and no CI execution were performed.

## Version 3.6.2 release matrix

Validated on **2026-11-20** in isolated local containers with disposable
databases. Source snapshot: `release/3.6.2` at `560b527` (merge of `main`
3.6.1 into `develop/3.6.1`); the following commit only records this matrix.
Each cell checked that the loaded plugin files match the frozen snapshot.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1514 / 16432 | 1514 / 16423 | 1514 / 16423 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1514 / 16408 | 1514 / 16399 | 1514 / 16399 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1514 / 17060 | 1514 / 17050 | 1514 / 17050 |

Cells record **tests / assertions**. Total: **13,626 tests / 149,644
assertions**, zero failures or errors, and 18 expected PostgreSQL-only skips
on MariaDB/MySQL. Each combination ran 1,365 unit/functional/integration/API
tests, 32 standalone icon/HTML tests, 39 Chromium system tests and 78
documentation tests, in that order with seed 0, after migrating a fresh
database (migrations 001-029). MySQL ran with `ONLY_FULL_GROUP_BY`,
`STRICT_TRANS_TABLES`, `STRICT_ALL_TABLES`, `NO_ZERO_IN_DATE`, `NO_ZERO_DATE`
and `ERROR_FOR_DIVISION_BY_ZERO`; MariaDB ran with `STRICT_TRANS_TABLES` and
`STRICT_ALL_TABLES` and is reported separately. Every suite passed on its first
run; no retry was needed.

The merge keeps the 3.6.1 `issue_priority_patch.rb` / `IssuePriorityPatch`
naming. The boot regressions (explicit eager load and `zeitwerk:check` in
fresh Rails processes) pass on every cell. Documentation tests generated 2,628
captures outside the repository; they were not reviewed for this release. No
upgrade test from 3.6.1 on a populated database, no production deployment and
no CI execution were performed.

## Version 3.6.2 pre-release: issue-list preload corrections

Validated on **2026-11-19** in isolated, disposable Docker databases with
Redmine 6.1.4, Ruby 3.4.11 and Rails 7.2.3.2, against a frozen copy of the
working tree that became this branch's commit, apart from this section
(source fingerprint, sorted per-file SHA-256 map:
`08b41d890a5cfae1f165338a2d1c1cd85003d8853e9673d206bef39829024089`).
The corrections preload SLA caches for SLA respect columns and SLA level
grouping, skip rows whose project hides SLA values and evaluate the page in a
fixed issue order. They also move one SQL comment, without changing the
function logic.

| Engine | Tests | Assertions | Failures / errors | Skips |
| --- | ---: | ---: | ---: | ---: |
| PostgreSQL 17.7 | 1363 | 15013 | 0 / 0 | 0 |
| MariaDB 10.11.19 | 1363 | 15004 | 0 / 0 | 3 |
| MySQL 8.0.46, strict modes | 1363 | 15004 | 0 / 0 | 3 |

The runs cover the unit, functional and integration suites, migrated from an
empty database. MySQL retained `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES`,
`STRICT_ALL_TABLES`, `NO_ZERO_IN_DATE`, `NO_ZERO_DATE` and
`ERROR_FOR_DIVISION_BY_ZERO`. Standalone, system and documentation suites,
Redmine 5.1/7.0 and concurrent-load behavior were not run for these
corrections. This targeted run does not replace a release matrix.

## Version 3.6.2 pre-release: full Redmine/database performance matrix

Measured on **2026-11-18** in isolated Docker databases using the working-tree
plugin (base commit `1df41ce`, source fingerprint
`8d7e63edcb6c223c91880b3382fba70e07f80940c5ba1776c4bf97c95335e2f1`):

| Redmine | Ruby | Rails | PostgreSQL | MariaDB | MySQL (strict) |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 17.7 | 10.11.19 | 8.0.46 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 17.7 | 10.11.19 | 8.0.46 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 17.7 | 10.11.19 | 8.0.46 |

All **nine combinations** passed both benchmarks: 234 SQL correctness
assertions and 157 issue-list assertions per combination, **3,519 assertions
total**, with no failures, errors or skips. The SQL test measured 30 scenarios
per cell (full/incremental spent calculation, spent-cache hits, and forced/
cached level selection), with two warmups and ten timed samples. Spent totals
were checked against an independent oracle. The issue-list test used 1,000
synthetic issues and page sizes 1, 25 and 100, measuring both absent and
populated SLA caches. It verified one grouped level-evaluation query and one
grouped cache-row query per page at every size and on all nine combinations.
The list timing covers query data loading and SLA-level access, not HTTP
rendering.

For the five-year, 1,001-status-change full recalculation, median timings were
**0.288–0.523 s on PostgreSQL**, **3.965–4.112 s on MariaDB**, and
**0.470–0.502 s on MySQL**. The MariaDB full-recalculation cost is a clear
follow-up for SQL-plan and procedure review. For a 25-issue page, measured
IssueQuery load plus SLA-level access was **29–43 ms cold** and **12–19 ms
warm** across the matrix. The timings are local warm-cache observations, not
production latency or throughput guarantees; this run measures the current
working tree and is not a before/after comparison across all nine combinations.

The detailed per-cell timings, raw samples, logs, exact source fingerprint and
Docker image IDs are retained locally with the campaign and are not published.
These measurements do not replace the full functional compatibility suite.
They predate the later preload corrections (SLA respect columns, SLA level
grouping, rows hidden by SLA visibility and a fixed evaluation order), which
are validated separately below.

## Version 3.6.2 pre-release: history-date calculation benchmark

Measured on **2026-11-15** in isolated local databases, using Redmine 6.1.4,
Ruby 3.4.11 and Rails 7.2.3.2. Source: base `1df41ce` plus the working-tree
history-date normalization change and migration 029. SQL source SHA-256:

- PostgreSQL: `2cd3c455c45960a7bcc9b860aa71a1622dcf12f5bee9e7ef96818383607c926a`.
- MariaDB/MySQL: `c1a5a7a1a7fda2203c5f1f1cc1e8d27ab0b1b5fce9feb52a646f5ae89903ff3f`.

The targeted paired workload updates the final hour of a closed, five-year-old
issue with 1,001 synthetic status journal entries, an all-day calendar, no
holidays and UTC dates. Both original and candidate function bodies remain
deployed under temporary names, preserving their cached execution plans.
Twelve warm calls per variant precede ten measured alternating pairs. Cache
preparation is outside the timer; every persisted total, including warm-up
calls, is checked against the independent `days * 1440` oracle. Each engine's
paired profiler passed 72 assertions, including the separate initial-row check.

| Engine | Original median | Candidate median | Faster candidate pairs |
| --- | ---: | ---: | ---: |
| PostgreSQL 17.7 | 113.288 ms | 34.961 ms | 10 / 10 |
| MariaDB 10.11.19 | 299.725 ms | 57.942 ms | 10 / 10 |

These are warm-cache, driver-round-trip timings on a non-dedicated machine, not
production latency or throughput guarantees. Separate sequential runs showed
large changes even in untouched cache-hit and level-selection paths; their
percentages alone are not reliable evidence of a code gain. Raw samples and
before/after core-query plans are retained with the local benchmark artifact.
The retained change normalizes the issue bounds once per calculation; initial
row-limit experiments were not retained because their local gains did not
establish a whole-function improvement.

The synthetic dense history repeats the same counted status until closing.
It isolates history-processing cost, without representing real pause/resume
frequencies. The complete recalculation's calendar/history join remains a
separate performance concern. MySQL performance, production deployment,
browser behavior and the Redmine 5/7 matrix are outside these measurements.


Final unit validation on this exact SQL source:

| Engine | Tests | Assertions | Failures / errors | Expected skips |
| --- | ---: | ---: | ---: | ---: |
| PostgreSQL 17.7 | 333 | 3304 | 0 / 0 | 0 |
| MariaDB 10.11.19 | 333 | 3295 | 0 / 0 | 3 |
| MySQL 8.0.46, strict modes | 333 | 3295 | 0 / 0 | 3 |

The three skips on each MySQL-family engine are PostgreSQL-only migration
checks. New [history tests](../test/unit/sla_status_history_test.rb) cover
unrelated notes, absent status history, absent journals and a non-UTC calendar.
Each PostgreSQL/MariaDB sequential benchmark also passed 234 assertions across
30 scenarios, with ten retained samples per scenario. These unit and benchmark
runs do not replace the complete release matrix below.


## Version 3.6.2 pre-release: complete history-date validation matrix

Validated on **2026-11-15** against a frozen copy of base `1df41ce` plus the
history-date SQL optimization, migration 029, history regression tests and the
documentation-priority fixture correction. The SQL hashes are those recorded
above. Source fingerprint (sorted per-file SHA-256 map):
`7bb30e9f61f2e7568dfd831e3a089dc784bae406812c36dfe12c68b457f30fd1`.
Concurrent issue-query/cache-preloading changes in the working tree were
excluded; this matrix does not validate those changes.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1506 / 16401 | 1506 / 16392 | 1506 / 16392 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1506 / 16377 | 1506 / 16368 | 1506 / 16368 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1506 / 17029 | 1506 / 17019 | 1506 / 17019 |

Cells record **tests / assertions**. Total: **13,554 tests / 149,365
assertions**, zero failures or errors in the final runs, and **18 expected
PostgreSQL-only migration skips**. Every cell ran 1,357 unit/functional/
integration/API tests, 32 standalone tests, 39 Chromium system tests and all
78 documentation tests, including EXAMPLE-06. MySQL retained
`ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES`, `STRICT_ALL_TABLES`,
`NO_ZERO_IN_DATE`, `NO_ZERO_DATE` and `ERROR_FOR_DIVISION_BY_ZERO`.

The full documentation suite exposed unstable native-priority IDs in
EXAMPLE-06 on MariaDB/MySQL: core fixtures reload between steps, and their
AUTO_INCREMENT sequence does not restore the IDs referenced by earlier terms.
The failure also reproduced with the original SQL. The example now supplies
stable priority IDs. All nine final documentation runs pass.

On Redmine 5/MySQL, the first system run failed once in the known URL-prefix
icon test while waiting for `.title-sla-settings`. The complete system suite
then passed on a fresh isolated setup (39 tests / 668 assertions); both logs
are retained. The table records the passing run, not an automatic retry.

Each cell generated 292 documentation captures (2,628 total) outside the
repository. The MariaDB EXAMPLE-06 urgent-ticket capture was visually checked;
this is not a full manual or pixel-by-pixel screenshot review. Both dedicated
test environments were stopped after validation. No production deployment
or CI execution was performed.

## Version 3.6.1 release matrix

Validated on **2026-11-12** in isolated local containers. Source snapshot:
`hotfix/3.6.1-issue-102` at `5e8af58`; the following commit only records this
matrix.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1431 / 15795 | 1431 / 15786 | 1431 / 15786 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1503 / 16371 | 1431 / 15762 | 1431 / 15762 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1431 / 16423 | 1431 / 16413 | 1431 / 16413 |

Cells record **tests / assertions**. Total: **12,951 tests / 144,511
assertions**, zero failures or errors, and 18 expected PostgreSQL-only skips.
Each combination ran 1,356 unit/functional/integration/API tests, 39 Chromium
system tests, 30 standalone icon/HTML tests and 6 role/project documentation
tests. Redmine 6/PostgreSQL ran all 78 documentation tests instead. MySQL ran
with `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES`, `STRICT_ALL_TABLES`,
`NO_ZERO_IN_DATE`, `NO_ZERO_DATE` and `ERROR_FOR_DIVISION_BY_ZERO`; MariaDB ran
with `STRICT_TRANS_TABLES` and `STRICT_ALL_TABLES` and is reported separately.

Before the fix, both new boot regressions failed against 3.6.0 with
`uninitialized constant RedmineSla::Patches::IssuePriorityPatch`. The fixed
source explicitly eager loads the plugin and runs `zeitwerk:check` in separate
fresh Rails processes. Both checks pass on every matrix cell, as does a final
runtime eager load. This release introduces no migration. No production
deployment was performed.

## Version 3.6.0 release matrix

Validated on **2026-11-11** in isolated local containers. Source snapshot:
`fix/release-3.6.0-review` at `2fdfaa8`; the following commit only records
this matrix.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1429 / 15793 | 1429 / 15784 | 1429 / 15784 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1501 / 16369 | 1429 / 15760 | 1429 / 15760 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1429 / 16421 | 1429 / 16411 | 1429 / 16411 |

Cells record **tests / assertions**. Total: **12,933 tests / 144,493
assertions**, zero failures or errors, and 18 expected PostgreSQL-only skips.
Each combination ran 1,354 unit/functional/integration/API tests in one
process, 39 Chromium system tests, 30 standalone icon/HTML tests and 6
role/project documentation tests. Redmine 6/PostgreSQL ran all 78
documentation tests instead, including EXAMPLE-06. MySQL ran with
`ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES`, `NO_ZERO_IN_DATE`, `NO_ZERO_DATE`
and `ERROR_FOR_DIVISION_BY_ZERO`; MariaDB and MySQL results are reported
separately.

On Redmine 6/MariaDB, the first system run failed once in
`SlaIconUrlPrefixTest` (`.title-sla-settings` not found under the URL mount),
the known timing failure under parallel load. The test then passed three times
alone and the whole system suite passed (39 tests / 464 assertions); the table
records that passing run.

Upgrade from 3.5.2 (tag `v3.5.2`) was checked on the nine combinations with a
populated database: fixtures, 72 SLA caches, one issue moved to a native
priority without terms and one issue whose custom-field priority has no term.
Migration 028 deleted exactly those two caches and kept the other 70; the
changelog query listed the same two issues before the upgrade; both issues have
no SLA after recalculation. The priority-selection and cache-invalidation unit
tests then passed on the upgraded schema (71 tests per combination).

The 292 documentation screenshots regenerated on Redmine 6.1.4/PostgreSQL were
compared pixel by pixel with the committed images. Project-list and settings
captures are identical. Example captures differ only in dynamic data (issue
numbers, current dates and elapsed minutes), so they were not replaced.

Validation used isolated test data; no production deployment or representative
performance benchmark was performed.

## Version 3.5.2 release matrix

Validated on **2026-11-11** in isolated local containers. Source snapshot:
`release/3.5.2` at `907a43a`; the following commit only records this matrix.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1403 / 15518 | 1403 / 15515 | 1403 / 15515 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1463 / 16035 | 1403 / 15491 | 1403 / 15491 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1403 / 16145 | 1403 / 16142 | 1403 / 16142 |

Cells record **tests / assertions**. Total: **12,687 tests / 141,994
assertions**, zero failures or errors, and 12 expected PostgreSQL-only skips.
Each combination ran 1,328 unit/functional/integration/API tests, 39 Chromium
system tests, 30 standalone icon/HTML tests and 6 role/project documentation
tests. Redmine 6/PostgreSQL ran all 66 documentation tests instead.

The regression coverage opens the spent list with a `project_id`, checks its
project-scoped rows, purge link and filter/CSV forms, submits the CSV export,
and checks the refresh, destroy and purge redirects. It also retains the SLA
visibility query-count regression merged from `main`. MySQL ran with
`ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES` and `STRICT_ALL_TABLES`; MariaDB and
MySQL results are reported separately.

The Redmine 7/MySQL database was recreated before its final successful run
because its first run contained stale cache rows and time-entry primary keys.
The stale `db/schema.rb` was excluded during recreation so plugin migrations
could rebuild the SQL functions and views. This was an environment preparation
failure, not an application assertion failure.

All 251 generated documentation screenshots were refreshed on Redmine
6.1.4/PostgreSQL. The permission and project-list captures are pixel-identical
to the committed images. Representative project-list, permission and SLA
explanation captures were visually reviewed without rendering or error-page
problems. Historical example captures with dynamic data differences were not
replaced because this release does not change those documented workflows.

There is no migration relative to 3.5.1. Validation used isolated test data;
no production deployment or representative performance benchmark was
performed.

## Version 3.5.0 release matrix

Validated on **2026-11-09** with the isolated runner and commands of the 3.4.0
matrix below. Source snapshot: `release/3.5.0` at `f368d49`.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1205 / 7443 | 1205 / 7440 | 1205 / 7440 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1265 / 7880 | 1205 / 7336 | 1205 / 7336 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1205 / 7893 | 1205 / 7890 | 1205 / 7890 |

Cells record **tests / assertions**. Total: **10,905 tests / 68,548 assertions**,
zero failures or errors, 12 expected PostgreSQL-only skips. Each combination ran
295 unit, 477 functional, 358 integration/API, 39 Chromium system and 30
standalone tests, plus 6 role/project documentation tests (all 66 on Redmine
6/PostgreSQL). The seven new functional tests cover the project SLA tab for
each permission combination and with the SLA module disabled. MySQL ran with
`ONLY_FULL_GROUP_BY` and `STRICT_TRANS_TABLES`. The documentation screenshots
regenerated on Redmine 6/PostgreSQL are identical to the committed ones.

**Upgrade from 3.4.2** (tag `v3.4.2`) on the nine combinations: no new
migration (latest 027); caches, spent rows and views unchanged after
`redmine:plugins:migrate` and `update_sla scope=all`.

## Version 3.4.2 release matrix

Validated on **2026-11-08** with the isolated runner and commands of the 3.4.0
matrix below. Source snapshot: `release/3.4.2` at `4f7e29b`.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1198 / 7430 | 1198 / 7427 | 1198 / 7427 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1258 / 7867 | 1198 / 7323 | 1198 / 7323 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1198 / 7880 | 1198 / 7877 | 1198 / 7877 |

Cells record **tests / assertions**. Total: **10,842 tests / 68,431 assertions**,
zero failures or errors, 12 expected PostgreSQL-only skips. Each combination ran
295 unit, 470 functional, 358 integration/API, 39 Chromium system and 30
standalone tests, plus 6 role/project documentation tests (all 66 on Redmine
6/PostgreSQL). Functional and integration counts are identical to 3.4.1; the
six new unit tests cover the shared default query selection.

**Upgrade from 3.4.1** (tag `v3.4.1`) on the nine combinations: no new
migration (latest 027); caches, spent rows and views unchanged after
`redmine:plugins:migrate` and `update_sla scope=all`.

## Version 3.4.1 release matrix

Validated on **2026-11-08** with the isolated runner and commands of the 3.4.0
matrix below (same images, database versions and SQL modes). Source snapshot:
`release/3.4.1` at `8be3bc4`.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1192 / 7419 | 1192 / 7416 | 1192 / 7416 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1252 / 7856 | 1192 / 7312 | 1192 / 7312 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1192 / 7869 | 1192 / 7866 | 1192 / 7866 |

Cells record **tests / assertions**. Total: **10,788 tests / 68,332 assertions**,
zero failures or errors, 12 expected PostgreSQL-only skips. Each combination ran
289 unit, 470 functional, 358 integration/API, 39 Chromium system and 30
standalone tests, plus 6 role/project documentation tests (all 66 on Redmine
6/PostgreSQL).

**Upgrade from 3.4.0** (tag `v3.4.0`) on the nine combinations: migration 027
applied; the 72 caches, 138 spent rows (18,455 minutes) and the
`sla_view_roll_statuses` view (397 rows) were unchanged after migration and
after `update_sla scope=all`.

New regression tests failed on 3.4.0 before the fixes: inactive priorities on
the three databases, and the level tie on PostgreSQL (level 11 chosen instead of
1; MariaDB and MySQL happened to return the lowest id). The adapter test checks
that local names use `nagerholidays.com`; a live call with the adapter returned
204 countries and 11 French public holidays for 2028 in English and local
names.

## Version 3.4.0 release matrix

Validated on **2026-11-07 and 2026-11-08** in isolated local containers, one
fresh database per suite, with no shared instance or production deployment.
Source snapshot: `release/3.4.0` at `4482c94` (icon sets, time zone parsing and
spent-time fixes). The system suites of Redmine 6 and 7 were rerun on `0453e41`,
which only changes `test/system/sla_icon_url_prefix_test.rb` (see below).

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1189 / 7409 | 1189 / 7406 | 1189 / 7406 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1249 / 7846 | 1189 / 7302 | 1189 / 7302 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1189 / 7859 | 1189 / 7856 | 1189 / 7856 |

Cells record **tests / assertions**. Total: **10,761 tests / 68,242 assertions**,
zero failures or errors, 12 expected skips (the two PostgreSQL-specific tests on
each MariaDB/MySQL combination). Each combination ran 286 unit, 470 functional,
358 integration/API, 39 Chromium system and 30 standalone icon/HTML tests, plus
6 role/project documentation tests; Redmine 6/PostgreSQL ran all 66
documentation tests instead.

Rails session SQL modes, as measured: MySQL `ONLY_FULL_GROUP_BY,
NO_AUTO_VALUE_ON_ZERO, STRICT_TRANS_TABLES, STRICT_ALL_TABLES, NO_ZERO_IN_DATE,
NO_ZERO_DATE, ERROR_FOR_DIVISION_BY_ZERO, NO_ENGINE_SUBSTITUTION`; MariaDB
`NO_AUTO_VALUE_ON_ZERO, STRICT_TRANS_TABLES, STRICT_ALL_TABLES,
ERROR_FOR_DIVISION_BY_ZERO, NO_AUTO_CREATE_USER, NO_ENGINE_SUBSTITUTION`.

**Upgrade from 3.3.4**, on each of the nine combinations: migrate a database with
3.3.4 (migration 024), load the fixtures and run `update_sla scope=all`, replace
the plugin with 3.4.0 and run `redmine:plugins:migrate`. Migrations 025 and 026
applied; the 72 SLA caches, 138 spent rows (18,455 minutes) and the
`sla_view_roll_statuses` view (397 rows) were unchanged after migration and after
a new `update_sla scope=all`.

New regression tests reproduce each fix before it: concurrent spent time
(180 instead of 90), refresh (999 kept instead of 90), counted statuses and
tracker mappings (caches left or recalculated in the request) and time zones
(`America/New_York` failing on PostgreSQL and NULL on MariaDB/MySQL,
`Etc/GMT+12` read as `Etc/GMT`). They failed on the previous code on the three
databases and pass with the fixes.

Notes on the runs:

- The first Redmine 7/PostgreSQL system run had intermittent context-menu
  failures. They came from `sla_icon_url_prefix_test.rb`, which left importmap
  module URLs cached with its `/redmine` prefix: the importmap cache sweeper only
  exists when classes reload. With seed 30488 the suite failed 7 tests with that
  file and none without it. `0453e41` clears the map directly; seeds 30488 and
  14243 then pass, and the six Redmine 6/7 system suites were rerun green.
- One Redmine 6/MySQL system run failed the URL-prefix test once while two
  browsers ran in parallel. Its seed (26232) passed three times on replay, with
  the old and new test file: a timing failure under load, not an order
  dependency.
- Rails 8.1 loads `db/schema.rb` when `db:migrate` creates a database. The
  isolated runner deletes that file before each fresh database so a schema dumped
  by a previous run does not hide the plugin migrations. Redmine upgrades migrate
  an existing database and are not affected.

Commands, from the Redmine root with `RAILS_ENV=test`, automatic test schema
loading disabled (`config.active_record.maintain_test_schema = false`) and
`GOOGLE_CHROME_OPTS_ARGS=headless,disable-gpu,no-sandbox,disable-dev-shm-usage`:

```sh
bundle exec rake db:drop db:create db:migrate redmine:plugins:migrate
bundle exec rake redmine:plugins:redmine_sla:build_fixture
bundle exec rails test plugins/redmine_sla/test/unit   # also functional, integration
bundle exec ruby -Itest -e 'files, options = ARGV.partition { |a| a.end_with?(".rb") }; ARGV.replace(options); files.each { |path| require File.expand_path(path) }' plugins/redmine_sla/test/system/*_test.rb
```

The Rake test tasks (`redmine:plugins:test:*`) reload `db/schema.rb` and drop the
plugin's SQL functions and views; use the commands above. Regenerated the two
locale screenshots, which now show the time zone note.

## Icon manifest review follow-up (2026-11-06)

After the full matrix below, manifest loading was hardened and size keys were
normalized. Targeted checks on the updated files passed in the existing isolated
PostgreSQL 17.7 installations:

| Redmine | Catalogue | HTML rendering | Chromium workflows and URL mount |
| --- | --- | --- | --- |
| 5.1.13 | 12 / 179 | 14 / 87 | 3 / 402 |
| 6.1.4 | 12 / 179 | 14 / 87 | 3 / 202 |
| 7.0.1 | 12 / 179 | 14 / 87 | 3 / 204 |

Cells record tests / assertions: **87 tests / 1,606 assertions**, zero failures,
errors or skips. The catalogue tests reject invalid YAML, empty manifests,
unsupported formats, malformed credits and invalid/duplicate sizes, while quoted
integer sizes resolve correctly and valid sets remain available.

The browser tests exercise both sets through settings and native views, plus a
real Rack mount under `/redmine`: login, settings submission, SLA views, asset URL
prefixes, HTTP responses, sprite symbols and loaded raster images. Importmap's
URL cache is cleared when changing mounts to isolate the test from other cases.
The standalone HTML tests now use Rails' actual `relative_url_root` configuration
instead of overriding `image_path`.

Run from the Redmine root with `RAILS_ENV=test` in the prepared test installation:

```sh
bundle exec ruby plugins/redmine_sla/test/standalone/icon_set_test.rb
bundle exec ruby plugins/redmine_sla/test/standalone/sla_icons_helper_test.rb
bundle exec ruby -Itest -e 'ARGV.each { |path| require File.expand_path(path) }' plugins/redmine_sla/test/system/sla_icon_sets_test.rb plugins/redmine_sla/test/system/sla_icon_url_prefix_test.rb
```

SHA-256 over the four changed Ruby files (path, NUL, contents, NUL, in the order
`icon_set.rb`, `icon_set_test.rb`, `sla_icons_helper_test.rb`,
`sla_icon_url_prefix_test.rb`): `e7a3450e5be002a7799a194e12a697aa589cdc00d00646635ca8e385a1589815`.
The full nine-cell matrix below predates this follow-up and was not rerun for
these corrections. No production deployment or publication occurred.

## Unreleased: configurable icon sets (initial matrix)

Validated on **2026-11-06** on the integration snapshot identified below, in isolated
containers and freshly migrated databases. Cells record **tests / assertions**.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 strict | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1165 / 7012 | 1165 / 7009 | 1165 / 7009 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1225 / 7649 | 1165 / 7105 | 1165 / 7105 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1165 / 7660 | 1165 / 7657 | 1165 / 7657 |

Total: **10,545 tests / 65,863 assertions / 0 failures / 0 errors**. The 12 expected
migration skips are the two PostgreSQL-specific migration tests on each
MariaDB/MySQL combination. MySQL sessions retain `ONLY_FULL_GROUP_BY`,
`STRICT_TRANS_TABLES` and `STRICT_ALL_TABLES`. MariaDB uses strict mode without
`ONLY_FULL_GROUP_BY`.

Each combination ran 1,097 unit/functional/integration/API tests, 37 Chromium
system tests, 25 standalone icon/HTML tests and 6 role/project documentation
tests. Redmine 6/PostgreSQL ran all 66 documentation tests instead.

Image regression coverage includes asset selection and immutable resolved assets,
size variants, missing-role fallbacks, custom file/sprite sets, HTML escaping,
credits, native menu/project markers, distinct header icons and selector-only
symbols. Browser tests fetch the actual image/SVG assets. Native sorting, exports
and permission-aware project markers are covered as well.

The validation databases were migrated explicitly with SQL routines/views intact;
automatic test-schema loading was disabled after Rails initialization. The isolated
MySQL server allowed stored-function creation (`log_bin_trust_function_creators=1`).
These environment settings are not plugin configuration changes.

All **251 existing documentation screenshots** were regenerated on Redmine 6.1.4,
with **14 new icon-set illustrations**. The README issue image was refreshed.
The reference capture environment includes DejaVu Sans and FreeSerif fallback fonts.
The 151 local Markdown image references were checked; none are missing.

Implementation, asset and test-input snapshot SHA-256:
`e75fb3e6ad24c21a0b35b59e976138aa6718f757fecda3914cbfecaa682e121b`.

No merge, tag, release or production deployment. Historical results below describe
their own snapshots.

## Version 3.3.3 issue SLA block for configured trackers

Validated on **2026-10-25** in isolated local test containers, after integrating
release 3.3.2 and regenerating fixtures for each database:

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1135 / 6627 | 1135 / 6624 | 1135 / 6624 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1195 / 7264 | 1135 / 6720 | 1135 / 6720 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1135 / 7274 | 1135 / 7271 | 1135 / 7271 |

Each combination ran **266 unit, 470 functional, 358 integration/API and
35 Chromium system tests**, plus **6 role/project documentation tests**.
Redmine 6.1/PostgreSQL ran all **66 documentation tests** instead.
Total: **10,275 tests / 62,395 assertions**, zero failures/errors
and 12 expected migration skips (3.1.2/3.1.3 on MariaDB/MySQL). Cells record
tests / assertions. MySQL retains `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES`
and `STRICT_ALL_TABLES`; MariaDB uses strict mode without `ONLY_FULL_GROUP_BY`.

Eight integration tests cover the issue block: unassigned trackers for admins
and managers, assignments in another project, denied view access, disabled
modules, assigned SLAs with no matching level, and read-only level display.
They also check that hidden blocks skip assignment queries and/or cache
calculation. The two unassigned-tracker regressions fail without the fix.
The no-matching-level cases use real assignments and database calculation.

No new migration, production deployment or representative performance benchmark.
Historical results below remain separate validations of their respective versions.

## Version 3.3.2 fixtures for a project without SLA

Validated on **2026-10-25** in isolated local test containers, after integrating
release 3.3.1 and regenerating fixtures for each database:

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1127 / 6570 | 1127 / 6567 | 1127 / 6567 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1187 / 7207 | 1127 / 6663 | 1127 / 6663 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1127 / 7216 | 1127 / 7213 | 1127 / 7213 |

Each combination ran **266 unit, 470 functional, 350 integration/API and
35 Chromium system tests**, plus **6 role/project documentation tests**.
Redmine 6.1/PostgreSQL ran all **66 documentation tests** instead.
Total: **10,203 tests / 61,879 assertions**, zero failures/errors
and 12 expected migration skips (3.1.2/3.1.3 on MariaDB/MySQL). Cells record
tests / assertions. MySQL retains `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES`
and `STRICT_ALL_TABLES`; MariaDB uses strict mode without `ONLY_FULL_GROUP_BY`.

The new tests validate every generated time entry with Redmine's model, check
work recorded 30 minutes before every journal transition (including reopening),
and use generated records in native queries with and without SLA. The missing
reopening-entry regression fails before the correction. Selected records are
created inside test transactions; other suites keep their own time-entry data.
The original empty project remains, and the additional non-SLA project contains
one issue and supports time tracking. Project-list screenshots are refreshed.
Separate Redmine 6.1/7 MySQL CLI checks confirm unchanged default output,
UTC timestamp conversion with the source work date preserved, and reproducible
generation. The four new tests also passed a final 6.1/MySQL recheck.

No new migration, production behavior or deployment. Historical results below
remain separate validations of their respective versions.

## Version 3.3.1 roles and permissions documentation

Validated on **2026-10-25** in isolated local test containers, after integrating
release 3.3.0. This release changes documentation, screenshots and tests only.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 738 / 2949 | 738 / 2946 | 738 / 2946 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 798 / 3516 | 738 / 2972 | 738 / 2972 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 738 / 3071 | 738 / 3068 | 738 / 3068 |

Each combination ran **262 unit and 470 functional tests**, plus **6 Chromium
documentation tests** for roles and project lists. Redmine 6.1/PostgreSQL ran
all **66 documentation tests** instead. Total: **6,702 tests /
27,508 assertions**, zero failures/errors and 12 expected migration
skips (3.1.2/3.1.3 on MariaDB/MySQL). Cells record tests / assertions.
MySQL retains `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES` and
`STRICT_ALL_TABLES`; MariaDB uses strict mode without `ONLY_FULL_GROUP_BY`.

The standalone roles test checks the granted and unchecked permissions for
Manager, Resolver and Reporter, verifies the Manager form, and captures both
native role screens once. A negative test refuses role administration and the
permissions report to a project manager. Existing functional tests cover the
project-scoped read/manage access documented in the guide.

API and general system suites were not repeated for this documentation release;
the full 3.3.0 matrix remains documented separately below. No migration or
production deployment.

## Version 3.3.0 public holiday import

Validated on **2026-10-24**, after integrating main's corrections, in isolated
local test containers (final Redmine 5.1/PostgreSQL unit and holiday-browser
recheck on **2026-10-25**):

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1181 / 6333 | 1181 / 6330 | 1181 / 6330 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1181 / 6429 | 1181 / 6426 | 1181 / 6426 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1181 / 6979 | 1181 / 6976 | 1181 / 6976 |

Each combination ran **262 unit, 470 functional, 350 integration/API,
35 Chromium system and 64 documentation tests**: **10,629 tests /
59,205 assertions**, zero failures or errors. Cells record tests /
assertions. The 12 expected skips are the two migration unit tests for 3.1.2
and 3.1.3 on MariaDB/MySQL. MySQL retains `ONLY_FULL_GROUP_BY`,
`STRICT_TRANS_TABLES` and `STRICT_ALL_TABLES`; MariaDB uses strict mode without
`ONLY_FULL_GROUP_BY`.

Coverage includes API v4 normalization, malformed names/regions/types/countries,
HTTP/network/JSON errors, previews without writes, repeated and atomic imports,
signed/expired previews, invalid selections, access control and the browser form.
The malformed-name regression fails against the original API v3 implementation.
Initial 6.1/7 unit runs exposed core fixtures loaded by a boot test; disabling
its unused fixtures fixes the isolation, and the final matrix passes.

All holiday calls in the suites are stubbed. Separate read-only live API v4
checks on 2026-10-24 returned 204 countries and normalized France (11 holidays), Germany
(19, including 10 regional entries) and the USA (13, including 3 regional
entries) for 2026. API v4 supplies holiday names in English.

No new migration, production deployment or representative performance benchmark.
Historical results below remain validations of their respective versions.

## Version 3.2.0 projects with SLA in project lists

After integrating main's cache corrections on **2026-10-24**, all nine
combinations reran **250 unit, 461 functional and 4 project-list documentation
tests**: **6,435 tests / 25,350 assertions**, zero failures or errors and
12 expected migration skips. The full five-suite matrix below predates that
integration; API, general system and the other documentation tests were not
repeated afterwards.

Validated on **2026-10-24** in isolated local test containers:

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1149 / 6072 | 1149 / 6069 | 1149 / 6069 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1149 / 6152 | 1149 / 6149 | 1149 / 6149 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1149 / 6685 | 1149 / 6682 | 1149 / 6682 |

Each combination ran **241 unit, 461 functional, 350 integration/API,
33 Chromium system and 64 documentation tests**, with zero failures or
errors: **10,341 tests** across the matrix. Cells record tests / assertions.
The two migration unit tests skipped by design on MariaDB and MySQL are
those of 3.1.2 and 3.1.3. MySQL retained `ONLY_FULL_GROUP_BY`,
`STRICT_TRANS_TABLES` and `STRICT_ALL_TABLES` in the Rails session.
MariaDB uses `STRICT_TRANS_TABLES` without `ONLY_FULL_GROUP_BY`; enabling
that mode fails existing calculation and grouped-query tests.

Regression coverage checks, for each profile, the SLA column, the filter
values and results, the board icon and administration access in the project
lists: administrator, View and Manage SLA, View SLA only, Manage SLA only, no
SLA permission, non-member, anonymous, mixed project permissions, and SLA
module disabled. Unit tests cover distinct SLAs sorted by name in the column,
filters with and without SLA, unassigned SLAs in filter values, preloading
and the board CSS class. Query regressions check a fixed number of SLA queries
for one or five projects in both displays, and no assignment or module lookups for
users without SLA access. Both performance regressions failed on the original
3.2.0 code before the fixes. The documentation test checks each profile in
Chromium and generates the screenshots of [Projects with SLA](PROJECT_LISTS.md).

This release introduces no migration. These results cover the exact versions
above. No production deployment or representative performance benchmark was
performed. Historical results below remain separate validations of their
respective versions.

## Version 3.1.5 custom field cache invalidation

Merge validation on **2026-10-24**, after incorporating the 3.1.4 cache
optimizations and clarifying the custom field regression tests: **237 unit
tests / 1,925 assertions**, zero failures, errors or skips, on Redmine 6.1.4
with PostgreSQL in a dedicated local container and database. This run did
not repeat the other suites or the full database matrix below.

Validated on **2026-10-16** in isolated local test containers:

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1106 / 5874 | 1106 / 5871 | 1106 / 5871 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1106 / 5954 | 1106 / 5951 | 1106 / 5951 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1106 / 6483 | 1106 / 6480 | 1106 / 6480 |

Each combination ran **228 unit, 435 functional, 350 integration/API,
33 Chromium system and 60 documentation tests**, with zero failures or
errors: **9,954 tests** across the matrix. Cells record tests / assertions.
The two migration unit tests skipped by design on MariaDB and MySQL are
those of 3.1.2 and 3.1.3. On Redmine 5.1.13 with PostgreSQL, the unit suite
was rerun alone after a first run started without its generated fixtures in
the parallel test environment; the rerun passed. MySQL retained
`ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES` and `STRICT_ALL_TABLES` in the
Rails session.

Regression coverage adds 10 custom field invalidation tests to the 27 of
3.1.4: field update and deletion, enumeration creation, update, move to
another field and deletion with or without reassignment invalidate only the
levels using that field. Unrelated fields, validation failures and rolled
back changes keep the caches.

This release introduces no migration. These results cover the exact versions
above. No production deployment or representative performance benchmark was
performed. Historical results below remain separate validations of their
respective versions.

## Version 3.1.4 competing level cache invalidation

Validated again on **2026-10-24** in dedicated local test containers and
separate databases:

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1104 / 5896 | 1104 / 5893 | 1104 / 5893 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1104 / 5976 | 1104 / 5973 | 1104 / 5973 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1104 / 6507 | 1104 / 6504 | 1104 / 6504 |

Each combination ran **226 unit, 435 functional, 350 integration/API,
33 Chromium system and 60 documentation tests**, with zero failures or
errors: **9,936 tests and 55,119 assertions** across the matrix. Cells record
tests / assertions. After the final bulk-cleanup simplification, the full unit
and controller suites were rerun on all nine combinations; the table uses
those final reruns.

The two migration unit tests skipped by design on MariaDB and MySQL are those
of 3.1.2 and 3.1.3 (12 skips across the matrix). MySQL retained
`ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES` and `STRICT_ALL_TABLES` in the Rails
session. MariaDB used `STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION`, separately
from strict MySQL. Test databases were migrated explicitly and SQL functions
were preserved; generated plugin fixtures and seed 0 were used.

Regression coverage includes 35 invalidation tests: affected and unaffected
cache/spent rows, creation, reassignment, direct and nested destruction,
metadata edits, invalid saves, rollback and aborted parent/child destruction.
A changed competing schedule selects the other level on the next SQL read.
Metadata edits issue no invalidation queries. Parent destruction resolves
its dependencies and deletes caches once, while dependent schedules/links
are removed in bulk. Query-count assertions run on every combination; see
[SLA cache invalidation](CACHE_INVALIDATION.md) for the before/after workloads.

This release introduces no migration relative to 3.1.3. These results cover
the exact versions above. SQL query counts were measured on regression
fixtures; no production deployment or production latency benchmark was
performed. Historical results below remain separate validations of their
respective versions.

## Version 3.1.3 reopened issue spent time

Validated on **2026-10-16** in isolated local test containers:

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1077 / 5576 | 1077 / 5573 | 1077 / 5573 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1077 / 5656 | 1077 / 5653 | 1077 / 5653 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1077 / 6185 | 1077 / 6182 | 1077 / 6182 |

Each combination ran **199 unit, 435 functional, 350 integration/API,
33 Chromium system and 60 documentation tests**, with zero failures or
errors: **9,693 tests** across the matrix. Cells record tests / assertions.
On MariaDB and MySQL, two unit tests are skipped by design: they apply a
migration inside the test transaction, which `CREATE FUNCTION` and
`CREATE VIEW` would commit implicitly on those databases. The checks below
cover both paths. MySQL retained `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES`
and `STRICT_ALL_TABLES` in the Rails session.

Regression coverage includes two generated reopened issues: one still open,
which keeps its first closing date and counts the statuses after reopening,
and one closed again, which counts up to its last closing. The explanation
matches the computed spent time, and reopening a closed issue resumes it.
API cache and spent-time expectations follow the new fixtures.

For every combination, outside test transactions and on the generated
fixtures, migration `202111112021024` was rolled back and reapplied: only the
spent cache of the reopened issue was purged, and its recalculated spent time
counted the time since reopening.

These results cover the exact versions above. No production deployment or
representative performance benchmark was performed. Historical results below
remain separate validations of their respective versions.

## Version 3.1.2 unused SQL function removal

Validated on **2026-10-16** in isolated local test containers:

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1071 / 5536 | 1071 / 5536 | 1071 / 5536 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1071 / 5616 | 1071 / 5616 | 1071 / 5616 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1071 / 6143 | 1071 / 6143 | 1071 / 6143 |

Each combination ran **193 unit, 435 functional, 350 integration/API,
33 Chromium system and 60 documentation tests**, with zero failures or
errors: **9,639 tests** across the matrix. Cells record tests / assertions.
On MariaDB and MySQL, one unit test is skipped by design: it recreates the
dropped functions inside the test transaction, which `CREATE FUNCTION` would
commit implicitly on those databases. The check below covers that path.
MySQL retained `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES` and
`STRICT_ALL_TABLES` in the Rails session.

Regression coverage checks that the unused functions are absent after a fresh
installation while `sla_get_level` and `sla_get_spent` remain, and that the
"Explain" view works with the Ruby explanation service on every database.

For every combination, outside test transactions, the functions of an older
installation were recreated (`sla_get_level_overlap`, plus `sla_explain_level`
and `sla_explain_spent` on PostgreSQL). Migration `202111112021023` was rolled
back and reapplied: they were dropped, and the calculation functions kept.

These results cover the exact versions above. No production deployment or
representative performance benchmark was performed. Historical results below
remain separate validations of their respective versions.

## Version 3.1.1 SLA module gating and update_sla scope

Validated on **2026-10-16** in isolated local test containers:

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1069 / 5530 | 1069 / 5533 | 1069 / 5533 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1069 / 5610 | 1069 / 5613 | 1069 / 5613 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1069 / 6137 | 1069 / 6140 | 1069 / 6140 |

Each combination passed **191 unit, 435 functional, 350 integration/API,
33 Chromium system and 60 documentation tests**, with zero failures, errors
or skips: **9,621 tests** across the matrix. Cells record tests / assertions.
MySQL retained `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES` and
`STRICT_ALL_TABLES` in the Rails session.

Regression coverage includes SLA calculation on projects whose SLA module is
disabled, then re-enabled: no level is computed, a stale cache is ignored and
purged, and the project-tracker configuration is kept. Disabling another
module keeps the cache. The explanation lists no SLA level and the "Explain"
action is forbidden to administrators and managers on such projects.
`update_sla` is covered for each `scope` (`inprogress`, `miss`, `all`) and
`projects` option, rejects unknown values and keeps the cache of a project
that is not active.

For every combination, migration `202111112021021` was rolled back and
reapplied, then the SLA module and `update_sla` tests passed again.

These results cover the exact versions above. No production deployment or
representative performance benchmark was performed. Historical results below
remain separate validations of their respective versions.

## Version 3.1.0 descriptions and list corrections

Validated on **2026-10-11** in isolated local test containers:

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 1051 / 5438 | 1051 / 5441 | 1051 / 5441 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 1051 / 5518 | 1051 / 5521 | 1051 / 5521 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 1051 / 6045 | 1051 / 6048 | 1051 / 6048 |

Each combination passed **175 unit, 433 functional, 350 integration/API,
33 Chromium system and 60 documentation tests**, with zero failures, errors
or skips: **9,459 tests** across the matrix. Cells record tests / assertions.
MySQL retained `ONLY_FULL_GROUP_BY`, `STRICT_TRANS_TABLES` and
`STRICT_ALL_TABLES` in the Rails session.

Regression coverage includes optional descriptions, HTML and JSON API creation,
updates and clearing, JSON/XML reads, anonymous access, administrator writes,
project visibility and cross-project access rejection. Textile and CommonMark
rendering, escaped tooltips, per-view formatting reuse, issue and time-entry
columns (including entries without an issue), and all eleven plugin block-column
lists are covered. Calendar and level description-only saves preserve calculation
caches; calculation changes and nested schedule updates still invalidate them.
Chromium checks exercise the wiki toolbar, saving and clearing descriptions, and
list block rows. Documentation forms and their screenshots were refreshed.

For every combination, migration `202111112021022` was applied, rolled back and
reapplied against existing records. Checks verified nullable text columns and
preservation of the other record attributes. Rollback deletes description data.

These results cover the exact versions above. No production deployment or
representative performance benchmark was performed. Historical results below
remain separate validations of their respective versions.

## Version 3.0.6 technical corrections

Validated on **2026-10-10** in isolated local test containers:

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 strict |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 989 / 4856 | 989 / 4859 | 989 / 4859 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 989 / 4936 | 989 / 4939 | 989 / 4939 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 989 / 5428 | 989 / 5431 | 989 / 5431 |

Each combination passed **158 unit, 430 functional, 310 integration/API,
31 system and 60 documentation tests**, with zero failures, errors or skips.
Cells record tests / assertions. MySQL retained `ONLY_FULL_GROUP_BY`,
`STRICT_TRANS_TABLES` and `STRICT_ALL_TABLES` in the Rails session.

Regression coverage includes SLA memoization after issue save and reload,
native issue/time-entry filter exclusions and missing values, project-scoped
filter visibility, archived projects, sorting, grouped counts and hour totals.
Time entries without an issue are covered in queries and display getters.
Chromium checks verify the displayed SLA group labels and counts in both
native lists. The existing functional and API permission suites also passed.

These results cover the exact versions above. Validation preceded publication; no production deployment or
representative performance benchmark was performed.
The released 3.0.5 results below remain a separate historical validation.

## Redmine compatibility matrix

Validated on 2026-09-27 for **3.0.5** (including the
project-tracker permission fix and compatibility fixes); these results do
not describe the unmodified v3.0.4 tag.

| Redmine | Ruby | Rails | PostgreSQL 17.7 | MariaDB 10.11.19 | MySQL 8.0.46 |
| --- | --- | --- | --- | --- | --- |
| 5.1.13 | 3.2.11 | 6.1.7.10 | 971 / 4658 | 971 / 4661 | 971 / 4661 |
| 6.1.4 | 3.4.11 | 7.2.3.2 | 971 / 4738 | 971 / 4741 | 971 / 4741 |
| 7.0.1 | 4.0.7 | 8.1.3.1 | 971 / 5230 | 971 / 5233 | 971 / 5233 |

Each combination runs all five suites: **142 unit, 430 functional, 310
integration/API (including routing), 29 system and 60 documentation tests**.
The table records tests / assertions; assertion counts vary with Redmine
and its database adapter. All combinations finished with zero failures,
errors and skips. MySQL runs with `ONLY_FULL_GROUP_BY` and strict SQL modes.

The test environments use separate containers and databases, with no
preproduction instance or production deployment. Redmine 6.1.4 and 7.0.1
use the official Docker images plus test dependencies. Redmine 5.1.13 uses
the [official release archive](https://www.redmine.org/releases/) on the
Ruby environment of the 5.1 Docker image; its SHA-256 was checked against
the published checksum. These are exact tested combinations, not a claim
that every Ruby or database version above the minimum has been tested.

Migrate both Redmine and the plugin, then generate fixtures before running
the suites. The isolated matrix runner loads each suite directly with Ruby
against that migrated test database, disables automatic test schema reload
in the test environment, and clears SLA caches between suites. This keeps
the SQL functions and views created by migrations intact. The standard
Rake workflow below should keep `schema_format = :sql` for the same reason.
Generated fixtures, logs and documentation screenshots stay in the test
containers or local temporary storage; they are not release artifacts.

Add this line in file "config/application.rb" : `config.active_record.schema_format = :sql`
Use a dedicated database configured under `test:` in `config/database.yml` for
all operations: `export RAILS_ENV=test`. The commands below recreate test data;
keep this database separate from development and production.
And yet: `bundle exec rake db:environment:set RAILS_ENV=test`

## Create Database
Drop database, create database for core and all plugins : `bundle exec rake db:drop db:create db:migrate redmine:plugins:migrate RAILS_ENV=test TESTOPTS="-v -w -b" --trace`

## Build Fixtures
First you can build fixtures with this command : `bundle exec rake redmine:plugins:redmine_sla:build_fixture RAILS_ENV=test TESTOPTS="-v -w -b" --trace`

## Run tests

### Units
Now, you can run the units tests: `bundle exec rake redmine:plugins:test:units NAME=redmine_sla RAILS_ENV=test TESTOPTS="-v -w -b" --trace`

> **_NOTE:_** Unit tests are such as controller actions or SLA calculations.

The unit suite also runs the real `sla_get_level` (forced recalculation and
cached lookup) and `sla_get_spent` functions against every SLA issue/type in
the test fixtures. It prints an informational line for each path with the
database name, call count and `min`/`median`/`p95`/`max`/`avg` duration in
milliseconds. Timings deliberately have no pass or fail threshold because they
depend on the database host and CI load; correctness assertions remain
mandatory.

### Functionals
But also functionals tests: `bundle exec rake redmine:plugins:test:functionals NAME=redmine_sla RAILS_ENV=test TESTOPTS="-v -w -b" --trace`

> **_NOTE:_** Functional tests are particularly like access rights.

### Integration / API

``` bash
bundle exec rake redmine:plugins:test:integration NAME=redmine_sla RAILS_ENV=test
```

### System
But also functionals tests: `bundle exec rake redmine:plugins:test:system NAME=redmine_sla RAILS_ENV=test TESTOPTS="-v -w -b" --trace`

> **_NOTE:_** System tests use a headless browser.

> **_TIP:_** Recommended use Chromium ( and chromium-driver ) with these options  `**GOOGLE_CHROME_OPTS_ARGS = ["headless","disable-gpu","no-sandbox","disable-dev-shm-usage"]**` ( in `test/application_system_test_case.rb` file for example ).

### Documentation
And also documentation tests, which regenerate the screenshots used in `doc/EXAMPLE-*.md`: `bundle exec rake redmine:plugins:test:documentation NAME=redmine_sla RAILS_ENV=test TESTOPTS="-v -w -b" --trace`

> **_NOTE:_** Restrict to a single example with `SUITE=example-05` (see `doc/TASKS.md`). Screenshots are written to `tmp/redmine_sla/screenshots/`.

### All
And why not all the tests: `bundle exec rake redmine:plugins:test NAME=redmine_sla RAILS_ENV=test TESTOPTS="-v -w -b" --trace`

## Explore tests
To explore the generated SLA examples in the interface, use a separate Redmine
instance connected to the dedicated test database. See [USECASE](USECASE.md)
for the scenarios.

> **_NOTE:_** It's possible to reload default data after tests success : `bundle exec rake db:drop db:create db:migrate redmine:plugins:migrate redmine:load_default_data`

### Scope regression coverage

`sla_cache_invalidation_test.rb` also covers custom field and enumeration
changes, deletion with reassignment, unrelated fields, validation failures,
and transaction rollback. The model callbacks delete caches only for SLA
levels using the affected field; spent caches follow the foreign key cascade.
Calculations are rebuilt on demand, within the existing SLA cache lifecycle.

`test/unit/sla_explicit_query_scopes_test.rb` checks association sorting,
grouped counts and row preservation. `sla_cache_scope_operations_test.rb`
checks project/issue visibility, project purges including historical orphans,
and targeted cache deletion. Run these alongside the functional and API
suites on PostgreSQL, MariaDB and strict MySQL, with `ONLY_FULL_GROUP_BY`
enabled on MySQL. MariaDB results do not substitute for MySQL results.

When running suites separately, reset the dedicated test database or its
cache rows and spent-cache sequence between runs. Some existing API and
functional fixtures expect fixed cache IDs. Retain SQL schema dumps so Rails
schema preparation preserves the plugin's functions and views.

### Users
Six users have been created by the fixtures:

| Login       | Admin | Role       | Projects                        |
|-------------|:-----:|------------|---------------------------------|
| `admin`     |   x   |            | all                             |
| `manager`   |       | Manager    | all                             |
| `developer` |       | Resolver   | the two TMA projects            |
| `sysadmin`  |       | Resolver   | two infrastructure projects     |
| `reporter`  |       | Reporter   | the four SLA test projects      |
| `other`     |       |            | none                            |

The password for each user is their login.

### Roles
Here are the SLA permissions of the fixture roles
(see [Roles and permissions](SETTINGS.md#roles-and-permissions)):

| Role       | `view_sla` | `manage_sla` | Description                                   |
|------------|:----------:|:------------:|-----------------------------------------------|
| Manager    |     x      |      x       | Views and manages SLAs in projects            |
| Resolver   |     x      |              | Reads SLA information in projects              |
| Reporter   |            |              | Accesses projects without seeing SLAs         |

Administrators (`admin`) manage the global SLA configuration regardless of roles.
