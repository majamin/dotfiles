// Your details, shared by every letter. Copy this file to me.typ (or link
// me.typ to a private copy) and fill it in. me.typ is not kept in the repo.
#let me = (
  name: "Your Name",
  address: (
    "123 Street Rd.",
    "City, Province",
    "A1A 1A1",
  ),
  contact: (
    "555-555-5555",
    "you@example.com",
  ),
  // Used on every letter unless a letter sets its own `signature`.
  // Put a signature.png next to me.typ and use:
  //   signature: image("signature.png", width: 1.6in),
  signature: none,
)
