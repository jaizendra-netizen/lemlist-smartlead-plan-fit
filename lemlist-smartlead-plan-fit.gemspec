Gem::Specification.new do |s|
  s.name = "lemlist-smartlead-plan-fit"
  s.version = "1.0.0"
  s.summary = "Ruby CLI: cheapest lemlist plan beside Smartlead for your sends, contacts, API, LinkedIn and client workspaces, from the published rules on the OneGTMLab comparison page."
  s.description = "Give it your monthly sends, stored contacts and whether you need the API, webhooks, LinkedIn steps, agency client workspaces or the vendors' own lead data. It prints the cheapest lemlist plan (Email tier or Multichannel per user, API on every plan) beside the cheapest Smartlead plan (API and webhooks from Pro, $29 client workspaces, SmartProspect add-on) and the API calls to load your leads. Figures come from the OneGTMLab lemlist vs Smartlead page; where it is silent the tool prints not stated."
  s.authors = ["Jainendra Ojha"]
  s.email = ["account@onegtmlab.dev"]
  s.license = "MIT"
  s.homepage = "https://www.onegtmlab.dev/tool-directory/compare/lemlist-vs-smartlead"
  s.metadata = { "source_code_uri" => "https://github.com/jaizendra-netizen/lemlist-smartlead-plan-fit", "homepage_uri" => "https://www.onegtmlab.dev/tool-directory/compare/lemlist-vs-smartlead" }
  s.required_ruby_version = ">= 2.7"
  s.files = Dir["lib/**/*.rb", "bin/*", "LICENSE", "README.md"]
  s.bindir = "bin"
  s.executables = ["lemlist-smartlead-plan-fit"]
end
