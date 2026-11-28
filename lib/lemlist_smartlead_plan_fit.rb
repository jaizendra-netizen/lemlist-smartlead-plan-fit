# frozen_string_literal: true

# Plan and API arithmetic for the OneGTMLab comparison "lemlist vs Smartlead".
# Every figure is what that page states (verified 25 Oct 2026, read again 28 Nov 2026).
# Where the page is silent the value is nil and the report prints "not stated".
module LemlistSmartleadPlanFit
  SOURCE = "https://www.onegtmlab.dev/tool-directory/compare/lemlist-vs-smartlead"
  READ = "page verified 25 Oct 2026, read 28 Nov 2026"

  # lemlist Email plan: priced by emails a month, unlimited users and email senders, API and MCP included.
  LEMLIST_EMAIL = [
    { name: "lemlist Email 50k", emails: 50_000, monthly: 69.0, annual: 55.0 },
    { name: "lemlist Email 100k", emails: 100_000, monthly: 89.0, annual: 71.0 },
    { name: "lemlist Email 200k", emails: 200_000, monthly: 159.0, annual: 127.0 },
    { name: "lemlist Email 500k", emails: 500_000, monthly: 359.0, annual: 287.0 },
    { name: "lemlist Email 1M", emails: 1_000_000, monthly: 659.0, annual: 527.0 }
  ].freeze

  # lemlist Multichannel: per user a month, 5 senders per user, unlimited emails and messages,
  # LinkedIn automation, SMS and a dialer. Extra sender $9 a month, WhatsApp add-on $20 per user a month.
  LEMLIST_MULTI = { name: "lemlist Multichannel", monthly: 109.0, annual: 87.0, senders_per_user: 5 }.freeze
  LEMLIST_EXTRA_SENDER = 9.0
  LEMLIST_WHATSAPP = 20.0
  LEMLIST_SMS_NUMBER = 15.0

  # lemlist lead data add-on: 2,000 credits a month, "about 400 emails or 100 phones" (5 and 20 credits each).
  LEMLIST_LEADS = { monthly: 20.0, annual: 16.0, credits: 2_000, email_credits: 5, phone_credits: 20 }.freeze

  # Smartlead: plans by send volume and stored contacts; contacts nil = unlimited.
  # api: API and webhooks start on Pro. included_prospect_emails: verified SmartProspect emails a month included.
  SMARTLEAD = [
    { name: "Smartlead Base", sends: 6_000, contacts: 2_000, monthly: 39.0, annual: 32.0, api: false, prospect: 0, clients: :paid },
    { name: "Smartlead Pro", sends: 90_000, contacts: 30_000, monthly: 94.0, annual: 78.0, api: true, prospect: 0, clients: :paid },
    { name: "Smartlead Smart", sends: 150_000, contacts: nil, monthly: 174.0, annual: 144.0, api: true, prospect: 50_000, clients: :paid },
    { name: "Smartlead Prime", sends: 500_000, contacts: nil, monthly: 379.0, annual: 315.0, api: true, prospect: 170_000, clients: :three_included }
  ].freeze
  SMARTLEAD_CLIENT = 29.0 # a month each, on Pro and Smart; Prime includes 3 or more
  # SmartProspect add-on: flat $59 a month (monthly billing only) on Base (2,000 emails) or Pro (30,000).
  SMARTPROSPECT = { fee: 59.0, base: 2_000, pro: 30_000 }.freeze

  # Published API limits
  LEMLIST_BULK_ENRICH = 500        # records per call, async
  LEMLIST_PER_2S = 20              # requests per 2 seconds per key
  SMARTLEAD_LEADS_PER_CALL = 400   # leads per import request
  SMARTLEAD_TIERS = [60, 120].freeze # requests a minute; the docs do not say which plan maps to which

  Need = Struct.new(:sends, :contacts, :api, :webhooks, :linkedin, :users, :clients, :prospect_emails,
                    :billing, :months, :import, keyword_init: true)

  module_function

  def validate!(n)
    raise ArgumentError, "sends must be a positive integer" unless n.sends.is_a?(Integer) && n.sends.positive?
    %i[contacts users clients prospect_emails import].each do |k|
      v = n.public_send(k)
      raise ArgumentError, "#{k} must be 0 or more" unless v.is_a?(Integer) && v >= 0
    end
    raise ArgumentError, "months must be positive" unless n.months.is_a?(Integer) && n.months.positive?
    raise ArgumentError, "billing must be annual or monthly" unless %i[annual monthly].include?(n.billing)
    n
  end

  def ceil_div(a, b)
    (a + b - 1) / b
  end

  def months_paid(n)
    n.billing == :annual ? 12 : n.months
  end

  def rate(item, n)
    item[n.billing]
  end

  # lemlist: Multichannel when LinkedIn is needed, otherwise the cheapest Email tier that covers the sends.
  def lemlist_plan(n)
    m = months_paid(n)
    notes = []
    notes << "API, webhooks and MCP are on every plan; webhooks are created through the API" if n.api || n.webhooks
    notes << "one API key per account: agencies hold one key per client account, no client price on the page" if n.clients.positive?
    notes << "no limit on stored contacts is stated" if n.contacts.positive?
    if n.linkedin
      users = [n.users, 1].max
      plan = (rate(LEMLIST_MULTI, n) * users * m).round(2)
      senders = users * LEMLIST_MULTI[:senders_per_user]
      notes << "Multichannel: #{senders} senders included for #{users} user(s), unlimited emails and messages"
      base = { name: LEMLIST_MULTI[:name], plan_cost: plan }
    else
      tier = LEMLIST_EMAIL.find { |p| p[:emails] >= n.sends }
      return { status: "over 1M emails a month, the top listed tier: Enterprise is a custom quote" } unless tier

      base = { name: tier[:name], plan_cost: (rate(tier, n) * m).round(2) }
    end
    leads = 0.0
    if n.prospect_emails.positive?
      credits = n.prospect_emails * LEMLIST_LEADS[:email_credits]
      units = ceil_div(credits, LEMLIST_LEADS[:credits])
      leads = (rate(LEMLIST_LEADS, n) * units * m).round(2)
      notes << "lead data: #{credits} credits a month = #{units} add-on(s) of 2,000; the page does not say the add-on can be bought more than once" if units > 1
    end
    base.merge(months_paid: m, leads: leads, cost: (base[:plan_cost] + leads).round(2), status: "ok", notes: notes)
  end

  # Smartlead: the cheapest plan that covers sends, contacts, API and webhooks, with client workspaces and SmartProspect added.
  def smartlead_plan(n)
    m = months_paid(n)
    options = SMARTLEAD.select do |p|
      p[:sends] >= n.sends && (p[:contacts].nil? || p[:contacts] >= n.contacts) && (!(n.api || n.webhooks) || p[:api]) &&
        (n.clients.zero? || p[:api])
    end.map { |p| smartlead_cost(p, n, m) }.compact
    return { status: "over every listed plan: Prime is 500,000+ sends and the page lists no higher tier" } if options.empty?

    best = options.min_by { |o| o[:cost] }
    best[:notes] << "LinkedIn steps: the page lists only email sends and stored contacts per plan, so this is not stated" if n.linkedin
    best
  end

  def smartlead_cost(p, n, m)
    notes = []
    plan = (rate(p, n) * m).round(2)
    clients = 0.0
    if n.clients.positive?
      if p[:clients] == :three_included
        extra = [n.clients - 3, 0].max
        notes << "Prime includes 3 or more client workspaces; the price of #{extra} more is not stated" if extra.positive?
      else
        clients = (SMARTLEAD_CLIENT * n.clients * m).round(2)
      end
    end
    prospect = 0.0
    if n.prospect_emails.positive?
      if n.prospect_emails <= p[:prospect]
        notes << "verified prospect emails included (#{p[:prospect]} a month)"
      elsif p[:name].end_with?("Base") && n.prospect_emails <= SMARTPROSPECT[:base]
        prospect = (SMARTPROSPECT[:fee] * m).round(2)
      elsif p[:name].end_with?("Pro") && n.prospect_emails <= SMARTPROSPECT[:pro]
        prospect = (SMARTPROSPECT[:fee] * m).round(2)
      else
        return nil
      end
    end
    notes << "SmartProspect add-on is monthly billing only, charged at $59 a month" if prospect.positive? && n.billing == :annual
    { name: p[:name], months_paid: m, plan_cost: plan, clients: clients, leads: prospect,
      cost: (plan + clients + prospect).round(2), status: "ok", notes: notes }
  end

  # Calls and time to load n.import leads by API.
  def import_load(n)
    return nil if n.import.zero?

    sl_calls = ceil_div(n.import, SMARTLEAD_LEADS_PER_CALL)
    ll_calls = ceil_div(n.import, LEMLIST_BULK_ENRICH)
    { lemlist_calls: ll_calls, lemlist_seconds: ceil_div(ll_calls, LEMLIST_PER_2S) * 2,
      smartlead_calls: sl_calls, smartlead_minutes: SMARTLEAD_TIERS.map { |t| ceil_div(sl_calls, t) } }
  end

  def quote(n)
    validate!(n)
    { source: SOURCE, read: READ, lemlist: lemlist_plan(n), smartlead: smartlead_plan(n), import: import_load(n) }
  end

  def money(v)
    v.nil? ? "not stated" : format("$%.2f", v)
  end

  def render(q)
    out = ["Source: #{q[:source]} (#{q[:read]})", ""]
    l = q[:lemlist]
    out << (l[:name] ? "#{l[:name]}: #{money(l[:cost])} for #{l[:months_paid]} months (plan #{money(l[:plan_cost])}, lead data #{money(l[:leads])})" : "lemlist: #{l[:status]}")
    Array(l[:notes]).each { |x| out << "  - #{x}" }
    s = q[:smartlead]
    out << (s[:name] ? "#{s[:name]}: #{money(s[:cost])} for #{s[:months_paid]} months (plan #{money(s[:plan_cost])}, client workspaces #{money(s[:clients])}, SmartProspect #{money(s[:leads])})" : "Smartlead: #{s[:status]}")
    Array(s[:notes]).each { |x| out << "  - #{x}" }
    if q[:import]
      m = q[:import]
      out << ""
      out << "Lead load by API: lemlist #{m[:lemlist_calls]} bulk enrichment calls (500 each, async), at least #{m[:lemlist_seconds]} s at 20 requests per 2 s; " \
             "Smartlead #{m[:smartlead_calls]} import calls (400 each), #{m[:smartlead_minutes][0]} min at 60 a minute or #{m[:smartlead_minutes][1]} min at 120 a minute (the docs do not say which plans get which tier)"
    end
    out.join("\n")
  end
end
