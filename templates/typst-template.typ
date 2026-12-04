// Minimalist Typst preview profile visually matching Springer Nature (sn-jnl).
// Designed for fast local/Codespaces previews alongside the native LaTeX build.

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
  linestretch: 1.05,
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

  // Centered page number in footer (matches sn-jnl)
  set page(
    footer: context align(center)[
      #text(size: 9.5pt, fill: black)[#counter(page).display("1")]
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
  show raw.where(block: false): set text(font: codefont, size: 0.84em, fill: black) if codefont != none
  show raw.where(block: true): set text(font: codefont, size: 0.78em, fill: black) if codefont != none

  set par(
    justify: true,
    leading: linestretch * 0.62em,
    spacing: 0.9em,
  )

  // Springer-style link/citation blue
  show link: set text(fill: rgb("#0b4ea2"))

  // Decimal heading hierarchy matching sn-jnl
  set heading(numbering: sectionnumbering)
  show heading: set text(hyphenate: false, fill: black)
  show heading: set block(sticky: true)

  show heading.where(level: 1): it => block(above: 1.45em, below: 0.6em)[
    #set text(size: 12.5pt, weight: "bold")
    #it
  ]
  show heading.where(level: 2): it => block(above: 1.15em, below: 0.45em)[
    #set text(size: 10.8pt, weight: "bold")
    #it
  ]
  show heading.where(level: 3): it => block(above: 0.95em, below: 0.35em)[
    #set text(size: 10pt, weight: "bold", style: "italic")
    #it
  ]

  // Indented blockquote matching sn-jnl prose quote
  show quote.where(block: true): it => block(
    width: 100%,
    inset: (left: 1.5em, right: 1.5em, top: 0.2em, bottom: 0.2em),
    above: 1.0em,
    below: 1.1em,
  )[
    #set text(size: 9pt)
    #set par(leading: 0.58em)
    #it.body
  ]

  // Clean fenced code blocks
  show raw.where(block: true): it => block(
    width: 100%,
    fill: luma(248),
    stroke: 0.4pt + luma(215),
    inset: 8pt,
    radius: 2pt,
    above: 0.7em,
    below: 0.9em,
  )[
    #set par(justify: false, leading: 0.52em)
    #it
  ]

  // Compact tables matching sn-jnl longtables
  show table: it => {
    set text(size: 8pt)
    set par(justify: false, leading: 0.5em)
    it
  }
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => block(width: 100%, above: 0.45em, below: 0.5em)[
    #set align(left)
    #set text(size: 9pt, fill: black)
    #set par(justify: false, leading: 0.55em)
    #it
  ]

  // --- Centered Springer Nature (sn-jnl) title block ---
  let has-title-block = title != none or (authors != none and authors != ()) or abstract != none
  if has-title-block {
    block(width: 100%, above: 1.5em, below: 1.6em)[
      #set align(center)
      #set par(justify: false)

      // Title (regular weight, 17pt, no hyphenation — matches sn-jnl)
      #if title != none {
        block(width: 92%, below: if subtitle != none { 0.45em } else { 1.1em })[
          #set text(size: 17pt, weight: "regular", hyphenate: false)
          #set par(leading: 0.65em)
          #title
          #if thanks != none {
            footnote(thanks, numbering: "*")
            counter(footnote).update(n => n - 1)
          }
        ]
      }

      // Optional draft subtitle (understated)
      #if subtitle != none {
        block(width: 92%, below: 1.0em)[
          #set text(size: 10pt, style: "italic", fill: luma(70), hyphenate: false)
          #set par(leading: 0.55em)
          #subtitle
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
        block(below: 0.7em)[
          #set text(size: 11pt)
          #author-items.join(", ", last: " and ")
        ]
      }

      // Deduplicated affiliations centered below (never overlapping)
      #if affiliations != none and affiliations.len() > 0 {
        block(width: 94%, below: 0.9em)[
          #set text(size: 9.5pt)
          #set par(leading: 0.58em)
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
        block(width: 92%, above: 0.8em, below: 0.5em)[
          #set align(left)
          #set text(size: 9pt)
          #set par(justify: true, leading: 0.58em)
          #text(weight: "bold")[#abstract-title] #h(0.5em) #abstract
        ]
      }

      #if keywords != none and keywords.len() > 0 {
        block(width: 92%, above: 0.4em, below: 0.4em)[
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

#set table(
  inset: (x: 4pt, y: 3.5pt),
  stroke: none,
)
