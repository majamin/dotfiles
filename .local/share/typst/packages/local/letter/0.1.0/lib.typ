// A plain personal letter template.
//
// Usage:
//   #import "letter.typ": letter
//   #show: letter.with(sender: (...), recipient: [...], ...)
//   Body text goes here.

#let serif = ("Equity B", "Libertinus Serif")
#let caps = ("Equity B Caps", "Libertinus Serif")

// Small caps, using the dedicated caps font when it is installed.
#let sc(body, tracking: 0.06em) = text(font: caps, tracking: tracking, body)

#let letter(
  sender: (
    name: "Your Name",
    address: (),
    contact: (),
  ),
  recipient: none,
  date: datetime.today(),
  date-format: "[month repr:long] [day padding:none], [year]",
  subject: none,
  salutation: none,
  closing: "Sincerely,",
  signature: none,
  enclosures: none,
  paper: "us-letter",
  font-size: 11.5pt,
  body,
) = {
  let ink = rgb("#1a1a1a")
  let muted = rgb("#6b6b6b")
  let rule = rgb("#bdbdbd")

  set document(title: if subject != none { subject } else { "Letter" }, author: sender.name)

  set page(
    paper: paper,
    margin: (top: 1in, bottom: 1in, x: 1.25in),
    footer: context {
      let n = counter(page).get().first()
      if n > 1 {
        set text(size: 0.8em, fill: muted)
        sc(lower(sender.name))
        h(1fr)
        str(n)
      }
    },
  )

  set text(font: serif, size: font-size, fill: ink, lang: "en", region: "CA", hyphenate: false)
  set par(leading: 0.68em, spacing: 1.15em, justify: false)

  // Letterhead: name on the left, address and contact details on the right.
  {
    set text(size: 0.82em, fill: muted)
    set par(leading: 0.5em, spacing: 0.5em)
    grid(
      columns: (1fr, auto),
      align: (left + bottom, right + bottom),
      text(size: 1.95em / 0.82, fill: ink, sc(lower(sender.name), tracking: 0.04em)),
      (sender.address + sender.contact).join(linebreak()),
    )
  }
  v(0.7em)
  line(length: 100%, stroke: 0.4pt + rule)
  v(1.8em)

  // Date
  if date != none {
    if type(date) == datetime { date.display(date-format) } else { date }
    v(1.2em)
  }

  // Recipient block
  if recipient != none {
    block(recipient)
    v(1.2em)
  }

  // Subject line
  if subject != none {
    sc(lower(subject))
    v(0.4em)
  }

  if salutation != none {
    salutation
    v(0.2em)
  }

  body

  // Closing and signature
  if signature == none { signature = sender.at("signature", default: none) }
  v(1.4em)
  block(breakable: false)[
    #closing
    // The signature takes about the same space as a handwritten one. The
    // negative spacing lets it overlap the lines above and below slightly.
    #if signature != none {
      v(-0.9em)
      block(signature)
      v(-0.8em)
    } else {
      v(2.8em)
    }
    #sender.name
  ]

  if enclosures != none {
    v(1.4em)
    set text(size: 0.88em, fill: muted)
    sc("enclosures")
    h(0.6em)
    if type(enclosures) == array { enclosures.join(", ") } else { enclosures }
  }
}

#import "me.typ": me
