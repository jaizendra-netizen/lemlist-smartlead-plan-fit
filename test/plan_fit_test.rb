# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/lemlist_smartlead_plan_fit"

class PlanFitTest < Minitest::Test
  Q = LemlistSmartleadPlanFit

  def need(**kw)
    Q::Need.new(**{ sends: 5_000, contacts: 0, api: false, webhooks: false, linkedin: false, users: 1, clients: 0,
                    prospect_emails: 0, billing: :monthly, months: 1, import: 0 }.merge(kw))
  end

  def test_small_job_entry_plans
    q = Q.quote(need)
    assert_equal "lemlist Email 50k", q[:lemlist][:name]
    assert_in_delta 69.0, q[:lemlist][:cost], 0.001
    assert_equal "Smartlead Base", q[:smartlead][:name]
    assert_in_delta 39.0, q[:smartlead][:cost], 0.001
  end

  def test_annual_prices_total_twelve_months
    q = Q.quote(need(billing: :annual))
    assert_in_delta 55.0 * 12, q[:lemlist][:cost], 0.001
    assert_in_delta 32.0 * 12, q[:smartlead][:cost], 0.001
  end

  def test_api_pushes_smartlead_to_pro_but_not_lemlist
    q = Q.quote(need(api: true))
    assert_in_delta 69.0, q[:lemlist][:cost], 0.001
    assert_equal "Smartlead Pro", q[:smartlead][:name]
    assert_in_delta 94.0, q[:smartlead][:cost], 0.001
  end

  def test_linkedin_switches_lemlist_to_multichannel_per_user
    q = Q.quote(need(linkedin: true, users: 3, billing: :annual))
    assert_equal "lemlist Multichannel", q[:lemlist][:name]
    assert_in_delta 87.0 * 3 * 12, q[:lemlist][:cost], 0.001
    assert_includes q[:smartlead][:notes].join, "not stated"
  end

  def test_client_workspaces_cost_29_each_on_pro
    q = Q.quote(need(clients: 4))
    assert_equal "Smartlead Pro", q[:smartlead][:name]
    assert_in_delta 94.0 + 29.0 * 4, q[:smartlead][:cost], 0.001
  end

  def test_smartprospect_add_on_on_pro_and_included_on_smart
    q = Q.quote(need(sends: 80_000, prospect_emails: 20_000))
    assert_equal "Smartlead Pro", q[:smartlead][:name]
    assert_in_delta 94.0 + 59.0, q[:smartlead][:cost], 0.001
    q2 = Q.quote(need(sends: 140_000, prospect_emails: 40_000))
    assert_equal "Smartlead Smart", q2[:smartlead][:name]
    assert_in_delta 174.0, q2[:smartlead][:cost], 0.001
  end

  def test_lemlist_lead_credits_round_up_to_add_on_units
    q = Q.quote(need(prospect_emails: 900))
    assert_in_delta 20.0 * 3, q[:lemlist][:leads], 0.001
    assert_includes q[:lemlist][:notes].join, "more than once"
  end

  def test_prime_beyond_three_workspaces_is_not_stated
    q = Q.quote(need(sends: 400_000, clients: 5))
    assert_equal "Smartlead Prime", q[:smartlead][:name]
    assert_in_delta 379.0, q[:smartlead][:cost], 0.001
    assert_includes q[:smartlead][:notes].join, "not stated"
  end

  def test_over_top_plan_is_reported_not_priced
    q = Q.quote(need(sends: 2_000_000))
    assert_nil q[:lemlist][:name]
    assert_nil q[:smartlead][:name]
  end

  def test_import_calls
    q = Q.quote(need(import: 9_000))
    assert_equal 18, q[:import][:lemlist_calls]
    assert_equal 23, q[:import][:smartlead_calls]
    assert_equal [1, 1], q[:import][:smartlead_minutes].map { |m| [m, 1].min }
  end

  def test_validation_rejects_bad_input
    assert_raises(ArgumentError) { Q.quote(need(sends: 0)) }
    assert_raises(ArgumentError) { Q.quote(need(billing: :weekly)) }
  end
end
