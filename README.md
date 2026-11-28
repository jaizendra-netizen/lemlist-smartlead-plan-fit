# lemlist-smartlead-plan-fit

A Ruby command-line tool for the comparison
[lemlist vs Smartlead](https://www.onegtmlab.dev/tool-directory/compare/lemlist-vs-smartlead) in the OneGTMLab tool directory.
Give it the emails you send a month, the contacts you keep stored, and whether you need the API, webhooks, LinkedIn steps, agency client workspaces or the vendors' own lead data. It prints the cheapest plan on each vendor that covers the job, what that costs over the period, and how many API calls it takes to load your leads.
The page was verified on 25 Oct 2026 and read again on 28 Nov 2026; where it is silent the tool prints "not stated".

What the page says, and what the tool does with it:

- **lemlist** has two paths. The Email plan is priced by emails a month, with unlimited users and senders and the API, webhooks and MCP included: 50,000 emails $69 monthly or $55 annual, 100k $89 or $71, 200k $159 or $127, 500k $359 or $287, 1M $659 or $527. Multichannel (LinkedIn, SMS, calls) is $109 per user a month monthly or $87 annual, with 5 senders per user and unlimited emails and messages; the tool switches to it when you pass `--linkedin`. The lead data add-on is $20 a month ($16 annual) for 2,000 credits, about 400 emails or 100 phones, so the tool counts 5 credits an email.
- **Smartlead** is priced by sends and stored contacts: Base $39 or $32 annual (6,000 sends, 2,000 contacts, no API), Pro $94 or $78 (90,000 sends, 30,000 contacts, API and webhooks), Smart $174 or $144 (150,000+ sends, unlimited contacts, 50,000 verified prospect emails), Prime $379 or $315 (500,000+ sends, unlimited contacts, 170,000 verified prospect emails, 3 or more client workspaces). Client workspaces are $29 a month each on Pro and Smart. SmartProspect is a flat $59 a month on Base (2,000 emails) or Pro (30,000), monthly billing only. The tool picks the cheapest plan whose total, including those extras, covers the job.
- **API limits:** lemlist takes bulk enrichment of up to 500 records a call (async) at 20 requests per 2 seconds per key. Smartlead imports up to 400 leads a request and documents 60 a minute (Standard) or 120 a minute (Pro) without saying which plans map to which tier, so the tool prints both. LinkedIn steps on Smartlead and any client price on lemlist are not on the page, so the tool prints "not stated".

```bash
ruby bin/lemlist-smartlead-plan-fit --sends 40000 --contacts 8000 --api --billing annual
ruby bin/lemlist-smartlead-plan-fit --sends 60000 --linkedin --users 3 --prospect-emails 800 --billing monthly --months 3
ruby bin/lemlist-smartlead-plan-fit --sends 80000 --clients 4 --webhooks --import 9000 --json
```

Prices change; re-read the page before you rely on a figure. Ruby 2.7 or later, standard library only.

## Install

```bash
gem install lemlist-smartlead-plan-fit
```

## Test

```bash
ruby test/plan_fit_test.rb
```

The email volumes and counts in `examples/` are made up for illustration. MIT licensed.
