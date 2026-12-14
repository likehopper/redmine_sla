# frozen_string_literal: true
# SPDX-License-Identifier: GPL-2.0-or-later

require File.expand_path('../../application_sla_units_test_case', __FILE__)
require Rails.root.join('plugins/redmine_sla/db/migrate/202111112021031_order_tied_sla_status_events')

class SlaStatusHistoryTest < ApplicationSlaUnitsTestCase
  # Status changes in the same normalized minute must keep their journal order
  # in both the inline sla_get_spent history and the views used by explain.
  def assert_tied_status_spent(subject, gti, gtr)
    issue = Issue.find_by!(project: Project.find_by!(identifier: 'project-sla-tests-tma'), subject: subject)
    explanation = RedmineSla::SlaExplanation.new(issue)

    assert_equal gti, issue.get_sla_spent(1)
    assert_equal gtr, issue.get_sla_spent(2)
    assert_equal gti, explanation.spent(1).sum { |row| row['minutes_counted'] }
    assert_equal gtr, explanation.spent(2).sum { |row| row['minutes_counted'] }
  end

  test 'a status changed twice in one minute counts the earlier status for no time' do
    # 30 min in New before Assigned, which lasts 0 minutes until Resolved.
    assert_tied_status_spent('Bug assigned then resolved in one minute', 30, 30)
  end

  test 'the last of two status changes in one minute stays the current status' do
    # Seven changes after closing share one minute. Enough rows for the
    # database to reorder ties: each status lasts 0 minutes, and Resolved,
    # which is not counted, runs until now.
    assert_tied_status_spent('Bug reopened then resolved in one minute', 30, 90)
  end

  test 'migration purges the spent cache of issues with tied status events only' do
    # CREATE VIEW/FUNCTION commit implicitly on MySQL/MariaDB, which would
    # end the transaction isolating this test.
    skip 'PostgreSQL only' unless RedmineSla::DbDialect.adapter == :postgresql

    tma = Project.find_by!(identifier: 'project-sla-tests-tma')
    tied = Issue.find_by!(project: tma, subject: 'Bug assigned then resolved in one minute')
    untied = Issue.find_by!(project: tma, subject: 'Bug with simple SLA')
    tied.get_sla_spent(1)
    untied.get_sla_spent(1)

    # Simulate an interrupted migration that already dropped the dependent view.
    ActiveRecord::Base.connection.execute('DROP VIEW sla_view_roll_statuses')
    OrderTiedSlaStatusEvents.new.migrate(:up)

    assert_not SlaCacheSpent.where(issue_id: tied.id).exists?
    assert SlaCacheSpent.where(issue_id: untied.id).exists?
    assert_equal 30, Issue.find(tied.id).get_sla_spent(1)
  end

  test 'unrelated journal entries do not change the initial counted status' do
    issue = Issue.find_by!(project_id: 1, subject: 'Bug with simple SLA')
    # Notes and non-status details precede and follow the real changes.
    50.times do |offset|
      journal_id = Journal.maximum(:id) + 1
      Journal.insert_all!([{id: journal_id, journalized_type: 'Issue',
        journalized_id: issue.id, user_id: 1, notes: 'Unrelated note',
        created_on: issue.created_on + offset.minutes}])
      JournalDetail.insert_all!([{journal_id: journal_id, property: 'attr',
        prop_key: 'subject', old_value: 'Before', value: 'After'}])
    end
    SlaCacheSpent.where(issue_id: issue.id).delete_all

    assert_equal 30, SlaCacheSpent.find_by_issue_and_type_id(issue, 1).spent
    assert_equal 90, SlaCacheSpent.find_by_issue_and_type_id(issue, 2).spent
  end

  test 'an issue without status changes falls back to its current status' do
    issue = Issue.find_by!(project_id: 1, subject: 'Bug with simple SLA')
    JournalDetail.where(journal_id: Journal.where(journalized_id: issue.id,
      journalized_type: 'Issue').select(:id)).delete_all
    # The closed status now counts: the whole two-hour lifetime must count,
    # whether the issue has comment-only journals or no journals at all.
    SlaStatus.create!(sla_type_id: 2, status_id: issue.status_id)
    SlaCacheSpent.where(issue_id: issue.id).delete_all
    assert_equal 120, SlaCacheSpent.find_by_issue_and_type_id(issue, 2).spent

    Journal.where(journalized_id: issue.id, journalized_type: 'Issue').delete_all
    SlaCacheSpent.where(issue_id: issue.id).delete_all
    assert_equal 120, SlaCacheSpent.find_by_issue_and_type_id(issue, 2).spent
  end

  test 'history bounds use the configured timezone' do
    issue = Issue.find_by!(project_id: 1, subject: 'Bug with simple SLA')
    JournalDetail.where(journal_id: Journal.where(journalized_id: issue.id,
      journalized_type: 'Issue').select(:id)).delete_all
    SlaStatus.create!(sla_type_id: 2, status_id: issue.status_id)
    SlaCache.where(issue_id: issue.id).delete_all

    # with_settings also restores Redmine's in-memory settings cache, which a
    # transaction rollback leaves untouched.
    with_settings plugin_redmine_sla: Setting.plugin_redmine_sla.merge('sla_time_zone' => 'America/New_York') do
      # 10:00-12:00 UTC is before this calendar opens at 09:00 in New York.
      assert_equal 0, SlaCacheSpent.find_by_issue_and_type_id(issue, 2).spent
    end
  end

end
