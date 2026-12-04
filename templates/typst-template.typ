// Minimalist Typst preview profile visually matching Springer Nature (sn-jnl).
// Uses exact sn-jnl.cls single-column page geometry (31pc x 194.25mm on A4)
// and bundled New Computer Modern fonts for fast local/Codespaces previews.

#let article(
  title: none,
  subtitle: none,
  authors: none,
  affiliations: (),
  keywords: (),
  date: none,
  abstract-title: none,
  abstract: none,
  thanks: none,
  lang: "en",
  region: "GB",
  font: ("New Computer Modern",),
  fontsize: 10pt,
  mathfont: ("New Computer Modern Math",),
  codefont: ("DejaVu Sans Mono",),
  linestretch: 1.0,
  sectionnumbering: none,
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  doc,
) = {
  // PDF document metadata
  set document(title: title, keywords: keywords)
  set document(
    author: authors.map(a => content-to-string(a.name)).join(", ", last: " & "),
  ) if authors != none and authors != ()

  // Exact sn-jnl.cls single-column page geometry (31pc = 130.74mm, textheight = 194.25mm)
  // with centered page number 10mm below the text block (footskip = 10mm).
  set page(
    paper: "a4",
    margin: (
      top: 33.5mm,
      bottom: 69.25mm,
      left: 39.6mm,
      right: 39.6mm,
    ),
    footer-descent: 10mm,
    footer: context align(center)[
      #text(size: 10pt, fill: black)[#counter(page).display("1")]
    ],
  )

  // Base typography (New Computer Modern, bundled in Typst)
  set text(
    font: font,
    size: fontsize,
    lang: lang,
    region: region,
    fill: black,
  )
  show math.equation: set text(font: mathfont) if mathfont != none
  show raw.where(block: false): set text(font: codefont, size: 0.85em, fill: black) if codefont != none
  show raw.where(block: true): set text(font: codefont, size: 0.78em, fill: black) if codefont != none

  set par(
    justify: true,
    leading: linestretch * 0.65em,
    spacing: 0.85em,
  )

  // Springer-style hyperref blue for links and cross-references
  show link: set text(fill: rgb("#0000ee"))
  show ref: set text(fill: rgb("#0000ee"))

  // Decimal heading hierarchy matching sn-jnl.cls
  set heading(numbering: sectionnumbering)
  show heading: set text(hyphenate: false, fill: black)
  show heading: set block(sticky: true)

  show heading.where(level: 1): it => block(above: 1.5em, below: 0.65em)[
    #set text(size: 13pt, weight: "bold")
    #it
  ]
  show heading.where(level: 2): it => block(above: 1.2em, below: 0.5em)[
    #set text(size: 11pt, weight: "bold")
    #it
  ]
  show heading.where(level: 3): it => block(above: 1.0em, below: 0.4em)[
    #set text(size: 10pt, weight: "bold")
    #it
  ]

  // Indented prose blockquote matching sn-jnl
  show quote.where(block: true): it => block(
    width: 100%,
    inset: (left: 1.2em, right: 0.4em, top: 0.1em, bottom: 0.1em),
    above: 0.8em,
    below: 1.2em,
  )[
    #set text(size: 8.8pt)
    #set par(leading: 0.58em)
    #it.body
  ]

  // Clean fenced code blocks
  show raw.where(block: true): it => block(
    width: 100%,
    fill: luma(250),
    stroke: 0.4pt + luma(220),
    inset: 7pt,
    radius: 2pt,
    above: 0.7em,
    below: 0.9em,
  )[
    #set par(justify: false, leading: 0.52em)
    #it
  ]

  // Compact left-aligned booktabs tables matching sn-jnl longtables
  show table: it => {
    set text(size: 7.8pt)
    set par(justify: false, leading: 0.5em)
    show raw.where(block: false): r => text(font: codefont, size: 0.85em)[#r.text.replace("_", "_\u{200B}").replace("/", "/\u{200B}")]
    it
  }
  show table.cell: set align(left + top)
  set table.hline(stroke: 0.45pt + black)
  set table(
    inset: (x: 4pt, y: 3.5pt),
    stroke: (_, y) => if y == 0 {
      (top: 0.5pt + black)
    } else {
      none
    },
  )
  show figure.where(kind: "quarto-float-tbl"): set block(breakable: true)
  show figure.where(kind: "quarto-float-tbl"): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => block(width: 100%, above: 0.45em, below: 0.5em)[
    #set align(left)
    #set text(size: 9pt, fill: black)
    #set par(justify: false, leading: 0.55em)
    #it
  ]

  // Hanging-indent References block matching sn-basic.bst
  show <refs>: it => {
    set text(size: 9pt)
    set par(
      justify: true,
      hanging-indent: 1.5em,
      leading: 0.58em,
      spacing: 0.78em,
    )
    it
  }

  // --- Centered Springer Nature (sn-jnl) title block ---
  let has-title-block = title != none or (authors != none and authors != ()) or abstract != none
  if has-title-block {
    block(width: 100%, above: 38pt, below: 32pt)[
      #set align(center)
      #set par(justify: false)

      // Title (regular weight, 17pt, no hyphenation — matches sn-jnl)
      #if title != none {
        block(width: 96%, below: 20pt)[
          #set text(size: 17pt, weight: "regular", hyphenate: false)
          #set par(leading: 0.65em)
          #title
          #if thanks != none {
            footnote(thanks, numbering: "*")
            counter(footnote).update(n => n - 1)
          }
        ]
      }

      // Authors on a single centered line with superscript affiliation numbers
      #if authors != none and authors != () {
        let author-items = authors.map(author => {
          let label = if author.orcid != none {
            link("https://orcid.org/" + author.orcid)[#text(fill: black)[#author.name]]
          } else {
            [#author.name]
          }
          let aff-str = author.affiliations.join(",")
          [#label#if aff-str != "" [#super[#aff-str]]]
        })
        block(below: 8pt)[
          #set text(size: 11pt)
          #author-items.join(", ", last: " and ")
        ]
      }

      // Deduplicated affiliations centered below (never overlapping)
      #if affiliations != none and affiliations.len() > 0 {
        block(width: 96%, below: 24pt)[
          #set text(size: 9.5pt)
          #set par(leading: 0.6em)
          #for aff in affiliations {
            let parts = ()
            if aff.at("department", default: none) != none { parts.push(aff.department) }
            if aff.name != none { parts.push(aff.name) }
            if aff.city != none { parts.push(aff.city) }
            if aff.country != none { parts.push(aff.country) }
            [#super[#aff.number]#parts.join(", "). \ ]
          }
        ]
      }

      // Abstract & Keywords (Springer sn-jnl style when present)
      #if abstract != none {
        block(width: 100%, above: 4pt, below: 8pt)[
          #set align(left)
          #set text(size: 9pt)
          #set par(justify: true, leading: 0.58em)
          #text(weight: "bold")[#abstract-title] #h(0.5em) #abstract
        ]
      }

      #if keywords != none and keywords.len() > 0 {
        block(width: 100%, above: 4pt, below: 4pt)[
          #set align(left)
          #set text(size: 9pt)
          #text(weight: "bold")[Keywords:] #h(0.35em) #keywords.join(", ")
        ]
      }
    ]
  }

  // Optional Table of Contents
  if toc {
    let t = if toc_title == none { auto } else { toc_title }
    block(above: 0em, below: 1.5em)[
      #outline(title: t, depth: toc_depth, indent: toc_indent)
    ]
  }

  doc
}
