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

// Arranges content in two columns with one section per cell. Sections start at the
// highest heading level found. Anything before the first heading spans the full width.
#let two-column-sections(content) = {
  let children = if content.has("children") { content.children } else { (content,) }
  let depths = children.filter(child => child.func() == heading).map(child => child.depth)
  if depths.len() == 0 {
    return content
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

  lead.join()
  if sections.len() == 1 {
    sections.first().join()
  } else {
    grid(
      columns: (1fr, 1fr),
      column-gutter: 26pt,
      row-gutter: 22pt,
      ..sections.enumerate().map(((i, section)) => {
        // Let an unpaired last section use the full width
        let unpaired = calc.odd(sections.len()) and i == sections.len() - 1
        grid.cell(colspan: if unpaired { 2 } else { 1 }, section.join())
      }),
    )
  }
}

#let nbis-flyer(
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
  content-side-padding: 2.15cm,
  content-top-padding: 2.5cm,
  content-bottom-padding: 2.5cm,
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
  let font-info-icon = font-base * 1.46
  let font-link = font-base * 1.92
  let font-footer = font-h6

  let palette-text = parse-color("text-color", text-color)
  let palette-info = parse-color("info-color", info-color)
  let palette-accent = parse-color("accent-color", accent-color)
  let palette-hero = color.mix((palette-info, 1), (white, 2), space: rgb)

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

  let background-container = {
    if bg-image == none {
      none
    } else {
      image(bg-image.path, alt: bg-image.alt, width: 100%, height: 100%, fit: "cover")
    }
  }

  let has-footer = footer-left != none or footer-right != none

  // The sides are the same for all languages, only the text uses the direction of the language
  let footer-style(body) = {
    set text(font: font, size: font-footer, fill: palette-text, weight: "regular", dir: ltr)
    set par(leading: 0.7em)
    body
  }
  let footer-part(body) = if body != none { footer-style({ set text(dir: auto); body }) }
  let footer-width = 21cm - 2 * content-side-padding
  let footer = footer-style(footer-row(footer-part(footer-left), footer-part(footer-right), footer-width))

  // The footer and the margin below the content are higher if the text needs more lines
  let footer-space = measure(width: footer-width, footer).height + 0.7cm
  let extra-height = calc.max(0pt, footer-space - footer-height)
  let footer-height = footer-height + extra-height
  let content-bottom-padding = content-bottom-padding + extra-height

  // At the bottom edge of every page
  let footer-container = if has-footer {
    pad(x: -content-side-padding, block(
      width: 100%,
      height: footer-height,
      inset: (x: content-side-padding),
      align(horizon, footer),
    ))
  }

  set page(
    paper: "a4",
    fill: auto,
    margin: (
      left: content-side-padding,
      right: content-side-padding,
      top: content-top-padding,
      bottom: content-bottom-padding,
    ),
    background: background-container,
    footer: footer-container,
    footer-descent: content-bottom-padding - footer-height,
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

  let has-banner = art-image != none or logo-image != none
  let banner-space = if has-banner { banner-height } else { 0pt }

  let banner = if has-banner {
    block(
      width: 100%,
      height: banner-height,
      fill: palette-info,
      spacing: 0pt,
    )
  }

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

  // The artwork and logo are placed here rather than in the banner, so that the
  // artwork can extend into the hero while staying behind the text
  let hero = block(width: 100%, fill: palette-hero, spacing: 0pt, {
    if art-image != none {
      place(top + right, dy: -banner-space, image(art-image.path, alt: art-image.alt, height: art-height))
    }
    if logo-image != none {
      place(
        top + left,
        dx: content-side-padding,
        dy: -(banner-height + logo-height) / 2,
        // A logo that is wider than the text is scaled down
        block(
          width: 100% - 2 * content-side-padding,
          height: logo-height,
          image(logo-image.path, alt: logo-image.alt, height: logo-height, fit: "contain"),
        ),
      )
    }
    if hero-text.len() > 0 {
      pad(
        x: content-side-padding,
        top: 0.95cm,
        bottom: 0.9cm,
        grid(columns: 1fr, row-gutter: 17pt, ..hero-text),
      )
    }
  })

  let info-item = (name, title, value) => if value != none {
    grid(
      columns: (font-info-icon * 1.5, auto),
      align: horizon,
      icon(name),
      grid(
        columns: auto,
        row-gutter: 8pt,
        label(title),
        text(size: font-info-value, weight: 700, fill: palette-text, top-edge: "cap-height", value),
      ),
    )
  }

  let info-items = (
    info-item("calendar-days", upper(labels.date), date-range),
    info-item("location-dot", upper(labels.location), location),
    info-item("calendar-check", upper(labels.deadline), deadline),
  ).filter(item => item != none)

  let info-strip = if info-items.len() > 0 {
    block(
      width: 100%,
      fill: palette-info,
      inset: (x: content-side-padding, y: 0.6cm),
      spacing: 0pt,
      grid(
        columns: info-items.len(),
        column-gutter: 1fr,
        align: horizon,
        // Keep long values apart when there is no free space left between the items
        ..info-items.enumerate().map(((i, item)) => pad(
          right: if i < info-items.len() - 1 { 12pt } else { 0pt },
          item,
        )),
      ),
    )
  }

  // Below the dates
  let link-row = if info != none {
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
      icon("arrow-right", size: font-base * 2.15),
    )
  }

  // Footnotes float to the bottom of the last page
  let page-end = if notes.len() > 0 {
    place(bottom, float: true, clearance: 0.8cm, block(width: 100%, note-list(notes, font-note)))
  }

  let has-header = has-banner or hero-text.len() > 0 or info-items.len() > 0 or link-row != none

  if has-header {
    block(
      below: 1cm,
      pad(x: -content-side-padding, top: -content-top-padding, {
        banner
        hero
        info-strip
        if link-row != none {
          block(width: 100%, inset: (x: content-side-padding, top: 0.9cm), spacing: 0pt, link-row)
        }
      }),
    )
  }

  if content != none {
    two-column-sections(content)
  }

  body

  page-end
}
