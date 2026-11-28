// One-off student worksheets, in the same look as the Math 9 and Science 9 print runs.
//
//   #import "@local/worksheet:0.1.0": *
//   #show: worksheet.with(title: "Adding Fractions", subject: "Math 9")
//
// Pieces:
//   section(title, note)        a coloured heading strip with an optional italic note
//   q[...]                      a numbered question with working space below it
//   qrow(cols: 3, [..], [..])   numbered questions side by side
//   think[...]                  a numbered question in an orange box, for open answers
//   lines(4)                    ruled lines to write on
//   blank(width: 3cm)           a fill-in-the-blank line inside a sentence
//   answers(cols: 4, ..)        a numbered answer list
//   upside-down[...]            turns anything upside down, for self-check answers

#let primary = rgb("#3f61ad")
#let accent = rgb("#f15622")
#let muted = luma(110)

#let _qnum = counter("worksheet-q")

#let worksheet(
  title: "Worksheet",
  subject: none,
  date: none,
  name-line: true,
  paper: "us-letter",
  margin: 0.6in,
  size: 10.5pt,
  body,
) = {
  set document(title: title, author: "Marian Minar")
  set page(
    paper: paper,
    margin: margin,
    footer: context {
      set text(size: 7.5pt, fill: luma(140))
      if subject != none { subject }
      h(1fr)
      let total = counter(page).final().first()
      if total > 1 { [#counter(page).get().first() / #total] }
    },
  )
  set text(font: "Fira Sans", size: size, lang: "en", region: "CA")
  show math.equation: set text(font: "Fira Math")
  set par(justify: false, leading: 0.8em, spacing: 1.2em)
  set list(spacing: 0.9em)
  set enum(spacing: 0.9em)
  show heading: set text(hyphenate: false)
  show heading.where(level: 1): it => block(above: 1em, below: 0.6em, text(fill: primary, weight: "bold", size: 1.25em, it.body))
  show heading.where(level: 2): it => block(above: 1em, below: 0.5em, text(fill: primary, weight: "bold", size: 1.05em, it.body))

  align(center, {
    if subject != none {
      text(size: 8.5pt, fill: accent, weight: "bold", tracking: 0.12em, upper(subject))
      v(-6pt)
    }
    text(size: 16pt, weight: "bold", fill: primary, title)
    if name-line {
      v(-4pt)
      text(size: 10pt, fill: muted)[
        Name: #box(width: 5.5cm, repeat[.])#h(1cm)Block: #box(width: 2cm, repeat[.])
        #if date != none [#h(1cm)Date: #date]
      ]
    }
  })
  v(8pt)
  body
}

#let section(title, note: none) = block(width: 100%, above: 14pt, below: 8pt, breakable: false, {
  text(size: 10pt, weight: "bold", fill: primary, upper(title))
  if note != none {
    h(8pt)
    text(size: 8.5pt, fill: muted, style: "italic", note)
  }
  v(-6pt)
  line(length: 100%, stroke: 0.6pt + primary)
})

#let q(body, space: 28pt) = {
  _qnum.step()
  block(breakable: false, width: 100%, {
    grid(
      columns: (18pt, 1fr),
      text(size: 9pt, fill: muted)[#context _qnum.display().],
      text(size: 11pt, body),
    )
    v(space)
  })
}

// `columns()` only balances once content overflows a page, so a short set needs a grid.
#let qrow(cols: 3, space: 28pt, ..items) = grid(
  columns: (1fr,) * cols,
  column-gutter: 12pt,
  ..items.pos().map(it => q(it, space: space)),
)

#let think(body, space: 70pt) = {
  _qnum.step()
  block(width: 100%, breakable: false, stroke: 1pt + accent, radius: 2pt, inset: 8pt, {
    grid(
      columns: (18pt, 1fr),
      text(size: 9pt, weight: "bold", fill: accent)[#context _qnum.display()],
      body,
    )
    v(space)
  })
}

#let lines(n, gap: 0.85cm) = block(width: 100%, {
  for _ in range(n) {
    v(gap)
    line(length: 100%, stroke: 0.5pt + luma(170))
  }
})

#let blank(width: 3cm) = box(width: width, stroke: (bottom: 0.6pt + luma(120)))

#let answers(cols: 4, ..items) = {
  set text(size: 9.5pt)
  grid(
    columns: (1fr,) * cols,
    column-gutter: 10pt,
    row-gutter: 12pt,
    ..items.pos().enumerate().map(((i, it)) => [#(i + 1). #it]),
  )
}

#let upside-down(body) = rotate(180deg, reflow: true, block(width: 100%, body))
