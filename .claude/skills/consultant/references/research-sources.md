# Research source map — always fetch live

Never answer market/price/company questions from memory. Search first. This
file maps where the latest, highest-quality public insights live, by firm,
geography, and data type, plus the query patterns that surface them fast.

## 1. Strategy firm insight libraries (free, continuously updated)

Search with `site:` operators to go straight to publications, e.g.
`site:mckinsey.com steel decarbonization 2026` or
`bcg.com "cost transformation" banking`.

| Firm | Insight hub | Strongest for |
|---|---|---|
| McKinsey | mckinsey.com/featured-insights, /industries, /capabilities; McKinsey Global Institute (mckinsey.com/mgi) | Macro trends, industry deep dives, AI/tech adoption, Global Surveys, "State of..." annual reports |
| BCG | bcg.com/publications; BCG Henderson Institute (bcg.com/bhi) | Strategy frameworks, climate, cost & resilience, value creation rankings |
| Bain | bain.com/insights | PE & M&A reports (annual Global PE Report), retail/consumer, NPS/customer, technology reports |
| Oliver Wyman | oliverwyman.com/our-expertise/insights | Financial services, transportation, energy |
| Kearney | kearney.com/insights | Procurement, supply chain (FDI Confidence Index, Reshoring Index) |
| Roland Berger | rolandberger.com/en/Insights | Automotive, industrials, European mid-market |
| Strategy& (PwC) | strategyand.pwc.com | Industry digitization indices, capabilities-driven strategy |
| L.E.K. | lek.com/insights | Healthcare/life sciences, education, aviation |
| Arthur D. Little | adlittle.com/en/insights | Telecom, mobility, innovation management |

## 2. Big 4 research & data

| Firm | Hub | Strongest for |
|---|---|---|
| Deloitte | deloitte.com/insights | Industry outlooks (annual: banking, TMT, energy, retail), CFO/CEO surveys, human capital trends |
| PwC | pwc.com/gx/en/issues + /industries | CEO Survey (annual, Davos timing), Global Entertainment & Media Outlook, deals/M&A trends |
| EY | ey.com/en_gl/insights | IPO trends (quarterly), CEO Outlook, energy transition, tax/regulatory |
| KPMG | kpmg.com/xx/en/our-insights | CEO Outlook, fintech (Pulse of Fintech, semiannual), ESG/regulatory |

## 3. Geography-specific entry points

When the question is geography-specific, add the local angle:

- **North America**: McKinsey & BCG US industry pages; Deloitte US Economic
  Forecast; Federal Reserve (FRED) for all macro series; BLS, BEA, Census.
- **Europe**: Roland Berger; McKinsey Europe/MGI European competitiveness
  work; Eurostat (ec.europa.eu/eurostat); ECB; national stats (Destatis,
  INSEE, ONS, ISTAT).
- **India**: McKinsey India, Bain India (annual India Private Equity Report,
  e-commerce reports with Flipkart/Amazon), BCG India; NITI Aayog; RBI; MOSPI;
  IBEF (ibef.org) for sector profiles; Economic Survey of India (annual).
- **China & East Asia**: McKinsey Greater China (China consumer reports),
  Bain China; NBS China (stats.gov.cn/english); CEIC; Caixin.
- **Southeast Asia**: Bain/Google/Temasek e-Conomy SEA report (annual);
  McKinsey SEA; ASEANstats; national boards (Singstat, BPS Indonesia).
- **Middle East**: Strategy& Middle East; McKinsey Middle East; Kearney
  Middle East; national visions (Saudi Vision 2030 docs); GASTAT, SCAD.
- **Latin America**: McKinsey LatAm; BCG Brazil/Mexico; ECLAC/CEPAL; IBGE
  (Brazil), INEGI (Mexico).
- **Africa**: McKinsey Africa ("Lions" series); AfDB; Afreximbank trade
  reports; national stats agencies.
- **Japan/Korea/ANZ**: McKinsey Japan; Nomura/Mizuho research; e-Stat Japan;
  KOSIS Korea; ABS Australia.

## 4. Macro, market, and industry data (primary sources — prefer these)

- **Macro**: IMF WEO database (api available), World Bank Open Data
  (api.worldbank.org), OECD Data Explorer, UN Comtrade (trade flows),
  WTO stats.
- **US series of any kind**: FRED (fred.stlouisfed.org) — has API, covers
  rates, prices, production, employment; free key.
- **Commodities & prices**: World Bank Pink Sheet (monthly commodity
  prices), TradingEconomics (spot quotes + indicators), LME (metals), EIA
  (energy, has free API), USDA (agri), SteelBenchmarker / MEPS / Kallanish
  (steel — headlines free), Fastmarkets headlines.
- **Company data**: SEC EDGAR full-text search (efts.sec.gov) for US filings;
  annual reports via company IR pages; stockanalysis.com and
  finance.yahoo.com for quick financials; Crunchbase free tier for startups.
- **Market size estimates** (use as triangulation inputs, cite cautiously):
  Statista (free abstracts), Grand View Research / MarketsandMarkets /
  Mordor / Fortune Business Insights free summaries, IBISWorld abstracts.
  These vary wildly — always cross-check against bottom-up logic.
- **Industry associations** (often the best free numbers): worldsteel
  (steel), IEA (energy), IATA (airlines), SEMI (semis), EV-volumes/IEA Global
  EV Outlook (EVs), GSMA (telecom), AHLA/STR (hotels), NRF (US retail).
- **Tech & VC**: CB Insights (free newsletters/reports), PitchBook free
  reports, a16z/Sequoia publications, Gartner/Forrester press releases
  (headline numbers are free).
- **Sentiment/alternative**: Google Trends (trends.google.com), Reddit/X
  search, app store reviews, Glassdoor (org health), job postings (hiring as
  demand signal).

## 5. Search query patterns that work

- Latest firm view: `site:mckinsey.com <topic> 2025 OR 2026`
- Market size triangulation: `"<market> market size" billion 2025 CAGR` then
  cross-check 3 different research houses + 1 industry association.
- Annual flagships (search by name + year): McKinsey Global Banking Annual
  Review, BCG Global Wealth Report, Bain Global Private Equity Report, PwC
  CEO Survey, EY Global IPO Trends, KPMG Pulse of Fintech, Deloitte TMT
  Predictions, e-Conomy SEA, McKinsey State of AI, McKinsey State of Fashion
  (with BoF), BCG Most Innovative Companies.
- Competitor scan: `<company> investor presentation 2026 filetype:pdf`,
  `<company> 10-K segment revenue`.
- Price history: FRED series first; else `<commodity> price chart monthly
  tradingeconomics`.
- Regulation: `<topic> regulation <jurisdiction> 2026 site:*.gov OR site:*.eu`

## 6. Source hierarchy & citation rules

1. Primary (filings, statistics offices, central banks, association data)
2. Top-tier firm publications (MBB, Big 4, MGI/BHI)
3. Quality press (FT, Economist, WSJ, Bloomberg, Reuters, Nikkei)
4. Market research houses (triangulate, never single-source a market size)
5. Wikipedia/blogs — leads only, never citable

Every figure in a deliverable carries: value, unit, year, source name. Keep a
source log (table at the end of the deliverable or a sources.md alongside
code). Flag any number older than 18 months as dated. Never paste paywalled
text into deliverables — synthesize and cite.
