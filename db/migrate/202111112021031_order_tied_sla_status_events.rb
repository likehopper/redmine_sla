# frozen_string_literal: true
# SPDX-License-Identifier: GPL-2.0-or-later

class OrderTiedSlaStatusEvents < ActiveRecord::Migration[5.2]
  def up
    # Recreate both views together: the roll view depends on the journal view,
    # which gains a journal_seq column for ordering events of the same minute.
    # MySQL and MariaDB commit DDL implicitly, so a retry may find either view missing.
    execute 'DROP VIEW IF EXISTS sla_view_roll_statuses'
    execute 'DROP VIEW IF EXISTS sla_view_journal_statuses'
    execute RedmineSla::DbDialect.view_sql('sla_view_journal_statuses')
    execute RedmineSla::DbDialect.view_sql('sla_view_roll_statuses')

    execute 'DROP FUNCTION IF EXISTS sla_get_spent' if RedmineSla::DbDialect.adapter == :mysql
    execute RedmineSla::DbDialect.function_sql('sla_get_spent')

    # Incremental totals calculated before this fix cannot correct themselves.
    # Only issues with two status events in the same normalized minute are affected.
    execute <<~SQL
      DELETE FROM sla_cache_spents
      WHERE issue_id IN (
        SELECT issue_id FROM (
          SELECT issues.id AS issue_id, sla_get_date(issues.created_on) AS event_time
          FROM issues
          UNION ALL
          SELECT journals.journalized_id AS issue_id, sla_get_date(journals.created_on) AS event_time
          FROM journals
          INNER JOIN journal_details ON journal_details.journal_id = journals.id
          WHERE journal_details.property = 'attr' AND journal_details.prop_key = 'status_id'
        ) status_events
        GROUP BY issue_id, event_time
        HAVING COUNT(*) > 1
      )
    SQL
  end

  def down
    say 'Kept the deterministic status ordering and recomputable cache invalidation'
  end
end
