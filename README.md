# Redmine SLA

![Redmine Version](https://img.shields.io/badge/Redmine-5.x+-blue)
![Ruby](https://img.shields.io/badge/Ruby-3.0+-red)
![Rails](https://img.shields.io/badge/Rails-6.1+-brightgreen)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-11+-blue)
![MySQL](https://img.shields.io/badge/MySQL-8.0+-blue)
![MariaDB](https://img.shields.io/badge/MariaDB-10.2+-blue)
![License](https://img.shields.io/github/license/likehopper/redmine_sla)

![Redmine SLA - Issue Patch](doc/images/redmine_sla_issue_patch.png)

------------------------------------------------------------------------

## Overview

Current version: **3.7.3**. See the [changelog](CHANGELOG.md) for release details.

-   Website: https://github.com/likehopper/redmine_sla
-   Code repository: git@github.com:likehopper/redmine_sla.git
-   Redmine plugins directory:
    https://www.redmine.org/plugins/redmine_sla

------------------------------------------------------------------------

## Digest

**redmine_sla** provides advanced Service Level Agreement management for
Redmine.

It enables precise SLA computation based on:

-   Project trackers
-   Working calendars (HO / HNO)
-   SLA levels and priorities
-   Response and resolution terms
-   Database-native time-based procedures

SLA compliance is calculated directly at the database level using
PostgreSQL or MySQL/MariaDB stored procedures, ensuring:

-   Deterministic computation
-   Accurate working-hours handling
-   High performance on large datasets

------------------------------------------------------------------------

## Why redmine_sla?

Many SLA implementations rely exclusively on Ruby time computations.

This plugin delegates SLA calculation to **database stored
procedures**, allowing:

-   Accurate handling of working schedules
-   Holiday-aware deadlines
-   Efficient computation on large issue volumes
-   Predictable and reproducible results

The engine is designed for production environments.

------------------------------------------------------------------------

## Core Concepts

    SLA
     ├── SLA Level
     │     └── SLA Terms (Response / Resolution)
     ├── SLA Calendar
     │     ├── Weekly Schedule
     │     └── Holidays
     └── SLA Status Mapping

An **SLA** is the top-level contract (e.g. "Gold Support", "Standard
Support"). It is assigned to one or more **project / tracker** pairs, so
the same SLA definition can be reused across several projects.

An SLA is broken down into one or more **SLA Levels**. Each level pairs
the SLA with a single **SLA Calendar** and groups the actual **SLA
Terms**: for every combination of **SLA Type** (e.g. Response,
Resolution) and **priority** — either a native Redmine issue priority or
a custom field value — a term defines the committed duration, in
minutes.

An **SLA Calendar** describes when the clock actually runs:

-   **Weekly Schedule**: working hours per day of week (HO / HNO),
    used to suspend or resume the countdown outside business hours.
-   **Holidays**: non-working days shared across calendars. The
    `match` flag decides whether time is simply suspended on that
    day, or whether an SLA already running is allowed to continue
    through it.

**SLA Status Mapping** links each **SLA Type** to the Redmine issue
statuses it should track — for instance "Response" usually maps to the
"New" status only, while "Resolution" maps to every status prior to
closure ("New", "Assigned", "Feedback", ...). This mapping tells the
database procedures which time ranges to accumulate for each type of
commitment, independently of any particular SLA, and is what the
diagram's "SLA Status Mapping" branch and "SLA Calendar" branch stand
for: both are reusable building blocks referenced by SLA Levels/Types
rather than data private to a single SLA.

At runtime, the calculation engine combines Terms + Calendar + Status
Mapping to compute compliance for every issue in scope — see [SLA
Compute Explanation](doc/COMPUTE.md) for the underlying algorithm.

------------------------------------------------------------------------

## Features

### Core Engine

-   PostgreSQL PL/pgSQL or MySQL/MariaDB SLA computation
-   Working calendar awareness (HO / HNO)
-   Response & resolution deadlines
-   SLA compliance percentage
-   Configurable update step
-   Configurable calculation time zone

### Administration (Global Level)

Fully manageable through UI and REST API:

-   SLAs
-   SLA Types
-   SLA Statuses
-   SLA Holidays (with public holiday import)
-   SLA Calendars
-   Weekly schedules
-   Calendar-specific holidays
-   SLA Levels
-   SLA Terms

### Project Integration

-   SLA assignment per tracker
-   Role-based permissions
-   SLA visibility control
-   SLA columns in issue list
-   SLA column and filter in the project lists (user and administration)
-   SLA filtering
-   SLA summary in issue view
-   Responsive display

### Time Logs

-   SLA filtering
-   SLA columns in time log list

### Automation

-   Manual SLA update task
-   Cron-based update support
-   CSV-based fixture builder

------------------------------------------------------------------------

## Localisations

-   English
-   French

------------------------------------------------------------------------

## Roadmap (Non-Prioritized)

### UX Improvements

-   Graphical schedule editor
-   Tabular SLA term editor
-   Improved calendar visualization

### Functional Extensions

-   Per-project time zone
-   Alert thresholds & notifications
-   SLA import (CSV export already available)
-   SLA summary in issue reports

### Technical Improvements

-   Cache invalidation strategy
-   Full functional test coverage

------------------------------------------------------------------------

# Installation

## Prerequisites

| Name               | requirement                                       |
|--------------------|---------------------------------------------------|
| `Redmine`          | >= 5.0                                            |
| `Ruby`             | >= 3.0                                            |
| `Rails`            | >= 6.1                                            |
| `Database`         | PostgreSQL >= 11, MySQL >= 8.0 or MariaDB >= 10.2 |

Version **3.3.3** has been checked on Redmine **5.1.13, 6.1.4 and 7.0.1**,
with unit, functional, API and Chromium tests on PostgreSQL, MariaDB and strict
MySQL. See the [compatibility matrix](doc/TESTING.md#version-333-issue-sla-block-for-configured-trackers)
for exact runtime versions and results.

------------------------------------------------------------------------

### ⚠ Database Requirement

This plugin relies on database-native views and stored procedures, and
therefore requires the SQL schema format. In `config/application.rb`:

``` ruby
config.active_record.schema_format = :sql
```

This is mandatory for every supported database.

SQLite is **not supported**.

------------------------------------------------------------------------

### Database Configuration

#### PostgreSQL

Ensure PostgreSQL datestyle is set to ISO:

``` sql
ALTER DATABASE "redmine_db" SET datestyle="ISO,MDY";
```

Recommended configuration:

``` ruby
config.active_record.default_timezone = :local
```

Prefer global timezone configuration set to:

    Etc/UTC

#### MySQL / MariaDB

Before migrating the plugin:

-   Load the server time-zone tables, which are required by SLA timestamp
    conversions:

    ``` bash
    mysql_tzinfo_to_sql /usr/share/zoneinfo | mysql -u root -p mysql
    ```

-   If binary logging is enabled, allow the migration to create stored
    functions:

    ``` sql
    SET GLOBAL log_bin_trust_function_creators = 1;
    ```

    The setting can be made persistent with
    `log_bin_trust_function_creators = 1` under `[mysqld]`.

Use `Etc/UTC` as the server-wide time zone where possible.

------------------------------------------------------------------------

## Install

1.  Copy `redmine_sla` into Redmine's `plugins` directory\
2.  Run:

``` bash
bundle install
```

3.  Migrate:

``` bash
rake redmine:plugins:migrate NAME=redmine_sla
```

4.  Restart application server

Plugin is ready to use.

------------------------------------------------------------------------

## Upgrade

Back up the database, update the plugin files, run the plugin migrations, then
restart Redmine:

```sh
bundle exec rake redmine:plugins:migrate NAME=redmine_sla RAILS_ENV=production
```

Read the [changelog](CHANGELOG.md) for version-specific requirements, cache
recalculation steps, and compatibility notes before upgrading.

------------------------------------------------------------------------

## Uninstall

``` bash
rake redmine:plugins:migrate NAME=redmine_sla VERSION=0
```

Then remove the plugin folder:

``` bash
rm -r redmine_sla
```

Restart application server.

------------------------------------------------------------------------

# Documentation

-   [Contributing](CONTRIBUTING.md)
-   [Code of Conduct](CODE_OF_CONDUCT.md)
-   [Security policy](SECURITY.md)
-   [Testing](doc/TESTING.md)
-   [Query scopes and Ruby integrations](doc/DEVELOPMENT.md)
-   [Conceptual Data Model](doc/MCD.md)
-   [Step-by-step use case](doc/USECASE.md)
    -   [Example 01](doc/EXAMPLE-01.md)
    -   [Example 02](doc/EXAMPLE-02.md)
    -   [Example 03](doc/EXAMPLE-03.md)
    -   [Example 04](doc/EXAMPLE-04.md)
    -   [Example 05](doc/EXAMPLE-05.md)
    -   [Example 06](doc/EXAMPLE-06.md)
-   [SLA Compute Explanation](doc/COMPUTE.md)
-   [Plugin settings](doc/SETTINGS.md)
-   [Projects with SLA](doc/PROJECT_LISTS.md)
-   [Public holiday import](doc/HOLIDAY_IMPORT.md)
-   [API Rest for SLA](doc/API.md)
-   [Tasks](doc/TASKS.md)
-   [Change log](CHANGELOG.md)
-   [License](LICENSE)

------------------------------------------------------------------------

## Credits

The icon set can be selected in the plugin settings. See [Icon sets](doc/ICON_SETS.md).

Flaticon icons were created by [Magnific](https://www.flaticon.com/fr/auteurs/magnific)
on [Flaticon](https://www.flaticon.com/). See [image credits](assets/images/icon_sets/flaticon/CREDITS.md).

SVG icons from [Tabler Icons](https://tabler.io/icons) (MIT, (c) 2020-2024 Pawel Kuna),
the same set Redmine core uses. The plugin's own are in `assets/images/icon_sets/tabler/icons.svg`.

### Contributors

Thanks to everyone who contributed to the plugin:

- [pythonbrad](https://github.com/pythonbrad) (Brady Fomegne): fixed the
  QueriesHelper conflict with Additionals and other plugins that use `prepend`
  ([#116](https://github.com/likehopper/redmine_sla/pull/116)).
- [rammuralidhar](https://github.com/rammuralidhar): grouping by related issues
  and SLA level display in time entries ([#10](https://github.com/likehopper/redmine_sla/pull/10)).
- [tlaguz](https://github.com/tlaguz): Rails 7.1 and Zeitwerk compatibility
  ([#22](https://github.com/likehopper/redmine_sla/pull/22)).
- [sandrrero4](https://github.com/sandrrero4): namespacing fix
  ([#29](https://github.com/likehopper/redmine_sla/pull/29)).
- [joaoperfig](https://github.com/joaoperfig): Tabler icon set
  ([#89](https://github.com/likehopper/redmine_sla/pull/89)).
- [nezoplus](https://github.com/nezoplus): reported the PostgreSQL bigint
  compatibility issue and the spent time of status changes in the same minute
  ([#111](https://github.com/likehopper/redmine_sla/issues/111), [#110](https://github.com/likehopper/redmine_sla/issues/110)).
- [Aldmors](https://github.com/Aldmors): reported the startup regression in 3.6.0
  ([#102](https://github.com/likehopper/redmine_sla/issues/102)).
- [mistermano](https://github.com/mistermano): detailed reports on SQL, startup,
  and logging problems ([#27](https://github.com/likehopper/redmine_sla/issues/27),
  [#28](https://github.com/likehopper/redmine_sla/issues/28),
  [#31](https://github.com/likehopper/redmine_sla/issues/31),
  [#32](https://github.com/likehopper/redmine_sla/issues/32)).
- [wojciech-zurek](https://github.com/wojciech-zurek): reported and tested
  Redmine 6 compatibility ([#23](https://github.com/likehopper/redmine_sla/issues/23)).
- [taskula](https://github.com/taskula): spotted outdated SLA Term documentation
  ([#20](https://github.com/likehopper/redmine_sla/issues/20)).
- [maciejbtc](https://github.com/maciejbtc) and
  [rajeevsonkhia](https://github.com/rajeevsonkhia): requested MySQL/MariaDB
  support ([#2](https://github.com/likehopper/redmine_sla/issues/2),
  [#18](https://github.com/likehopper/redmine_sla/issues/18)).
- [SerhiiZahuba](https://github.com/SerhiiZahuba): reported a cache-page error
  ([#17](https://github.com/likehopper/redmine_sla/issues/17)).
- [arjenvri](https://github.com/arjenvri): asked for an SLA chosen per issue
  ([#26](https://github.com/likehopper/redmine_sla/issues/26)).
- [vcrits](https://github.com/vcrits): reported stale SLA data after a tracker
  change and proposed a fix ([#15](https://github.com/likehopper/redmine_sla/issues/15)).
- [opino](https://github.com/opino): reported the `sla_get_date` error on a
  database migrated to PostgreSQL ([#11](https://github.com/likehopper/redmine_sla/issues/11)).
- [gu1llohm](https://github.com/gu1llohm) and
  [dynovativetech](https://github.com/dynovativetech): reported the MySQL
  migration error ([#16](https://github.com/likehopper/redmine_sla/issues/16), [#3](https://github.com/likehopper/redmine_sla/issues/3)).
- [genzo76](https://github.com/genzo76): reported an installation migration
  error ([#9](https://github.com/likehopper/redmine_sla/issues/9)).
- [vinodrenu](https://github.com/vinodrenu) and
  [trogloraspa](https://github.com/trogloraspa): feedback that led to configuration
  examples ([#7](https://github.com/likehopper/redmine_sla/issues/7),
  [#6](https://github.com/likehopper/redmine_sla/issues/6), [#5](https://github.com/likehopper/redmine_sla/issues/5)).
- [vucsetadavid](https://github.com/vucsetadavid): reported installation errors
  and confirmed the model-loading fix ([#1](https://github.com/likehopper/redmine_sla/issues/1), [#4](https://github.com/likehopper/redmine_sla/issues/4)).
