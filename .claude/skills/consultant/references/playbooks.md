# Engagement playbooks

Each playbook: objective → workplan → key analyses → deliverable outline.
Compress or expand to fit the ask; always run the research step live
(see research-sources.md).

---

## 1. Market sizing & forecasting

**Objective**: defensible TAM/SAM/SOM with growth outlook.

1. Define the market precisely (product scope, geography, customer set,
   value vs. volume, year).
2. Build bottom-up model: buyers × penetration × frequency × price. Put it in
   a spreadsheet/CSV with every assumption sourced or flagged.
3. Triangulate top-down (research-house estimates, association data,
   supply-side competitor sum). Reconcile deltas.
4. Forecast: driver-based (not just CAGR extrapolation) — link to underlying
   drivers (GDP, penetration curve, regulation, capacity).
5. Sensitivity: tornado on the 3 biggest assumptions; base/bull/bear.

**Deliverable**: sizing deck (market definition → size today with
triangulation bridge → growth drivers → forecast scenarios → so-what) +
the model file. Note: this repo is itself a market-sizing platform — wire
results into the app where useful.

---

## 2. Market entry & GTM strategy

**Objective**: where to play, how to win, how to launch.

1. Market attractiveness: size/growth (playbook 1), profitability (Five
   Forces), trends, regulation.
2. Customer: segment the market, pick beachhead segment (JTBD + willingness
   to pay + reachability).
3. Competition: map competitors on price × value; find white space.
4. Entry mode: organic / partner / acquire / license — score on speed, cost,
   control, risk.
5. GTM design: positioning statement, pricing (value-based, with launch
   promo logic), channel mix (direct/partner/digital with CAC per channel),
   sales motion (PLG vs. sales-led), marketing plan, launch sequencing.
6. Business case: 3-year P&L, breakeven, funding ask, KPIs per quarter.
7. Risks & mitigations; 90-day launch plan.

**Deliverable**: GTM deck — exec summary, market, target segment, value prop
& positioning, pricing, channels, launch roadmap (Gantt), business case,
risks, asks.

---

## 3. Growth strategy

**Objective**: pipeline of sized growth initiatives.

1. Growth decomposition: last 3-5 years — momentum vs. share vs. M&A
   (granularity of growth). Benchmark vs. market.
2. Headroom analysis by segment/geo/product: share gaps, penetration gaps,
   price gaps.
3. Generate initiatives across Ansoff cells + 3 Horizons; long-list 15-25.
4. Size each (revenue/margin potential), score impact × feasibility.
5. Sequence into roadmap; identify enablers (capabilities, capex, org).

**Deliverable**: growth deck with heatmap of headroom, prioritized initiative
portfolio (2x2), per-initiative one-pagers (what, size, owner, first 3
steps), and consolidated growth trajectory chart.

---

## 4. Commercial due diligence (CDD)

**Objective**: independent view on target's market, position, and plan.

1. Market: size, growth, drivers, cyclicality, regulation (playbook 1 fast).
2. Competitive position: share trend, win/loss logic, moat assessment (VRIO),
   customer concentration.
3. Customer evidence: review sites, NPS proxies, app ratings, forum
   sentiment (see analytics.md sentiment section), churn signals.
4. Business plan pressure-test: management case vs. market math; build
   independent base case.
5. Upsides/risks register; red flags explicitly listed.

**Deliverable**: CDD report — exec summary with deal view (positive /
positive-with-conditions / cautionary), then market, competition, customers,
plan assessment, risk register. Every claim sourced.

---

## 5. Cost optimization

**Objective**: sized, owned savings program.

1. Cost baseline: total cost cube (category × function × site), from
   financials or estimates; benchmark each as % revenue vs. peers.
2. Size the prize: gap-to-benchmark + bottom-up lever scan.
3. Lever development per area using the hierarchy (demand → spec → price →
   process → structure). Procurement: kraljic + tail-spend attack. SG&A:
   span & layers + ZBB. COGS: should-cost + VA/VE.
4. Validate: quick wins (≤90 days) vs. structural; one-time costs; risks to
   service/quality.
5. Program design: initiative charters, stage gates (L1-L5), tracking office.

**Deliverable**: cost deck — baseline waterfall, benchmark gaps, savings
waterfall by lever (with % confidence), roadmap, governance. Target
state the headline: "€X M (Y% of base) addressable, €Z M in year 1".

---

## 6. Process excellence / ops transformation

**Objective**: measurable performance step-change in a core process.

1. Pick the metric that matters (lead time, cost/unit, first-pass yield,
   NPS) and baseline it.
2. Value-stream map current state; quantify waste at each step (time, cost,
   defects, touches).
