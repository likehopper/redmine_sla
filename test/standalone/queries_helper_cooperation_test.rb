# frozen_string_literal: true
# SPDX-License-Identifier: GPL-2.0-or-later

require 'minitest/autorun'

module RedmineSla
  module Patches
    module ColumnHeadersPatch; end
  end
  module Helpers
    module SlaRenderingHelper; end
  end
end

class Issue; end
class TimeEntry; end
class SlaCache; end

require_relative '../../lib/redmine_sla/patches/queries_helper_patch'

class QueriesHelperCooperationTest < Minitest::Test
  Column = Struct.new(:name)

  module OtherPlugin
    def column_value(column, item, value)
      if column.name == :category && item.is_a?(Issue) && respond_to?(:link_to_issue_category)
        link_to_issue_category(item, category: value)
      else
        super
      end
    end
  end

  def test_other_plugin_loaded_before_sla
    assert_cooperative_columns(:other_first)
  end

  def test_other_plugin_loaded_after_sla
    assert_cooperative_columns(:sla_first)
  end

  private

  def assert_cooperative_columns(order)
    queries_helper = Module.new do
      def column_value(_column, _item, value)
        "Redmine: #{value}"
      end
    end

    queries_helper.prepend(OtherPlugin) if order == :other_first
    queries_helper.include(RedmineSla::Patches::QueriesHelperPatch)
    queries_helper.prepend(OtherPlugin) if order == :sla_first

    view = Class.new do
      include queries_helper

      def sla_level_url(_level, only_path:)
        only_path ? '/sla-level' : 'https://example.test/sla-level'
      end

      def sla_description_tooltip(_level)
        'SLA description'
      end

      def link_to(label, url, title:)
        "#{label}: #{url} (#{title})"
      end

      def sla_respect_icon_tag(value)
        "SLA icon: #{value}"
      end

      def link_to_issue_category(_issue, category:)
        "other plugin #{category}"
      end
    end.new
    assert_equal 'Redmine: subject', view.column_value(Column.new(:subject), Object.new, 'subject')
    assert_equal 'other plugin category', view.column_value(Column.new(:category), Issue.new, 'category')
    assert_equal 'Gold: /sla-level (SLA description)',
      view.column_value(Column.new(:get_sla_level), Issue.new, Struct.new(:name).new('Gold'))
    assert_equal 'SLA icon: true', view.column_value(Column.new(:get_sla_respect_1), Issue.new, true)
    assert_equal '', view.column_value(Column.new(:get_sla_respect_1), Issue.new, nil)
  end
end
