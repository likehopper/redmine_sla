# frozen_string_literal: true
# SPDX-License-Identifier: GPL-2.0-or-later

# Match Redmine installations whose issues.id is bigint. The cache columns
# must grow with the function arguments so large issue IDs remain storable.
class UseBigintIssueIdsInPostgresql < ActiveRecord::Migration[5.2]
  def up
    return unless RedmineSla::DbDialect.adapter == :postgresql

    execute "DROP FUNCTION IF EXISTS sla_get_spent(integer, integer)"
    execute "DROP FUNCTION IF EXISTS sla_get_spent(bigint, integer)"
    execute "DROP FUNCTION IF EXISTS sla_get_level(integer, boolean)"
    execute "DROP FUNCTION IF EXISTS sla_get_level(bigint, boolean)"

    change_column :sla_caches, :issue_id, :bigint
    change_column :sla_cache_spents, :issue_id, :bigint

    execute RedmineSla::DbDialect.function_sql('sla_get_level')
    execute RedmineSla::DbDialect.function_sql('sla_get_spent')
  end

  def down
    raise ActiveRecord::IrreversibleMigration,
          'SLA issue IDs may exceed the integer range after this migration'
  end
end