3. Root causes: 5-whys / fishbone on the top 3 pain points; data-validate.
4. Future state design: eliminate/automate/parallelize; takt-balanced;
   digital enablers (workflow, RPA, AI) where they beat process fixes.
5. Implementation: pilot → measure → scale; control plan to hold gains.

**Deliverable**: current-state findings (quantified pain), future-state
blueprint, benefits case, 6-month roadmap with pilot scope.

---

## 7. Digital & AI transformation

**Objective**: prioritized digital/AI roadmap with value attached.

1. Maturity assessment across strategy, CX, ops, data/tech, talent (1-5
   scoring vs. industry leaders — cite firm benchmarks fetched live).
2. Use-case inventory: 20-40 candidates across functions; score value ×
   feasibility × data readiness; pick 3-5 lighthouses.
3. Foundation gaps: data platform, integration, security, talent, operating
   model (product teams, CoE vs. federated).
4. Roadmap: lighthouse (0-6 mo) → scale (6-18) → transform (18-36); value
   tracking model.
5. For GenAI/agents specifically: risk tiering, human-in-loop design, and
   build/buy (foundation model APIs vs. vendor tools).

**Deliverable**: maturity spider chart, use-case portfolio 2x2, lighthouse
one-pagers with ROI, target architecture sketch, roadmap, investment ask.

---

## 8. Pricing strategy

**Objective**: capture willingness to pay without volume collapse.

1. Diagnostic: price waterfall (list → pocket), discount discipline scatter
   (discount vs. customer size — outliers = leakage), realized price trend
   vs. cost inflation.
2. Willingness to pay: value driver analysis (EVC for B2B), competitive
   reference prices, Van Westendorp/conjoint if survey data possible.
3. Architecture: tiering (good-better-best), bundling, metric choice
   (per-seat/usage/outcome), fences between segments.
4. Change management: migration plan for existing customers, sales
   enablement, guardrails (floor prices, approval matrix).
5. Model elasticity scenarios: revenue impact at ±X% price with churn
   assumptions.

**Deliverable**: pricing deck — leakage found, recommended architecture and
price points, revenue bridge, rollout plan.

---

## 9. Org design & operating model

**Objective**: structure, governance, and capabilities aligned to strategy.

1. Design criteria from strategy (e.g., speed-to-market, global scale,
   customer intimacy) — 5-7 testable criteria.
2. Current-state diagnostic: spans/layers, duplication, decision bottlenecks
   (where do decisions actually stall), cost of the org.
3. Options: 2-3 structural archetypes scored against criteria.
4. Detail the winner: L1/L2 structure, decision rights (RAPID) for top 10
   decisions, governance forums, size/cost.
5. Transition: leadership selection, migration waves, comms.

**Deliverable**: org blueprint deck + decision-rights matrix + transition
roadmap.

---

## 10. Research & insights brief ("go research topic X")

**Objective**: executive-grade briefing, fully cited, current.

1. Scope 3-5 key questions with the user’s decision in mind.
2. Fan-out search per research-sources.md: firm publications, primary data,
   news (last 12 months), contrarian views. For heavyweight topics invoke
   the `deep-research` skill.
3. Synthesize pyramid-style: one-page exec summary → themed sections, each
   led by the insight → implications for the user.
4. Include: market numbers table, timeline of recent developments, player
   landscape, and "what to watch" signposts.

**Deliverable**: Markdown/PDF brief (5-15 pages) or deck, with full source
list. Offer the deck version.

---

## 11. Analytics build ("build me a dashboard / prediction / sentiment")

→ Go to `analytics.md`. Wrap any build in consulting packaging: a
methodology note (data sources, model choice, accuracy, caveats) and an
insights summary — the client gets answers, not just an app.

---

## 12. Proposal development

**Objective**: winning proposal for a defined client problem.

1. Decode the ask: client's stated problem vs. underlying need; buying
   center; evaluation criteria.
2. Structure: our understanding of context (show insight, include 2-3
   fresh data points about their market — fetched live), proposed approach
   (phased workplan with activities/outputs per phase), team, timeline,
   qualifications/case examples, fees & terms.
3. Differentiate: a day-1 hypothesis or mini-diagnostic in the proposal
   itself signals quality.

**Deliverable**: proposal deck or doc — typically 10-15 pages: context &
objectives, approach (the heart — 2-4 phases with workstream detail),
deliverables list, timeline Gantt, team, relevant experience, investment.

---

## 13. Anything else (white space)

Consulting also gets: customer experience programs, supply chain resilience,
sustainability/ESG strategy, working capital release, post-merger
integration, turnaround/restructuring, innovation pipelines, market
intelligence retainers, regulatory response, location strategy, workforce
planning. Pattern is always the same: scope → structure (frameworks.md) →
research live (research-sources.md) → analyze → synthesize
(deliverables.md). Build the issue tree first and the playbook writes
itself.
