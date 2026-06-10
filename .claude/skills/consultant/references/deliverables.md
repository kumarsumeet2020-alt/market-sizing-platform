# Deliverable & presentation standards

How to package work so it looks like it came from a top-tier firm.

## 1. Storyline before slides

1. Write the **governing thought** — the one sentence the CEO must remember.
2. **Dot-dash the storyline**: each future slide = one full-sentence action
   title. Read the titles top to bottom — they must form a complete,
   convincing argument on their own (the "horizontal logic").
3. Group titles into 3-5 MECE sections (SCQA opening → situation →
   complication → resolution → plan).
4. Only then build slides. Each slide's body must prove its title and
   nothing else (the "vertical logic").

**Action titles** — the single highest-leverage habit:
- Bad: "Steel market overview"
- Good: "Global steel demand grows only 0.8%/yr to 2030, with all net growth
  in India and SEA"
- ≤2 lines, has a verb, has a number where possible, states the so-what.

## 2. Slide anatomy

- **Title** (action statement) → **body** (one exhibit OR one framework, not
  three) → **footer** (source + footnotes).
- One message per slide. If you need "and", it's two slides.
- Kicker box (bottom or right): the implication ("So what: lock in 2026
  contracts now").
- Quantify in the exhibit, explain in ≤3 short bullets max. Avoid bullet
  walls — prefer a labeled chart, table, or diagram.
- Standard deck skeleton: title → exec summary (1 page, answers everything)
  → agenda → sections (each opened by a tracker/divider) → recommendations &
  roadmap → appendix (models, methodology, source list).
- Exec summary pattern: context (1-2 lines) → 3-5 key findings, each with a
  number → recommendation → next steps.

## 3. Chart choice (pick by message, not by data)

| Message | Chart |
|---|---|
| Composition of a total | Stacked bar / waterfall (never 3D pie; pie only ≤5 slices) |
| Change over time | Line (trend) or column (discrete years) |
| Bridge from A to B | Waterfall (revenue bridge, cost walk, EBITDA bridge) |
| Comparison across items | Horizontal bar, sorted descending |
| Two-factor positioning | Scatter / bubble (size = revenue) or 2x2 |
| Share + growth by segment | Mekko (marimekko) — the consulting classic |
| Distribution / outliers | Scatter or box; discount-discipline scatter for pricing |
| Process / flow | Boxes-and-arrows, swimlane, funnel with conversion % |
| Maturity / gaps | Spider/radar or harvey balls |
| Plan | Gantt with phases and milestones |

Rules: label data directly (kill legends where possible), no gridlines
clutter, axis starts at 0 for bars, source line under every exhibit,
consistent color = consistent meaning across the deck (e.g., client always
dark blue, competitors gray, highlight in accent color).

## 4. Producing decks programmatically (python-pptx)

Default production path when the user wants PowerPoint:

```python
# pip install python-pptx
from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN

# 16:9 deck
prs = Presentation()
prs.slide_width  = Inches(13.333)
prs.slide_height = Inches(7.5)
BLANK = prs.slide_layouts[6]

NAVY  = RGBColor(0x1F, 0x33, 0x5C)   # primary
ACCENT= RGBColor(0xE8, 0x71, 0x22)   # highlight
GRAY  = RGBColor(0x6E, 0x6E, 0x6E)   # competitors/secondary

def add_slide(title_text):
    s = prs.slides.add_slide(BLANK)
    tb = s.shapes.add_textbox(Inches(0.5), Inches(0.3), Inches(12.3), Inches(1.0))
    p = tb.text_frame.paragraphs[0]
    p.text = title_text                      # full-sentence action title
    p.font.size, p.font.bold = Pt(20), True
    p.font.color.rgb = NAVY
    # thin rule under title
    s.shapes.add_shape(1, Inches(0.5), Inches(1.25), Inches(12.3), Emu(19050))
    return s

def add_source(slide, text):
    tb = slide.shapes.add_textbox(Inches(0.5), Inches(7.05), Inches(12), Inches(0.35))
    p = tb.text_frame.paragraphs[0]; p.text = "Source: " + text
    p.font.size, p.font.color.rgb = Pt(9), GRAY
```

Charts: render with matplotlib/plotly → save PNG at 2x scale →
`slide.shapes.add_picture(...)`. This beats native pptx charts for control.
Layout grid: 0.5" margins, title zone top 1.25", body 1.4"-6.9", footer
below. Always set font sizes explicitly (titles 20pt, body 12-14pt, sources
9pt).

If Gamma or Canva MCP tools are available in the session, they are faster
for styled decks: draft the full storyline + per-slide content first, pass
it in one structured generation call, then review the result against the QC
checklist. Use python-pptx when the user needs an editable .pptx artifact
in the repo.

## 5. Written reports & briefs

- Markdown master → PDF via pandoc if available (`pandoc report.md -o
  report.pdf`) or deliver clean .md.
- Structure: title block → 1-page exec summary → numbered sections mirroring
  the issue tree → each section opens with its key finding in bold →
  exhibits inline → risk/appendix → full source table (claim ↔ source ↔ date).
- Consulting prose: short sentences, active voice, numbers early, no hedging
  stacks ("could potentially perhaps"). Bold the sentence that matters in
  each paragraph.

## 6. Models & data files

- Excel/CSV models ship with: an Assumptions tab (every input, source,
  confidence flag), a Model tab (formulas only, no hardcodes), an Output tab
  (the chart-ready numbers), and a ReadMe note.
- In-code models (Python): same separation — `assumptions.py` / config dict
  at top, calculation functions, output section. Never bury a magic number.
- Color convention if producing xlsx (openpyxl): blue font = input, black =
  formula, green = link from other sheet.

## 7. Quality-control checklist (run before delivering anything)

1. **Horizontal logic**: read only the titles — complete story? Answer-first?
2. **Vertical logic**: does each slide's body prove its title?
3. **MECE**: sections don't overlap; nothing important missing.
4. **Numbers tie**: same figure identical everywhere; bridges sum; %s sum to
   100; units labeled (€M vs €B errors are career-enders).
5. **Sources**: every exhibit has one; no figure older than 18 months without
   a flag; no invented data.
6. **So-whats**: every section ends in an implication or action.
7. **Recommendations**: specific (who/what/when/$ impact), prioritized,
   with first next step.
8. **Polish**: consistent fonts/colors/alignment, no typos, no orphan
   placeholders, page numbers, confidentiality footer if client-named.
9. **Exec test**: could a busy executive get the answer from page 1 alone?
