# Analytics builds — dashboards, forecasting, sentiment, scraping

For "build me a dashboard / predict X / analyze sentiment" asks. Every build
ships with consulting packaging: an insights summary (what the data says, so
what) and a methodology note (sources, model, accuracy, caveats). The app is
the vehicle; the insight is the deliverable.

## 1. Choosing the stack

| Ask | Default stack |
|---|---|
| Quick analytical dashboard | Streamlit + Plotly (single `app.py`, fastest to value) |
| Production / client-facing web | Next.js + Recharts or Tremor (this repo is Next.js — extend it) |
| One-off analysis + charts | Jupyter-style script → PNG exhibits into deck |
| Scheduled data refresh | Python fetch script + cached CSV/parquet + GitHub Action cron |

Always: data layer (fetchers with caching) separated from model layer from
presentation layer, so the dashboard survives a source changing.

## 2. Data acquisition (free, scriptable sources)

- **FRED** (`pip install fredapi`, free key) — rates, CPI, production,
  commodity series (e.g., global steel via industrial production proxies).
- **World Bank** (`wbdata` / direct REST: api.worldbank.org/v2) — country
  indicators, Pink Sheet commodity prices (monthly Excel, parse with pandas).
- **Yahoo Finance** (`yfinance`) — equities, FX, futures (e.g., steel rebar
  futures `RB=F` alternatives, iron ore proxies via miners), commodity ETFs.
- **EIA API** (free key) — all energy series.
- **Comtrade API** — trade flows by HS code (e.g., HS 72 = iron & steel).
- **OECD / Eurostat / IMF** — REST/SDMX endpoints, pandas-readable.
- **Scraping** (requests + BeautifulSoup; respect robots.txt and ToS): trade
  press headlines, association stat tables. Cache raw HTML; never hammer.
- If a needed paid source (Bloomberg, S&P Platts, Fastmarkets) is the only
  option, build against free proxies and flag the upgrade path in the
  methodology note.

## 3. Forecasting playbook (e.g., "steel price prediction dashboard")

1. **Frame it as a consultant**: who decides what with this forecast
   (procurement timing? budget?). That sets horizon (3-18 mo), granularity
   (monthly), and the target series (e.g., HRC EU/US, rebar China — be
   explicit which price).
2. **Assemble drivers, not just the series**: for steel — iron ore & coking
   coal prices, scrap, Chinese production/exports (worldsteel monthly), PMI
   manufacturing, construction indices, energy costs, FX. Forecast quality
   comes from drivers; cite each.
3. **Models — fit simplest first, compare honestly**:
   - Naive/seasonal-naive baseline (must beat this to claim value)
   - SARIMAX with exogenous drivers (`statsmodels`) — interpretable, default
   - Gradient boosting on lagged features (`lightgbm`/`sklearn`) — strong
     with many drivers
   - Prophet only for strong-seasonality retail-ish series
   - Report backtest MAPE/sMAPE with rolling-origin CV; show prediction
     intervals, never a single line.
4. **Scenario layer**: base/bull/bear keyed to 2-3 named uncertainties
   (e.g., China stimulus, EU CBAM phase-in) — executives trust scenario
   ranges over point ML outputs.
5. **Dashboard tabs**: price history & current level → forecast with bands →
   driver decomposition (what's pushing the forecast) → scenarios →
   methodology. Add a data-freshness stamp and auto-refetch on load with
   cache fallback.

## 4. Sentiment analysis playbook

1. **Frame**: sentiment about what, for whom, to decide what (brand health?
   deal risk? product launch read?). Define entities and time window.
2. **Corpus** (free): Reddit via public JSON endpoints/`praw`, news via
   GDELT (free, global, has API) or RSS feeds, app-store reviews
   (`google-play-scraper`, iTunes RSS), YouTube comments API, Glassdoor
   headlines (employer sentiment), earnings-call transcripts (free on
   company IR / Motley Fool). X/Twitter API is paid — say so, use Reddit +
   news as proxy.
3. **Method ladder**:
   - VADER (`vaderSentiment`) — fast baseline for social text
   - Transformer (`pip install transformers`, e.g.
     `cardiffnlp/twitter-roberta-base-sentiment-latest`) — better accuracy
   - LLM classification (Claude API, see `claude-api` skill) — best for
     aspect-based sentiment ("negative about price, positive about
     quality") and nuance; batch with structured output
4. **Analysis beyond the score**: volume trend, sentiment trend, aspect
   breakdown, representative verbatims (3-5 quotes per theme), comparison
   vs. competitor as baseline. A lone "62% positive" is meaningless without
   a comparator.
5. **Deliver**: dashboard or deck with method note (corpus size, period,
   model, accuracy spot-check on a hand-labeled sample of ~50).

## 5. Dashboard quality bar

- Answer-first layout: the KPI headline row states the so-what before any
  chart (e.g., "HRC EU €612/t, −4% MoM; model sees −8-12% by Q4").
- Every chart follows deliverables.md chart rules (direct labels, sources).
- Filters only where a user decision needs them; defaults show the story.
- Methodology page in-app: sources + refresh time + model + backtest error +
  caveats. This is what makes it client-ready instead of a toy.
- Performance: cache API pulls (`st.cache_data` / Next.js revalidate);
  degrade gracefully to last-cached data when a source is down.

## 6. Reproducibility & handoff

- `requirements.txt` / package.json pinned; README with run instructions;
  `.env.example` for API keys (never commit real keys).
- Data pulls dated and logged; raw snapshots kept in `data/raw/` (gitignore
  if large).
- Backtest notebook/script preserved so accuracy claims are auditable.
- Close with an insights memo: 5 findings, 3 recommendations, what to watch
  — fetched-fresh numbers, sourced. That memo is what a McKinsey EM would
  staple to the front.
