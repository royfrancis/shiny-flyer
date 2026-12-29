#let default-color-text = rgb("#1D293D")
#let default-color-code = rgb("#E4E4E7")
#let default-color-info = rgb("#E9F2D1")
#let default-color-accent = rgb("#4C6B12")

#let default-font-size = 13pt

#import "@preview/fontawesome:0.5.0": fa-icon

// Accepts a color or a hex string (e.g., "#1D293D"), and stops with a message for other values.
// The dollar sign is doubled for pandoc.
#let parse-color(name, value) = {
  if type(value) == color {
    return value
  }
  let cleaned = value.replace("\\", "").trim()
  assert(
    cleaned.match(regex("^#([0-9a-fA-F]{3,4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$$")) != none,
    message: name + " must be a quoted hex color that starts with #, for example \"#1D293D\"",
  )
  rgb(cleaned)
}

// Stops with a message for sizes without a unit and for negative sizes
#let check-sizes(sizes) = {
  for (name, value) in sizes {
    assert(
      type(value) == length,
      message: name + " needs a unit (mm, cm, in, pt or em), for example 8mm or 13pt",
    )
    assert(value.abs >= 0pt and value.em >= 0, message: name + " must not be negative")
  }
}

// Fixed text, in English for languages that are not listed
#let default-labels = (
  date: "Date",
  location: "Location",
  deadline: "Apply by",
  info: "Read more and apply",
)
#let label-translations = (
  sv: (
    date: "Datum",
    location: "Plats",
    deadline: "Ansök senast",
    info: "Läs mer och ansök",
  ),
)

// Footnotes with their numbers below a short line
#let note-list(notes, size) = {
  set text(size: size)
  set par(leading: 0.55em)
  line(length: 30%, stroke: 0.5pt + black)
  v(0.7em, weak: true)
  grid(
    columns: (auto, 1fr),
    align: top + start,
    column-gutter: 0.4em,
    row-gutter: 0.6em,
    ..notes.enumerate(start: 1).map(((i, note)) => (super(str(i)), note)).flatten(),
  )
}

// Footer texts next to each other, needs context. A text that needs more than half
// of the width can use the space that the other one leaves free.
#let footer-row(left-text, right-text, width) = {
  let gutter = 12pt
  let fits = part => part == none or measure(part).width <= (width - gutter) / 2
  grid(
    columns: if fits(right-text) { (1fr, auto) } else if fits(left-text) { (auto, 1fr) } else { (1fr, 1fr) },
    column-gutter: gutter,
    align: (left, right),
    left-text, right-text,
  )
}

// Inline code styling, applied by the Lua filter
#let inline-code(body) = box(
  fill: default-color-code,
  inset: (x: 4pt),
  outset: (y: 4pt),
  radius: 3pt,
  body,
)

// Splits content into sections, which start at the highest heading level found.
// Anything before the first heading is returned as the lead.
#let split-sections(content) = {
  let children = if content.has("children") { content.children } else { (content,) }
  let depths = children.filter(child => child.func() == heading).map(child => child.depth)
  if depths.len() == 0 {
    return (lead: content, sections: ())
  }

  let top-depth = calc.min(..depths)
  let lead = ()
  let sections = ()
  for child in children {
    if child.func() == heading and child.depth == top-depth {
      sections.push((child,))
    } else if sections.len() == 0 {
      lead.push(child)
    } else {
      sections.last().push(child)
    }
  }
  (lead: lead.join(), sections: sections.map(section => section.join()))
}

