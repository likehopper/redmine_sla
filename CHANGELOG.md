# Changelog

## 3.7.3 - 2026-12-20

### Fixed

- Issue lists and issue pages no longer fail when Additionals or another plugin
  prepends `QueriesHelper#column_value` before Redmine SLA (#115, #116). SLA now
  delegates non-SLA columns through the normal `super` chain.

### Upgrade

- Replace the plugin files and restart Redmine. No new SLA database migration is
  required after 3.7.2.

## 3.7.2 - 2026-12-14

### Fixed

- SLA spent time is now correct when two status changes of an issue, or its
  creation and a status change, fall in the same minute (#110). They are
  ordered as recorded in the journals: the earlier status lasts 0 minutes and
  the later one stays current. Previously the database could pick either
  order, so a status that pauses the SLA could be counted, or a counted
  status could keep running after the issue was put on hold.
- Display issue SLA progress when the configured term is zero, without dividing
  by zero. It is respected until time is spent.
- Mark an exceeded SLA as failed even when the displayed percentage would
  round down to 100%.

### Documentation

- The README credits the people who reported issues.

### Upgrade

- Put Redmine in maintenance mode so it stops serving requests during the
  upgrade. Back up the database, update the plugin files, then run
  `bundle exec rake redmine:plugins:migrate NAME=redmine_sla RAILS_ENV=production`,
  and restart Redmine and resume traffic after the migration succeeds.
- Migration 031 is required. It deletes the stored spent time of issues with
  two status events in the same minute; it is recalculated on demand. Other
  SLA cache rows are preserved.

## 3.7.1 - 2026-12-10

### Fixed

- PostgreSQL SLA functions and cache columns now accept `bigint` issue IDs,
  avoiding errors on issue lists when Redmine uses a `bigint` primary key.
  Migration 030 is required for existing installations.

### Upgrade

- Back up the database, update the plugin files, run
  `bundle exec rake redmine:plugins:migrate NAME=redmine_sla RAILS_ENV=production`,
  then restart Redmine. Existing SLA cache rows are preserved.
- MySQL and MariaDB installations are unchanged by migration 030.

## 3.7.0 - 2026-11-25

### Fixed

- The plugin no longer redefines Redmine core labels. In French, the issue
  start date was labelled "Date de début" on every Redmine page instead of the
  core "Début"; the duplicated "Name" and "Status" labels are removed too.
- Labels that were displayed as missing translations now exist: the bulk delete
  confirmation of SLA project trackers, the flash messages after creating or
  updating an SLA term, and the titles of the SLA cache Atom feeds.
- French and English labels are corrected and use Redmine core wording
  ("Modifier", "Sauvegarder", "Demande"; "Issue"). Object names are capitalized
  the same way in every list, form and button, for example "SLA Calendar
  Holidays" and "SLA Project Trackers" instead of "SLA Calendars' Holidays" and
  "SLA projects' trackers". English plurals are fixed ("List SLAs", "SLA Cache
  Spent Times" instead of "SLA Cache Spents"). The SLA schedule day field is
  now named "Day" instead of "Dow", including in API validation errors ("Day
  cannot be blank").
- Invisible characters are removed from the English cache notice.
- Redmine 6 and 7: SLA form fields and validation messages use translated
  attribute names again, such as "Service Level Agreement" instead of "Sla" on
  the project tracker form, or "Projet", "Statut" and "Heure de début" in
  French. Redmine 6 moved this translation from ActiveRecord::Base to
  ApplicationRecord; the SLA models now inherit from ApplicationRecord when it
  exists.
- The SLA project module, shown in project settings and as the permission group
  of roles, is named "SLA" instead of "Sla".

### Changed

- The permissions are named "View SLAs" and "Manage SLAs" in English, and
  "Voir les SLA" and "Gérer les SLA" in French, like the Redmine core
  permissions. Their identifiers (`view_sla`, `manage_sla`) are unchanged.

## 3.6.4 - 2026-11-20

### Fixed

- Themes that draw icons with a font (FontAwesome `::before` glyphs) no longer
  show a second icon next to the SLA icon on action links, such as "Import
  holidays" and "New holiday" on the holidays page.
- Redmine 5: the "SLA global settings" administration menu entry is no longer
  indented when the theme sets its own left padding on menu links. The SLA icon
  now sits in that padding, like the other entries.
- The "SLA Calendars' Holidays" list is sorted by default by holiday date
  (newest first), then calendar name. Its default sort named a column that
  does not exist, so the list came out in an order chosen by the database,
  different on MySQL and on PostgreSQL/MariaDB.
- Paginated SLA lists (SLAs, types, statuses, holidays, calendars, calendar
  holidays, schedules, levels, level terms, project trackers) end their sort
  with the row id. When several rows share the sorted value, a row could
  otherwise appear on two pages or on none.

## 3.6.3 - 2026-11-20

### Fixed

- The Explain page no longer reports "No schedule" for days covered only by
  `match = false` schedules: time runs there and the minutes are counted. These
  days now read "Outside business hours, time runs", and the page lists those
  schedules under the business hours.
- EXAMPLE-05: the "GTI=OK GTR=KO" scenario was resolved within its 8-hour term.
  It is now resolved at 18:00 (9 hours), and the documentation run checks the
  response and resolution results of each scenario.
- Rename the misspelled `sla_leel-created.png` screenshots of EXAMPLE-01 to
  EXAMPLE-05 to `sla_level-created.png`.
- Show SLA durations without a trailing zero unit: "1h" instead of "1h0s",
  "30m" instead of "30m0s", and "0m" instead of "0s" for no spent time. Applies
  to the issue SLA block and the SLA level terms page.

## 3.6.2 - 2026-11-20

### Changed

- Issue lists evaluate and load the SLA caches of the displayed page in grouped
  queries when an SLA level or SLA respect column, or the SLA level grouping, is
  used. Rows of projects that hide SLA values are not evaluated.
- Normalize issue creation and closing dates once per spent calculation instead
  of rereading timezone settings for every journal row. History ordering,
  counting rules and incremental caches are preserved.
- Define column-selector markers per icon set (`markers` in the manifest).
  Flaticon restores its historical colored markers; Tabler keeps monochrome
  markers. Column captions and exports remain plain text.

### Fixed

- Decorate SLA column-selector options in the plugin JavaScript instead of
  overriding Redmine's shared `QueriesHelper` selector methods.
- Keep the administration-menu SLA icon aligned in browsers without `:has()`
  support.

### Upgrade

- Migration 029 redeploys `sla_get_spent`. Existing cache rows remain valid and
  are not purged.

## 3.6.1 - 2026-11-12

### Fixed

- Fix application startup under Rails eager loading by matching the
  `issue_priority_patch.rb` filename with its `IssuePriorityPatch` constant.

### Tests

- Run both an explicit eager load and `zeitwerk:check` in fresh Rails processes
  so file/constant naming mismatches fail the unit suite.

### Upgrade

- Update the plugin files and restart Redmine. No new migration is required.

## 3.6.0 - 2026-11-11

### Added

- Select an SLA level only when it has a term for the issue's priority. The
  existing earliest-start-time rule and level-id tie-breaker apply to the
  eligible levels. Issues without a matching term no longer have an SLA cache.
- Refresh issue SLA caches when a native priority or a custom-field priority
  changes. Invalidate competing levels when terms, priority fields,
  enumerations or native priorities change.
- Invalidate the caches of issues reassigned when a native priority is deleted.
  Redmine performs that reassignment with `update_all`, which bypasses issue
  callbacks; caches of issues using other priorities are preserved.
- Invalidate caches of SLAs whose levels have terms of a deleted SLA type: the
  database cascade removed those terms without invalidating the caches.
- Explain the same priority-filtered candidates used by the calculation.
- Add a concise calendar-by-priority example with documentation fixtures that
  assert the selected level and capture the issue and explanation screens.

### Changed

- Show the cache-purge warning when a nested term update also changes the SLA
  level's priority custom field.

### Upgrade

- Migration 028 redeploys `sla_get_level` and deletes only cache entries whose
  selected level has no term for the issue's current priority. Those issues
  are recalculated on their next read or by `update_sla`.
- Issues whose old level has no term for their priority will no longer appear
  as covered by that level. Some will move to another eligible level and
  calendar; only issues with no eligible level will have no SLA. To find
  potentially affected cached issues before upgrading:

  ```sql
  SELECT sla_caches.issue_id, sla_levels.id AS sla_level_id
  FROM sla_caches
  INNER JOIN issues ON issues.id = sla_caches.issue_id
  INNER JOIN sla_levels ON sla_levels.id = sla_caches.sla_level_id
  WHERE NOT EXISTS (
    SELECT 1
    FROM sla_level_terms
    LEFT JOIN custom_values
      ON custom_values.customized_type = 'Issue'
     AND custom_values.customized_id = issues.id
     AND custom_values.custom_field_id = sla_levels.custom_field_id
    WHERE sla_level_terms.sla_level_id = sla_levels.id
      AND (
        (sla_levels.custom_field_id IS NULL
         AND sla_level_terms.sla_priority_id = issues.priority_id)
        OR
        (sla_levels.custom_field_id IS NOT NULL
         AND CAST(sla_level_terms.sla_priority_id AS VARCHAR) = custom_values.value)
      )
  );
  ```

  On MySQL/MariaDB, use
  `CAST(CAST(sla_level_terms.sla_priority_id AS CHAR) AS BINARY) = CAST(custom_values.value AS BINARY)`
  for the custom-field comparison to avoid collation mismatches.

## 3.5.2 - 2026-11-11

### Fixed

- Fix the SLA spent list in a project context (`project_id` parameter). The
  page and the refresh, destroy and purge redirects returned HTTP 500; for
  the redirects, the change had already been saved. The filter and CSV
  forms now keep the project.

### Upgrade

- Update the plugin files and restart Redmine. No new migration relative
  to 3.5.1.

### Tests

- Test the cache and spent pages, their refresh, destroy and purge actions,
  with allowed and denied users, in global and project contexts.

## 3.5.1 - 2026-11-11

### Fixed

- Hide the SLA level and SLA respect values of subproject issues from users
  without `view_sla` in that subproject. Issue and time entry lists, CSV and
  PDF exports, grouping, sorting and the SLA filters now check the permission
  on the project of each row, not only on the queried project.
- Resolve the visible projects once per issue or time entry query, so checking
  subproject SLA values does not add permission queries for every subproject.

### Upgrade

- Update the plugin files and restart Redmine. No new migration relative
  to 3.5.0.

### Tests

- Test denied access next to allowed access on the SLA pages, the project
  pages and the API: anonymous users, non-members, roles without `view_sla`
  or `manage_sla`, disabled SLA module and other projects. Denied writes must
  leave the database unchanged.
- The spent concurrency test restores the rows it deletes, so later tests no
  longer depend on the test order.
- Cover the subproject SLA level and respect values in rendered lists, CSV and
  object exports, grouping and filters, with a fixed query-count regression.

## 3.5.0 - 2026-11-09

### Changed

- Show the project SLA tab only to users with `view_sla`, as documented in
  the settings guide. A role with `manage_sla` alone saw the tab, but the page
  answered 403. Such roles no longer see the tab: grant `view_sla` too.

### Upgrade

- Update the plugin files and restart Redmine. No new migration relative
  to 3.4.2. Check that roles with `manage_sla` also have `view_sla`.

## 3.4.2 - 2026-11-08

### Changed

- Share the default query selection of the SLA list controllers in
  `RedmineSla::DefaultQueryRetrieval`. Remove the eight unused copies.
  Behavior is unchanged.
- Credit external contributors in the README.

### Upgrade

- Update the plugin files and restart Redmine. No new migration relative
  to 3.4.1.

### Tests

- Release matrix on Redmine 5.1.13/6.1.4/7.0.1 with PostgreSQL 17.7, MariaDB
  10.11.19 and strict MySQL 8.0.46: 10,842 tests / 68,431 assertions, no
  failures or errors, 12 expected skips. Upgrade from 3.4.1 checked on the
  nine combinations. See [Testing](doc/TESTING.md).

## 3.4.1 - 2026-11-08

### Fixed

- Show the SLA priority, term and respect of issues whose priority (or SLA
  custom field value) was deactivated. The columns were empty while the
  respect filter still counted these issues.
- Keep the same SLA level on every refresh when two levels of one SLA use
  calendars opening at the same minute: the level with the lowest id wins.
  The database could previously return either level.

### Changed

- Request local holiday names from `nagerholidays.com`, the official
  Nager.Date host, instead of `date.nager.at`, which already redirects its
  home page there. Outbound HTTPS to `nagerholidays.com` alone is enough.
- Stop listing cache refresh under the `view_sla` permission: refreshing
  already required `manage_sla`. Access is unchanged.
- Give each core patch its own `InstanceMethods` module, so patched classes
  no longer receive the methods of the other patches. Remove dead patch and
  controller code, including a duplicate `retrieve_default_query`.

### Upgrade

- Run the plugin migrations: migration 027 redeploys `sla_get_level`.
  Existing caches are kept; refresh or purge them to apply the level rule to
  issues already cached.
- Allow outbound HTTPS to `nagerholidays.com`; `date.nager.at` is no longer
  used.

### Tests

- Release matrix on Redmine 5.1.13/6.1.4/7.0.1 with PostgreSQL 17.7, MariaDB
  10.11.19 and strict MySQL 8.0.46: 10,788 tests / 68,332 assertions, no
  failures or errors, 12 expected skips. Upgrade from 3.4.0 checked on the
  nine combinations. See [Testing](doc/TESTING.md).

## 3.4.0 - 2026-11-07

### Added

- Select Flaticon / Magnific or Tabler Icons in plugin display settings, with
  context-specific sizes and manifest-driven credits.
- Add local icon sets alongside the bundled sets using the same manifest format.
- Distinct SLA column-header icons and monochrome markers in column selectors;
  exports retain plain-text captions.

### Changed

- Require Ruby 3.0 or later: view patches rely on prepending to helper modules
  that are already included.
- Group locale settings (time zone and holiday country) separately from display
  settings (gauges and icons).
- Order cache columns as issue, start date, update date and SLA level, with
  deadline, spent time, remaining time and respect per type. Custom orders remain.
- Centralize asset resolution in `IconSet`; keep HTML rendering in helpers and
  native-view adaptations in patches. Support Redmine 5 direct assets and the
  Redmine 6/7 asset catalogue.
- Refresh documentation screenshots for the current interface.

### Fixed

- Stop icon resolution from recursing when the Tabler fallback set is missing.
- Ignore malformed local icon manifests with a warning. Normalize quoted image
  sizes and reject invalid or duplicate sizes before rendering.
- Avoid tiled icons on recent Redmine versions, clipped list actions and duplicate
  symbols in SLA headers. Preserve native sorting and column-selector behavior.
- Read every time zone offered in the settings. Names with `_`, digits, `+` or
  `-` were truncated: `America/New_York` failed on PostgreSQL and returned no
  SLA on MySQL/MariaDB, and `Etc/GMT+12` was read as `Etc/GMT`.
- Warn in the settings that changing the time zone does not recalculate SLA
  times already calculated, and show a reminder to inform users when another
  zone is selected.
- Count spent time once when the same issue is calculated concurrently,
  for example by two users displaying the same issue list, or by the
  `update_sla` task while users browse. Both calls could add the same
  minutes.
- Refreshing an SLA cache or a spent cache now recalculates spent time
  from the SLA start. It previously kept the stored total and only added
  the minutes since its last update.
- Changing the statuses counted by an SLA type now invalidates the spent
  time of that type. Totals already calculated kept the previous rule.
- Saving or deleting a tracker-to-SLA mapping no longer recalculates every
  SLA cache of the project inside the request, which could time out on
  large projects. The caches of the previous and new project/tracker pairs
  are deleted, then rebuilt when issues are displayed or by the
  `update_sla` task (use `scope=miss` for closed issues).

### Upgrade

- Requires Ruby 3.0 or later.
- Run the plugin migrations: migration 025 redeploys `sla_get_spent` and
  migration 026 redeploys `sla_get_date`. Existing caches are kept.
- SLA times already calculated are not corrected automatically: spent totals
  inflated by concurrent calculations, and times calculated with a truncated
  time zone. To recalculate them, purge the SLA caches, or refresh the
  affected caches. Purged caches are recalculated on demand or by the
  `update_sla` task.

### Tests

- Release matrix on Redmine 5.1.13/6.1.4/7.0.1 with PostgreSQL 17.7, MariaDB
  10.11.19 and strict MySQL 8.0.46: 10,761 tests / 68,242 assertions, no
  failures or errors, 12 expected skips. Upgrade from 3.3.4 with populated
  caches checked on the nine combinations. See [Testing](doc/TESTING.md).
- Regression tests for each calculation fix, failing on the previous code on
  the three databases.
- Clear the importmap cache after the URL-prefix system test, which broke
  context menus in later system tests on Redmine 7.
- Regenerate 251 existing screenshots and add 14 icon-set illustrations on
  Redmine 6.1.4; the locale screenshots show the time zone note.

## 3.3.4 - 2026-10-25

### Fixed

-   Append the holiday year to imported names, including in the preview.

### Added

-   Choose English or the country's local holiday names when importing.
    Local names are selected by default and use the legacy Nager.Date v3
    endpoint, which requires HTTPS access to `date.nager.at`. English names
    and country choices continue to use v4 on `nagerholidays.com`.
    This is a choice of provider names, not arbitrary translation languages.

### Tests

-   Targeted importer, adapter and controller tests: 45 tests, 210 assertions.
    Chromium import tests: 2 tests, 16 assertions, on Redmine 7.0.1.
    No failures or errors. Both API paths were also checked live for France
    in 2028: 11 public holidays each, with English and French names.

### Upgrade

-   Update the plugin files and restart Redmine. No new migration relative
    to 3.3.3. Existing dates keep their names and calendar associations;
    importing again does not rename previously imported holidays.

## 3.3.3 - 2026-10-25

### Fixed

-   The issue page shows the *Service levels* block and its *Explain* link
    only when an SLA is assigned to the issue tracker in its project. Issues
    of other trackers no longer show them, and no longer compute an SLA level
    when displayed. When the tracker has an SLA but no level applies, the
    *Explain* link stays available to managers.
-   French translations of the holiday import use straight apostrophes.

### Tests

-   Cover administrator/manager/reader visibility, project-scoped assignments,
    disabled modules and assigned SLAs without levels. Check that hidden blocks
    skip assignment queries or SLA calculation where appropriate.

### Upgrade

-   Update the plugin files and restart Redmine. There is no migration
    relative to 3.3.2.

## 3.3.2 - 2026-10-25

### Tests

-   The fixture generator adds a project without SLA that has an issue
    (`project-without-sla-with-issue`), to cover ordinary issue tracking
    outside any SLA. The project list tests and screenshots include it.
-   The fixture generator also writes `time_entries.yml`: half an hour
    logged before each status change of the generated issues, and on the
    issue without SLA, including reopening transitions. Dedicated tests
    validate these records and use them in native issue/time-entry queries.

### Upgrade

-   No change for installations: test fixtures only, no migration and no
    functional change relative to 3.3.1.

## 3.3.1 - 2026-10-25

### Documentation

-   Document the SLA roles and permissions (`view_sla`, `manage_sla`) in the
    plugin settings guide, with screenshots of the role form and the
    permissions report, and link them from the examples, use cases and
    testing guide. Clarify the display setting description and fix typos.
-   Describe the fixture users and roles in a table in the testing guide.

### Tests

-   Generate the roles and permissions screenshots in a documentation test.
    Check granted permissions and refuse role administration to non-admins.

### Upgrade

-   Update the plugin files; no migration and no functional change relative
    to 3.3.0.

## 3.3.0 - 2026-10-25

### Added

-   Import public holidays from Nager.Date community API v4: administrators
    choose a year and a country from the SLA holiday list, preview the public holidays and
    import the selected dates. National holidays are selected by default;
    regional ones show their subdivisions. Imported names are in English.
    Existing dates keep their names and calendar associations; entries on the same date are combined.
-   New *Default holiday country* plugin setting (optional ISO code).
-   The preview is signed, belongs to the administrator and expires after
    15 minutes. The import runs in one transaction and does not attach the
    new holidays to calendars. Service errors are reported without import.

### Tests

-   Cover the Nager.Date adapter (normalization, HTTP and data errors), the
    importer, the controller actions and permissions, and the import form in
    Chromium. The holiday service is stubbed; no test calls the network.
-   Keep boot tests from loading Redmine's native fixtures into SLA suites.

### Upgrade

-   Update the plugin files and restart Redmine. This release introduces no
    new migration relative to 3.2.0. The import calls
    `https://nagerholidays.com` from the Redmine server; allow outbound HTTPS to
    it to use the feature.

## 3.2.0 - 2026-10-24

### Added

-   Add an **SLA** column and filter to the project lists
    (`Projects` in list mode and `Administration > Projects`). The column
    lists the SLAs assigned to each project; the filter supports any, none,
    is and is not. Administrators see every project. Other users only see
    SLAs of projects where they have the *View SLA* or *Manage SLA*
    permission; other projects behave as having no SLA.
-   Show an SLA icon next to the name of projects with SLA in the
    project board view, with the same permission rules.

### Fixed

-   Avoid per-project SLA lookups in the board for users without SLA access,
    and preload enabled modules for permission checks in the SLA list column.

### Tests

-   Cover what each profile sees in the project lists (column, filter
    values and results, board icon, administration access): administrator,
    View and Manage SLA, View SLA only, Manage SLA only, no SLA permission,
    non-member, anonymous, and SLA module disabled.
-   Add a documentation test that checks the rendering in Chromium per
    profile and generates the screenshots of `doc/PROJECT_LISTS.md`.
-   Check mixed project permissions and a fixed number of SLA association
    queries as the displayed project count grows.
-   Allow documentation tests to run directly with `rails test`, without
    the documentation rake task (`ApplicationSystemTestCase` is now loaded
    by the plugin documentation test case).

### Upgrade

-   Update the plugin files and restart Redmine. This release introduces no
    new migration relative to 3.1.5 and no new permission: the project list
    column, filter and board icon follow *View SLA* and *Manage SLA*.

## 3.1.5 - 2026-10-24

### Fixed

-   Invalidate the SLA caches of levels using an issue custom field when
    that field or one of its enumeration values is changed, created, moved
    or deleted, including deletion with reassignment. Unrelated fields keep
    their caches; validation failures and rolled back changes too.

### Upgrade

-   Update the plugin files and restart Redmine. This release introduces no
    new migration relative to 3.1.4.

## 3.1.4 - 2026-10-24

### Fixed

-   Invalidate caches of competing levels in the same SLA when calendars,
    schedules or holiday rules change, including level creation and changes
    of SLA or calendar assignment.
-   Remove calendar-holiday links when their calendar or holiday is destroyed,
    capturing cache dependencies before dependent records are removed.
-   Preserve caches when only a calendar name/description or a holiday name
    changes. Nested schedule changes still invalidate competing levels.
-   Resolve dependencies and delete caches once per calendar/holiday destruction.
    Remove dependent schedules and holiday links in bulk with Rails instead of
    repeating their cache invalidation callbacks.
-   Keep caches intact on aborted destruction and on a later metadata-only save
    of the same instance.

### Tests

-   Check affected and unaffected caches, nested edits, rollback and aborted
    destruction. SQL query assertions cover metadata edits and destruction with
    many dependent records; see `doc/CACHE_INVALIDATION.md` for measurements.

### Upgrade

-   Update the plugin files and restart Redmine. This release introduces no
    new migration relative to 3.1.3.

## 3.1.3 - 2026-10-18

### Fixed

-   Keep counting SLA spent time once a closed issue is reopened. Redmine
    keeps its last closing date (`closed_on`) on reopening, and the
    calculation stopped there; it is now used only while the issue is
    closed, in the SQL calculation and the "Explain" view. The spent-time
    cache of already reopened issues is purged and recalculated. Requires
    the plugin migration.

### Tests

-   Add reopened issue fixtures: one reopened and still open, one reopened
    then closed again. The fixture generator accepts status changes after
    closing (`issue_status_changes` CSV column) and no longer needs a
    project's rows to be contiguous.

### Upgrade

-   Back up the database and run `bundle exec rake redmine:plugins:migrate
    NAME=redmine_sla RAILS_ENV=production` after updating the plugin files,
    then restart Redmine. Migration `202111112021024` redeploys
    `sla_view_journal_statuses` and `sla_get_spent`, and purges the spent-time
    cache of reopened issues; it is recalculated on demand or by `update_sla`.

## 3.1.2 - 2026-10-17

### Removed

-   Drop the unused SQL functions `sla_get_level_overlap` (superseded by the
    schedule overlap validation) and, on PostgreSQL, `sla_explain_level` and
    `sla_explain_spent` (the "Explain" view uses the Ruby explanation
    service on every database). Requires the plugin migration.
-   Remove the unused `init_task`/`trace` helpers from the plugin Rake tasks.

### Upgrade

-   Back up the database and run `bundle exec rake redmine:plugins:migrate
    NAME=redmine_sla RAILS_ENV=production` after updating the plugin files,
    then restart Redmine. Migration `202111112021023` drops the unused SQL
    functions; rolling it back restores nothing, as nothing calls them.

## 3.1.1 - 2026-10-16

### Fixed

-   Stop SLA calculation for projects whose SLA module is disabled. Their
    SLA cache is purged when the module is disabled and is no longer rebuilt;
    their project-tracker SLA configuration is kept and applies again once
    the module is re-enabled. The issue "Explain" view lists no SLA level
    for such projects either. Requires the plugin migration.
-   `update_sla` now processes all projects by default: it updates the SLA
    cache of projects with the SLA module and purges the cache left on the
    others. The new `projects=[all,with_sla,without_sla]` option restricts
    it, e.g. `projects=without_sla` to only clean up the cache.
-   `update_sla` now applies its `scope` option, previously ignored:
    `inprogress` (default) updates open issues and closed issues not updated
    since their closing, `miss` only issues without SLA cache, `all` every
    issue. `scope=miss` no longer aborts the task.
-   `update_sla` keeps the SLA cache of projects not active (closed,
    archived) as it was instead of purging it, since it was rebuilt as soon
    as an issue was displayed.

### Upgrade

-   Back up the database and run `bundle exec rake redmine:plugins:migrate
    NAME=redmine_sla RAILS_ENV=production` after updating the plugin files,
    then restart Redmine. Migration `202111112021021` makes `sla_get_level`
    return no level for projects without the SLA module.
-   Run `update_sla` once afterwards to purge the SLA cache left on projects
    without the SLA module.

## 3.1.0 - 2026-10-12

### Added

-   Optional description for SLAs, SLA types, SLA calendars and SLA levels,
    edited with Redmine's wiki toolbar, shown on their pages and exposed by
    the API.
-   Show description tooltips in:
    the SLA block of an issue, the SLA level column of issue and time-entry
    lists, the plugin lists and the SLA level pages.
-   Optional Description column in the SLA, calendar and level lists.

### Fixed

-   Fix HTTP 500 errors when rendering block columns in the plugin lists,
    and span the checkbox, inline columns and action buttons.

### Performance

-   Reuse formatted description tooltips within each view context, including
    when multiple records share the same description.
-   Preserve SLA calculation caches when only a calendar or level description
    changes; calculation-related changes still invalidate them.

### Upgrade

-   Back up the database and run `bundle exec rake redmine:plugins:migrate
    NAME=redmine_sla RAILS_ENV=production` after updating the plugin files,
    then restart Redmine. Migration `202111112021022` adds a nullable text
    column to each of the four objects; existing records remain valid.
-   Rolling this migration back removes the four description columns and
    their contents. Restore the previous plugin files when downgrading.

### Tests

-   Cover description forms, updates and clearing, API reads and writes,
    project permissions, wiki rendering and safe tooltip escaping.
-   Cover tooltips on issue and time-entry lists, and reuse of formatted
    descriptions within a view context.
-   Render the description block column in the SLA, calendar and level
    lists, and render the block-column rows of the other plugin lists.

## 3.0.6 - 2026-10-10

### Fixed

-   Discard memoized issue SLA values after saving or reloading an issue,
    including project, tracker, priority and custom-field changes.
-   Honor exclusion, presence and absence operators in native issue and
    time-entry SLA respect filters. Selecting both Yes and No includes only
    issues with a contractual term and spent-time value for that SLA type.
-   Use Redmine's native SQL filter handling for SLA levels, including
    presence and absence operators.
-   Use explicit native-query joins for SLA sorting and grouping, including
    strict MySQL. Align group counts and totals with displayed Yes/No/missing
    values and SLA level names.
-   Render empty SLA values for time entries without an issue and include
    these entries in SLA absence and exclusion filters.

### Tests

-   Cover issue SLA cache freshness and native issue/time-entry SLA filter
    results, sorting and grouping for priority and custom-field levels.
-   Cover native SLA filter choices for allowed, forbidden and archived
    projects, users without SLA permission and anonymous users.
-   Verify SLA group labels and counts in Chromium on native issue and
    time-entry lists.

## 3.0.5 - 2026-09-27

### Security

-   Require project-scoped `manage_sla` permission when creating or moving
    project-tracker assignments. Reject mismatched project context on direct
    and bulk operations, and restrict form project choices to manageable projects.

### Compatibility

-   Validate all five test suites on Redmine 5.1.13, 6.1.4 and 7.0.1 with
    PostgreSQL, MariaDB and strict MySQL (971 tests per combination).

-   Declare cache refresh and purge routes separately for Rails 8 / Redmine 7.
-   Use HTTP status 422 for invalid SLA type JavaScript updates across Rack
    versions, including Redmine 5.1.
-   Make the SLA level context-menu browser test target a non-link cell across
    Redmine layouts, retaining all menu action assertions.

## 3.0.4 - 2026-09-25

### Fixed

-   Fix spent-cache grouping by SLA level on strict MySQL and align group
    labels with their counts.
-   Make project cache purges remove historical orphan rows while preserving
    other projects and foreign-key checks.

### Maintenance

-   Replace the remaining joined default scopes on levels, terms, project
    trackers and caches with explicit reference scopes for queries and direct
    controller lookups; keep permission joins in visibility scopes.
-   Remove a duplicate project-tracker query scope and unused spent-cache
    filter-value code.

## 3.0.3 - 2026-09-20

### Security

-   Restrict SLA level filter options in both cache queries to authorized
    projects, including global and project-specific views.

### Fixed

-   Remove spent rows, including existing orphans, during global MySQL/MariaDB
    cache purges without disabling foreign keys. Keep foreign-key checks enabled
    for spent-only purges as well.

### Maintenance

-   Remove empty default scopes from SLA, type, calendar and holiday models.
-   Remove the shadowed `SlaProjectTracker#visible?` definition.
-   Make the schedule calendar join explicit in schedule queries.
-   Make SLA status associations explicit in status queries.
-   Make calendar and holiday joins explicit in calendar holiday queries.

------------------------------------------------------------------------

## 3.0.2 - 2026-09-08

### Security

-   Add project-scoped read-only routes for SLAs, levels and calendars, and
    restrict their HTML and API results to projects where the user has
    `view_sla` permission.
-   Restrict the SLA level custom-field filter to visible fields referenced
    by authorized SLA levels, respecting the requested project.

### Removed

-   Remove the unused `SlaViewJournal` model and its four skipped tests.
    Its SQL view was replaced in 2023; current SLA SQL views remain unchanged.

------------------------------------------------------------------------

## 3.0.1 - 2026-09-05

### Security

-   Scope SLA cache visibility and mutations to projects where the user has
    the corresponding `view_sla` or `manage_sla` permission, while keeping
    global purge restricted to administrators.

### Fixed

-   Validate schedule overlaps in the model so direct and nested writes are
    rejected atomically on every supported database.
-   Invalidate only the affected SLA caches after calendar, schedule, holiday,
    level or term configuration changes.
-   Reject SLA terms referencing missing issue priorities or custom-field
    enumerations.
-   Display negative-term validation errors instead of raising from a model
    translation call.
-   Restore SLA term grouping by priority label and align calendar-holiday
    ordering with holiday dates.

### Maintenance

-   Remove obsolete commented implementations and inline TODO markers; ongoing
    feature work remains tracked in the project backlog.

### Testing

-   Report real `sla_get_level` forced/cached and `sla_get_spent` calculation
    durations (`min`, `median`, `p95`, `max` and `avg`) during the unit suite,
    labelled by database engine, without imposing environment-dependent
    performance thresholds.
-   Cover project-scoped anonymous/member access, atomic calendar validation,
    cache invalidation and SLA priority reference validation.

------------------------------------------------------------------------

## 3.0.0

### Added

-   Add MySQL 8.0+ and MariaDB 10.2+ support alongside PostgreSQL. Database
    views and SLA calculation functions are selected through an explicit
    adapter dialect.
-   Provide an adapter-neutral Ruby service for the on-demand SLA explanation
    view, preserving the same diagnostic output on every supported database.

### Performance

-   Reduce repeated holiday lookups in SLA level and spent-time calculations,
    and enumerate level candidates day by day to avoid recursive CTE limits on
    long-running issues.
-   Keep cache purges efficient and portable with scoped `DELETE` operations.

### Compatibility

-   Preserve the 2.2.x cache permissions and PATCH-only mutation routes.
-   Preserve and validate the ordered, non-null `sla_types.position` migration
    on PostgreSQL, MySQL and MariaDB.

------------------------------------------------------------------------

## 2.2.2 (Stable - Redmine 6.x)

### Security

-   Require `manage_sla` on every affected project before refreshing,
    deleting or purging SLA caches; users with `view_sla` keep read-only
    access to caches belonging to issues they can see.
-   Keep global cache purges restricted to administrators and prevent a
    project-scoped request from mutating caches belonging to another project.
-   Replace state-changing cache refresh and purge `GET` routes with `PATCH`
    routes so Rails applies its normal CSRF protection.

------------------------------------------------------------------------

## 2.2.1 (Stable - Redmine 6.x)

### Fixed

-   Fix upgrades from versions created before SLA type ordering: existing
    `sla_types` now receive deterministic positions from `1` to `N` in their
    previous creation order, and the resulting column is enforced as non-null.
-   Make the position backfill work across PostgreSQL, MySQL/MariaDB and SQLite
    instead of relying on PostgreSQL-specific SQL.

------------------------------------------------------------------------

## 2.2.0 (Stable - Redmine 6.x)

### Added

-   Add: SLA types can now be reordered from a dedicated, drag-and-drop
    `/sla/types` list (Redmine core's own `reorder_handle`/
    `positionedItems`, the same mechanism used for Tracker/IssueStatus).
    The order now applies everywhere a SLA type is displayed: issue
    gauges, the "Explain" view, issue/time-entry columns, and the SLA
    Level Terms editing matrix — previously always shown in creation
    (id) order. Reordering is active only when the list is in its
    natural state (no filter, sorted by position, single page); filtering,
    sorting and CSV export keep working the rest of the time.
-   Add: the SLA Level Terms matrix now masks SLA types that have no term
    yet for the current level once it has at least one — a level being
    set up for the first time still shows every type, but a populated one
    only shows its used types by default, with a "Show hidden SLA types"
    toggle to reveal the rest.

### Changed

-   Change: rewrite the SLA Level Terms matrix to Redmine's native
    `table.list` look, dropping the hand-rolled inline-style borders and a
    colspan/rowspan corner-label trick.

### Documentation

-   Doc: documentation screenshots no longer include Redmine's `#header`/
    `#footer` chrome and are auto-trimmed to their actual content instead
    of the blank space Redmine reserves below short forms — cuts
    `doc/screenshots` from 19MB to 16MB despite adding 10 previously
    missing "Explain" screenshots.

------------------------------------------------------------------------

## 2.1.7 (Stable - Redmine 6.x)

### Refactoring

-   Refactor: `SlaCache`, `Issue` and `TimeEntry` each defined a
    `get_sla_respect_<id>` accessor (and `SlaCache` also
    `get_sla_remain/spent/term_<id>`) per `SlaType`, via `define_method`
    loops run once at boot and patched on creation through
    `SlaTypesController#post_create`/`post_destroy` — except
    `post_destroy` was never actually called from `destroy`, leaving
    dangling accessor methods on all three classes after deleting a
    SlaType. Replaced with a generic `method_missing`/`respond_to_missing?`
    on each class that resolves `get_sla_*_<id>` for any id without
    predefining it, so a SlaType works immediately whether created before
    or after the server booted.

------------------------------------------------------------------------

## 2.1.6 (Stable - Redmine 6.x)

### Documentation

-   Doc: replace `doc/images/redmine_sla_issue_patch.png`, which no longer
    matched the plugin's current rendering, with an up-to-date capture.

------------------------------------------------------------------------

## 2.1.5 (Stable - Redmine 6.x)

### Fixed

-   Fix: `bar - rounded` gauge fill rendered as a near-perfect circle
    around ~20% (its 12px `border-radius` and the filled width both
    landing close to half the bar's height at that point) — lowered the
    radius to 8px so it stays visibly rounded without ever fully closing
    into a circle. Added a 12px `min-width` floor so the fill stays a
    visible rounded pill below ~16px, and hides the fill outright under
    4% instead of showing a disproportionate sliver.
-   Fix: `pie - flat` ring widened from 6px to 10px (disc grown from 56px
    to 64px to compensate) for legibility — the narrower ring cramped the
    label, most noticeably the longer `>100%` text.

------------------------------------------------------------------------

## 2.1.4 (Stable - Redmine 6.x)

### Performance

-   Perf: `SlaCache.purge`/`SlaCacheSpent.purge` (project-scoped branch) and
    `SlaCache.destroy_by_issue_id` now use `delete_all` instead of
    `destroy_all` — neither model has callbacks, and
    `sla_cache_spents.sla_cache_id` has an `ON DELETE CASCADE` foreign key,
    so a single `DELETE` statement is equivalent and considerably faster on
    large volumes.

------------------------------------------------------------------------

## 2.1.3 (Stable - Redmine 6.x)

### Fixed

-   Fix: `IssueQueryPatch#available_filters_with_sla_issue` logged three
    routine execution traces at `error` level, polluting production logs
    with non-error noise every time the issue list filters are built.
    Downgraded to `debug`.

------------------------------------------------------------------------

## 2.1.2 (Stable - Redmine 6.x)

### Fixed

-   Fix: `SlaPriority.create(sla_level.custom_field_id).all` used instead of
    an unconditional `IssuePriority.all.index_by(&:name)` when generating
    SLA level term documentation fixtures — the previous code coincidentally
    matched native priority names against custom-field enumeration ids
    (`PG::ForeignKeyViolation` when the ids don't align), silently producing
    wrong terms for custom-field-based SLA levels like EXAMPLE-04's.

### Documentation

-   Doc: rewrite EXAMPLE-04 section 5 to reflect the real 3-custom-field
    scenario (the field actually used for SLA priority, plus two
    intentional counter-examples showing the "required, single-value"
    eligibility filter), and fix stale references throughout (old
    Bronze/Silver/Gold terminology, "SLA Priority" instead of
    `SlaPriorityScf`).
-   Doc: regenerate all screenshots in `doc/screenshots/example-{01..05}`
    now that the capture helper no longer mispositions the sticky header or
    crops full-page captures (see 2.1.1).
-   Doc: mention the `documentation` test suite in `doc/TESTING.md` (it was
    already documented in `doc/TASKS.md` but missing from the test-suite
    walkthrough).

------------------------------------------------------------------------

## 2.1.1 (Stable - Redmine 6.x)

### Added

-   Add: on-demand "Explain" diagnostic view for a single issue's SLA
    calculation (`sla_caches#explain`, linked from the issue's SLA block to
    users with `manage_sla`). Shows which SLA level/calendar matched (or why
    none did), a recap of the calendar's business hours, and a day-by-day
    breakdown of time spent per SLA type — surfacing holidays/weekends
    hidden inside a long-running status interval. Read-only, dedicated SQL
    functions (`sla_explain_level`, `sla_explain_spent`), nothing persisted,
    never called from the normal calculation path.

### Fixed

-   Fix: the day-by-day breakdown in "Explain" no longer explodes into one
    row per calendar day for an untracked trailing status interval (e.g. a
    long-closed issue, whose last interval extends to now) — collapsed to a
    single summary row since an untracked interval always contributes 0
    minutes regardless of length.
-   Fix: documentation screenshot capture (`take_doc_screenshot`) no longer
    mispositions Redmine's sticky "Jump to a project..." header or crops
    the bottom of full-page captures — the emulated viewport is now sized
    to the page's actual content height, measured at capture width.

### Documentation

-   Doc: new "Explain" section in EXAMPLE-01 with screenshots illustrating
    a same-day and a cross-day status change.

------------------------------------------------------------------------

## 2.1.0 (Stable - Redmine 6.x)

### Removed

-   Remove: the never-implemented `SlaLog` logging subsystem — model,
    `sla_log_level` setting and settings tab, `sla_log_levels` enum on
    `Sla`, and the `sla_logs`/`sla_log_level` database objects (migration
    `202111112021018`). Scaffolded in 2.0.4 but never wired to any
    calculation path.
-   Remove: the unused `sla_cache_ttl` setting and its settings tab — never
    read anywhere in the codebase.

### Documentation

-   Doc: drop the "SLA Error logs" and "SLA Cache management" sections from
    `doc/SETTINGS.md` (settings removed above).
-   Doc: update the README roadmap — remove items already implemented
    ("Group issues by SLA compliance", "Column visibility based on module
    access") and clarify that SLA export is already available (only import
    remains open).
-   Doc: remove `sla_logs` references from `doc/MCD.md`.

------------------------------------------------------------------------

## 2.0.4 (Stable - Redmine 6.x)

### Security

-   Fix: replace `User.current.admin?` with `visible?` check in context menus
    to apply proper role-based visibility (PR #43).
-   Fix: SQL injection via `sanitize_sql` in `SlaCache` and `SlaCacheSpent`
    (PR #36).

### Bug Fixes

-   Fix: duplicate `validates_uniqueness_of` in `SlaSchedule` removed (PR #42).
-   Fix: improved error handling in `refresh` action and priority lookup
    (PR #41).
-   Fix: schedule time normalization and status path resolution (PR #36).

### Performance

-   Perf: memoize `get_sla_cache`, `get_sla_term` and `get_sla_spent` on
    `Issue` to avoid redundant queries (PR #38).
-   Perf: fix N+1 queries and duplicate `default_scope` in SLA models (PR #37).

### Refactoring

-   Refactor: extract `build_sla_column` to eliminate duplication in
    `available_columns` (PR #39).

### Testing

-   Fix: replace `assert_equal` path comparison with `assert_current_path`
    in system tests (PR #40).
-   Fix: add `include Redmine::I18n` to `SlaSchedule` so the
    `sla_schedules_inconsistency` validator can call `l()` as an instance
    method (was raising `NoMethodError` in unit tests).
-   Test: comprehensive unit tests for all models — `SlaSchedule`,
    `SlaHoliday`, `SlaCalendarHoliday`, `SlaStatus`, `SlaType`,
    `SlaLevelTerm`, `SlaProjectTracker`, `SlaCache`, `SlaCacheSpent`,
    `SlaViewJournal`, `SlaLog` — covering presence, uniqueness,
    numericality, inconsistency and read-only constraints.
-   Test: version consistency suite (`sla_plugin_version_test`) verifying
    semver format, plugin registry alignment and CHANGELOG coverage.
-   Test: context\_menu authorization for `SlaCache` — non-admin users
    with `:view_sla` now correctly see the show link (regression guard for
    PR #43).
-   Test: functional test suites for `SlaSchedulesController` and
    `SlaProjectTrackersController` (both were completely untested),
    covering all CRUD actions and context\_menu across all user roles.

------------------------------------------------------------------------

## 2.0.3 (Stable - Redmine 6.x)

### Documentation

-   Major improvement of project documentation.
-   Harmonization of examples structure.
-   Alignment between YAML fixtures and rendered UI behavior.
-   Improved screenshots organization in `doc/screenshots/example-*`.

### Maintenance

-   Minor comment corrections.
-   Internal documentation cleanup.
-   Improved readability of test fixtures and examples.

------------------------------------------------------------------------

## 2.0.2 (Stable - Redmine 6.x)

### Refactoring & Stabilization

-   Complete rewrite and stabilization of the test suite.
-   Reorganization of test architecture (unit, system, documentation).
-   Improved compatibility reliability with Redmine 6.x.

### Testing

-   Introduction of documentation-driven test suite.
-   New base test classes:
    -   `ApplicationSlaDocumentationTestCase`
    -   `ApplicationSystemTestCase`
-   Improved Capybara / Selenium integration.
-   Deterministic test ordering and suite selection via `SUITE`
    environment variable.

### Internal Improvements

-   Ruby 3 keyword arguments compatibility adjustments.
-   Fixture loading refactor.
-   Various internal cleanups.

------------------------------------------------------------------------

## 2.0.1 (Stable - Redmine 6.x)

### Improvements

-   Initial Redmine 6 compatibility adjustments.
-   Structural updates preparing the 2.0 stabilization.
-   SLA computation and rendering fixes.

------------------------------------------------------------------------

## 2.0.0 (Stable - Compatible Redmine 6)

-   Official support for Redmine 6.x.
-   Rails / ActiveRecord compatibility adjustments.

------------------------------------------------------------------------

## 1.0.0 (Stable - Compatible Redmine 5)

-   First major stable release.
-   Compatibility updated for Redmine 5.x.

------------------------------------------------------------------------

## 0.0.9

-   First public development release.
