# frozen_string_literal: true
# File: redmine_sla/test/integration/sla_issue_block_test.rb
# SPDX-License-Identifier: GPL-2.0-or-later

# Redmine SLA - Redmine's Plugin
#
# This program is free software; you can redistribute it and/or
# modify it under the terms of the GNU General Public License
# as published by the Free Software Foundation; either version 2
# of the License, or (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.

require_relative '../application_sla_integration_test_case'

# Rendering and calculation boundaries of the issue SLA block.
class SlaIssueBlockTest < ApplicationSlaIntegrationTestCase
  def setup
    super
    User.current = nil
    set_language_if_valid 'en'
    @issue = Issue.find(SlaCache.find_by!(sla_level_id: 1).issue_id)
  end

  %w[admin manager].each do |login|
    test "#{login}: a tracker without SLA hides the block without calculating a level" do
      issue = Issue.find_by!(project_id: 1, tracker_id: 2)
      assert_not SlaProjectTracker.exists?(project_id: issue.project_id, tracker_id: issue.tracker_id)
      log_user(login, login)
      Issue.any_instance.expects(:get_sla_cache).never

      get "/issues/#{issue.id}"
      assert_response :success
      assert_select 'div.sla.attribute', 0
    end
  end

  test 'an SLA assigned to the same tracker in another project does not show the block' do
    issue = Issue.find_by!(subject: 'Issue in a project without SLA')
    issue.project.enable_module!(:sla)
    assert SlaProjectTracker.where(tracker_id: issue.tracker_id).exists?
    assert_not SlaProjectTracker.exists?(project_id: issue.project_id, tracker_id: issue.tracker_id)
    log_user('admin', 'admin')
    Issue.any_instance.expects(:get_sla_cache).never

    get "/issues/#{issue.id}"
    assert_response :success
    assert_select 'div.sla.attribute', 0
  end

  test 'a user without view permission skips assignment lookup and calculation' do
    log_user('reporter', 'reporter')
    SlaProjectTracker.expects(:exists?).never
    Issue.any_instance.expects(:get_sla_cache).never

    get "/issues/#{@issue.id}"
    assert_response :success
    assert_select 'div.sla.attribute', 0
  end

  test 'a disabled SLA module skips assignment lookup and calculation' do
    @issue.project.disable_module!(:sla)
    log_user('admin', 'admin')
    SlaProjectTracker.expects(:exists?).never
    Issue.any_instance.expects(:get_sla_cache).never

    get "/issues/#{@issue.id}"
    assert_response :success
    assert_select 'div.sla.attribute', 0
  end

  { 'manager' => 1, 'developer' => 0 }.each do |login, block_count|
    test "#{login}: an assigned SLA with no matching level offers explanations only to managers" do
      assignment = SlaProjectTracker.find_by!(project_id: @issue.project_id, tracker_id: @issue.tracker_id)
      assignment.update!(sla: Sla.create!(name: 'SLA without applicable levels'))
      assert_nil Issue.find(@issue.id).get_sla_cache
      log_user(login, login)

      get "/issues/#{@issue.id}"
      assert_response :success
      assert_select 'div.sla.attribute', block_count
      assert_select "div.sla.attribute a[href='/issues/#{@issue.id}/sla_explain']", block_count
    end
  end

  test 'a reader sees the level name and the spent over term values' do
    log_user('developer', 'developer')

    get "/issues/#{@issue.id}"
    assert_response :success
    assert_select 'div.sla.attribute a', text: SlaLevel.find(1).name
    assert_select 'div.sla.attribute strong', minimum: 1
    assert_select 'div.sla.attribute td', text: %r{/}
  end

  test 'a zero term remains respected until time is spent' do
    @issue.update_column(:status_id, IssueStatus.where(is_closed: false).first.id)
    log_user('developer', 'developer')
    Issue.any_instance.stubs(:get_sla_term).returns(0)

    [0, 1].each do |spent|
      Issue.any_instance.stubs(:get_sla_spent).returns(spent)
      get "/issues/#{@issue.id}"
      assert_response :success
      assert_select 'div.sla.attribute td', text: /#{spent}m.*0m/
      assert_select "div.sla.attribute .sla_display.#{spent.zero? ? 'warn' : 'fail'}"
    end
  end

  test 'a closed issue fails its SLA as soon as spent time exceeds the term' do
    @issue.update_column(:status_id, IssueStatus.find_by!(is_closed: true).id)
    log_user('developer', 'developer')
    Issue.any_instance.stubs(:get_sla_term).returns(240)

    { 240 => 'doneok', 241 => 'doneko' }.each do |spent, indicator|
      Issue.any_instance.stubs(:get_sla_spent).returns(spent)
      get "/issues/#{@issue.id}"
      assert_response :success
      assert_select "div.sla.attribute .sla_display.#{indicator}",
                    text: spent == 240 ? '100%' : '>100%'
    end
  end

  test 'a member without view permission does not receive the level name' do
    log_user('reporter', 'reporter')

    get "/issues/#{@issue.id}"
    assert_response :success
    assert_select 'div.sla.attribute', 0
    assert_level_name_hidden
  end

  test 'anonymous, non-members and members of other projects do not see the block on a public project' do
    @issue.project.update_column(:is_public, true)
    [Role.anonymous, Role.non_member].each { |role| role.add_permission!(:view_issues) }
    # sysadmin holds view_sla in projects 2 and 3 only.
    assert User.find_by_login!('sysadmin').allowed_to?(:view_sla, nil, global: true)

    with_settings login_required: '0' do
      get "/issues/#{@issue.id}"
      assert_response :success
      assert_select 'div.sla.attribute', 0
      assert_level_name_hidden

      %w[other sysadmin].each do |login|
        reset!
        log_user(login, login)
        get "/issues/#{@issue.id}"
        assert_response :success
        assert_select 'div.sla.attribute', 0
        assert_level_name_hidden
      end
    end
  end

  test 'a reader sees the applicable level without a management link' do
    log_user('developer', 'developer')

    get "/issues/#{@issue.id}"
    assert_response :success
    assert_select 'div.sla.attribute', 1
    assert_select 'div.sla.attribute a[href="/sla/levels/1"]'
    assert_select "div.sla.attribute a[href='/issues/#{@issue.id}/sla_explain']", 0
  end

  private

  def assert_level_name_hidden
    assert_equal 1, @issue.get_sla_cache.sla_level_id
    assert_not response.body.include?(SlaLevel.find(1).name), 'issue page exposes the SLA level'
  end
end