#let nbis-flyer-cards(
  subtitle: none,
  title: none,
  document-title: none,
  description: none,
  content: none,
  notes: (),
  date-range: none,
  location: none,
  info: none,
  deadline: none,
  bg-image: none,
  logo-image: none,
  logo-height: 0.8cm,
  banner-height: 4cm,
  art-image: none,
  art-height: 5.5cm,
  page-padding: 1cm,
  card-gap: 0.4cm,
  card-padding: 0.8cm,
  card-radius: 16pt,
  bg-image-opacity: 25%,
  footer-height: 1.75cm,
  lang: "en",
  region: none,
  font: "Lato",
  font-size: default-font-size,
  text-color: default-color-text,
  info-color: default-color-info,
  accent-color: default-color-accent,
  footer-left: none,
  footer-right: none,
  body,
) = context {
  check-sizes((
    font-size: font-size,
    logo-height: logo-height,
    banner-height: banner-height,
    art-height: art-height,
  ))
  assert(font-size.abs > 0pt or font-size.em > 0, message: "font-size must be larger than zero")
  let labels = label-translations.at(lang, default: default-labels)

  // A size in em is relative to the default size
  let font-base = font-size.abs + font-size.em * default-font-size
  let font-h1 = font-base * 1.802
  let font-h2 = font-base * 1.602
  let font-h3 = font-base * 1.424
  let font-h4 = font-base * 1.266
  let font-h5 = font-base * 1.125
  let font-h6 = font-base

  let font-hero-title = font-base * 2.308
  let font-hero-subtitle = font-base * 0.923
  let font-hero-description = font-h5
  let font-label = font-base * 0.7
  let font-note = font-base * 0.75
  let font-info-value = font-h5
  let font-info-icon = font-base * 1.7
  let font-link = font-base * 1.7
  let font-footer = font-h6

  let palette-text = parse-color("text-color", text-color)
  let palette-info = parse-color("info-color", info-color)
  let palette-accent = parse-color("accent-color", accent-color)

  set document(title: document-title)

  set text(
    font: font,
    fill: palette-text,
    size: font-base,
    weight: "regular",
    lang: lang,
    region: region,
  )
  set par(leading: 0.7em, spacing: 1.2em)
  set line(stroke: black)
  set table.hline(stroke: black)

  let has-footer = footer-left != none or footer-right != none
  let page-width = 21cm
  let page-height = 29.7cm
  let content-width = page-width - 2 * page-padding

  // The sides are the same for all languages, only the text uses the direction of the language
  let footer-style(body) = {
    set text(font: font, size: font-footer, fill: palette-text, weight: "regular", dir: ltr)
    set par(leading: 0.7em)
    body
  }
  let footer-part(body) = if body != none { footer-style({ set text(dir: auto); body }) }
  let footer-width = content-width - 2 * card-padding
  let footer = footer-style(footer-row(footer-part(footer-left), footer-part(footer-right), footer-width))

  // The footer is higher if the text needs more lines
  let footer-space = measure(width: footer-width, footer).height + 0.7cm
  let footer-height = calc.max(footer-height, footer-space)
  let margin-bottom = if has-footer { footer-height } else { page-padding }

  // Lined up with the text inside the cards
  let footer-container = if has-footer {
    pad(x: card-padding, block(width: 100%, height: footer-height, align(horizon, footer)))
  }

  let content-height = page-height - page-padding - margin-bottom

  // The image is tinted with the page color, so that the cards stand out from it
  let background-container = if bg-image != none {
    place(image(bg-image.path, alt: bg-image.alt, width: 100%, height: 100%, fit: "cover"))
    place(rect(width: 100%, height: 100%, fill: palette-info.transparentize(bg-image-opacity)))
  }

  set page(
    width: page-width,
    height: page-height,
    margin: (x: page-padding, top: page-padding, bottom: margin-bottom),
    fill: palette-info,
    background: background-container,
    footer: footer-container,
    footer-descent: 0pt,
  )

  // Styles that a brand file can change are set here, so that the template keeps its own
  show link: underline
  show link: set text(fill: palette-text)
  show heading: set text(font: font, style: "normal")
  show heading: set par(leading: 0.7em)
  show heading.where(level: 1): set text(size: font-h1, weight: 700, fill: palette-text)
  show heading.where(level: 2): set text(size: font-h2, weight: 700, fill: palette-text)
  show heading.where(level: 3): set text(size: font-h3, weight: 700, fill: palette-text)
  show heading.where(level: 4): set text(size: font-h4, weight: 700, fill: palette-text)
  show heading.where(level: 5): set text(size: font-h5, weight: 700, fill: palette-text)
  show heading.where(level: 6): set text(size: font-h6, weight: 700, fill: palette-text)
  show heading: it => {
    set block(below: 0.5em)
    it
  }

  let label = (body, size: font-label, fill: palette-accent) => text(
    size: size,
    weight: 700,
    tracking: 0.1em,
    fill: fill,
    top-edge: "cap-height",
    bottom-edge: "baseline",
    {
      show link: set text(fill: fill)
      body
    },
  )

  // Icons are measured by their visible extent so that they can be centered on text
  let icon = (name, size: font-info-icon, fill: palette-accent) => fa-icon(
    name,
    solid: true,
    size: size,
    fill: fill,
    top-edge: "bounds",
    bottom-edge: "bounds",
  )

  let card = (body, fill: white, height: auto, inset: card-padding) => block(
    width: 100%,
    height: height,
    fill: fill,
    radius: card-radius,
    inset: inset,
    clip: true,
    spacing: 0pt,
    body,
  )

  let hero-text = (
    if subtitle != none { label(size: font-hero-subtitle, subtitle) },
    if title != none {
      set par(leading: 0.45em)
      text(
        size: font-hero-title,
        weight: 700,
        fill: palette-text,
        top-edge: "cap-height",
        bottom-edge: "baseline",
        title,
      )
    },
    if description != none {
      text(size: font-hero-description, fill: palette-text, description)
    },
  ).filter(part => part != none)

  let has-banner = art-image != none or logo-image != none

  // The artwork is placed before the text, so that it can extend behind it
  let hero = {
    if art-image != none {
      place(
        top + right,
        dx: card-padding,
        dy: -card-padding,
        image(art-image.path, alt: art-image.alt, height: art-height),
      )
    }
    if logo-image != none {
      // A logo that is wider than the card is scaled down
      place(top + left, image(logo-image.path, alt: logo-image.alt, height: logo-height, fit: "contain"))
    }
    if has-banner { v(banner-height - card-padding) }
    if hero-text.len() > 0 { grid(columns: 1fr, row-gutter: 17pt, ..hero-text) }
  }

  let info-item = (name, title, value) => if value != none {
    grid(
      columns: 1fr,
      row-gutter: (16pt, 9pt),
      icon(name),
      label(title),
      text(size: font-info-value, weight: 700, fill: palette-text, top-edge: "cap-height", value),
    )
  }

  let info-items = (
    info-item("calendar-days", upper(labels.date), date-range),
    info-item("location-dot", upper(labels.location), location),
    info-item("calendar-check", upper(labels.deadline), deadline),
  ).filter(item => item != none)

  let link-card = if info != none {
    grid(
      columns: (1fr, auto),
      column-gutter: 18pt,
      align: horizon,
      grid(
        columns: 1fr,
        row-gutter: 13pt,
        label(size: font-base * 0.77, upper(labels.info)),
        {
          show underline: it => it.body
          text(
            size: font-link,
            weight: 700,
            fill: palette-text,
            top-edge: "x-height",
            bottom-edge: "baseline",
            info,
          )
        },
      ),
      circle(
        radius: font-base * 1.45,
        fill: palette-info,
        align(center + horizon, icon("arrow-right", size: font-base * 1.45)),
      ),
    )
  }

  let (lead, sections) = if content != none {
    split-sections(content)
  } else {
    (lead: none, sections: ())
  }

  context {
    let is-empty = part => part == none or measure(width: content-width, part).height == 0pt

    // Each row holds cards of equal width and height. Rows marked with `stretch`
    // share the free space on the page.
    let row = (..cells, stretch: false, fill: white, inset: card-padding) => {
      let cells = cells.pos()
      let cell-width = (content-width - (cells.len() - 1) * card-gap) / cells.len()
      let heights = cells.map(cell => measure(width: cell-width, card(cell, inset: inset)).height)
      (cells: cells, stretch: stretch, fill: fill, inset: inset, height: calc.max(..heights))
    }

    let rows = ()
    if has-banner or hero-text.len() > 0 { rows.push(row(hero)) }
    if info-items.len() > 0 { rows.push(row(..info-items)) }
    if link-card != none {
      rows.push(row(link-card, inset: (x: card-padding, y: card-padding * 0.9)))
    }
    if not is-empty(lead) { rows.push(row(lead, stretch: true)) }
    for pair in sections.chunks(2) { rows.push(row(..pair, stretch: true)) }
    if not is-empty(body) { rows.push(row(body, stretch: true)) }
    // Rows from here on are placed at the bottom of the page
    let bottom-start = rows.len()
    // Footnotes are placed on the page, without a card
    if notes.len() > 0 {
      rows.push(row(note-list(notes, font-note), fill: none, inset: (x: card-padding, y: 0.1cm)))
    }

    let used-height = rows.map(row => row.height).sum(default: 0pt) + (rows.len() - 1) * card-gap
    let free-height = calc.max(0pt, content-height - used-height)
    let stretch-count = rows.filter(row => row.stretch).len()

    let remaining = content-height
    for (i, row) in rows.enumerate() {
      if i == bottom-start and stretch-count == 0 { v(free-height) }

      let extra = if row.stretch { free-height / stretch-count } else { 0pt }
      // A row that does not fit in the remaining space moves to the next page, unless
      // that leaves a large gap or it is taller than a page. It then breaks across pages.
      let height = row.height + extra
      let gap = if i == 0 { 0pt } else { card-gap }
      let overflows = gap + height > remaining + 0.01pt
      let breaks = overflows and row.stretch and (
        remaining > content-height * 0.25 or height > content-height
      )
      if breaks {
        remaining = content-height - calc.rem((gap + height - remaining).pt(), content-height.pt()) * 1pt
      } else if overflows {
        remaining = content-height - height
      } else {
        remaining -= gap + height
      }

      block(
        width: 100%,
        breakable: breaks,
        // Keeps the footnotes from ending up alone on a new page
        sticky: not breaks and i >= bottom-start - 1 and i < rows.len() - 1,
        above: gap,
        below: 0pt,
        grid(
          columns: (1fr,) * row.cells.len(),
          column-gutter: card-gap,
          ..row.cells.map(cell => card(
            cell,
            fill: row.fill,
            inset: row.inset,
            height: if breaks { auto } else { height },
          )),
        ),
      )
    }
  }
}
