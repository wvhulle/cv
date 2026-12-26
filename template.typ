

#let format-date-range(start, end) = {
  if end != none { start + " - " + end } else { start + " - current" }
}

#let two-row-grid(left-top, right-top, left-bottom, right-bottom) = context {
  if target() == "html" {
    html.div(class: "entry-heading")[
      #html.div(class: "entry-heading-row")[
        #html.span(class: "entry-organization", left-top)
        #html.span(class: "entry-location", right-top)
      ]
      #html.div(class: "entry-heading-row")[
        #html.span(class: "entry-role", left-bottom)
        #html.span(class: "entry-period", right-bottom)
      ]
    ]
  } else {
    grid(
      columns: (1fr, auto),
      align: (left, right),
      row-gutter: 0.4em,
      left-top, right-top,
      left-bottom, right-bottom,
    )
  }
}

#let render-entry-block(header, items) = context {
  if target() == "html" {
    html.article(class: "resume-entry")[
      #header
      #if items.len() > 0 { list(..items) }
    ]
  } else {
    block(breakable: false)[
      #header
      #if items.len() > 0 {
        v(-0.3em)
        list(..items)
      }
    ]
  }
}

#let resource-link-tag(kind: str, destination: str, fill: color) = context {
  if target() == "html" {
    html.span(class: "resource-link resource-link-" + kind, link(destination, kind))
  } else {
    box(radius: 0.2em, fill: fill, link(destination, kind))
  }
}

#let circular-profile(img, radius: 1.5em, offset: 1em) = {
  let size = radius * 2
  box(
    move(
      dy: offset,
      block(
        height: size,
        width: size,
        clip: true,
        radius: radius,
        img,
      ),
    ),
  )
}

#let section(title, body) = [
  #heading(level: 2, smallcaps(title))
  #body
]

#let project(
  title: content,
  description: content,
  languages: (),
  skills: (),
  source: none,
  docs: none,
  slides: none,
  live: none,
) = {
  let languages = if languages.len() > 0 {
    "(" + languages.map(a => text(a)).join(", ") + ")"
  } else { none }
  let methods = if skills.len() > 0 {
    "Skills: " + skills.map(a => text(style: "italic", a)).join(", ")
  } else { none }
  [*#title:* #description #methods #languages
    #if source != none { resource-link-tag(kind: "source", destination: source, fill: yellow.lighten(70%)) }
    #if docs != none { resource-link-tag(kind: "docs", destination: docs, fill: blue.lighten(70%)) }
    #if slides != none { resource-link-tag(kind: "slides", destination: slides, fill: red.lighten(70%)) }
    #if live != none { resource-link-tag(kind: "live", destination: live, fill: green.lighten(70%)) }
  ]
}

#let experience(
  organization: content,
  industry: content,
  location: content,
  title: content,
  start-date: content,
  end-date: none,
  items: (),
) = {
  let date-range = format-date-range(start-date, end-date)

  let header = two-row-grid(
    [*#organization* (#industry)],
    [#location],
    text(size: 10pt, style: "italic")[#title],
    text(size: 10pt, style: "italic")[#date-range],
  )

  render-entry-block(header, items)
}

#let education(
  organization: content,
  industry: content,
  location: content,
  degree: content,
  thesis: none,
  start-date: content,
  end-date: none,
  courses: (),
  volunteering: none,
) = {
  let date-range = format-date-range(start-date, end-date)

  let format-courses(courses) = {
    if courses.len() == 0 { return none }
    let items = (upper(courses.at(0).at(0)) + courses.at(0).slice(1),) + courses.slice(1)
    items.slice(0, -1).join(", ") + " and " + items.last()
  }

  let items = ()
  let formatted-courses = format-courses(courses)
  if formatted-courses != none {
    items.push([*Courses:* #formatted-courses.])
  }
  if volunteering != none {
    items.push([*Volunteering:* #volunteering])
  }

  let degree-content = context {
    if target() == "html" [
      #emph(degree)
      #if thesis != none { html.span(class: "entry-thesis")[Project: #thesis] }
    ] else [
      #text(size: 10pt, style: "italic")[#degree]
      #if thesis != none [
        #v(-0.5em)
        #text(size: 9pt, fill: rgb(80, 80, 80))[Project: #thesis]
      ]
    ]
  }

  let header = two-row-grid(
    [*#organization* (#industry)],
    [#location],
    degree-content,
    text(size: 10pt, style: "italic")[#date-range],
  )

  render-entry-block(header, items)
}



#let resume(
  name: content,
  email: content,
  website: content,
  phone: content,
  profile-image: none,
  font: "Fira Sans",
  font-code: "Fira Mono",
  theme: "default",
  pdf-download-path: none,
  body,
) = {
  let theme-colors = (
    default: (accent: gray, text: black),
    blue: (accent: blue.darken(20%), text: black),
    green: (accent: green.darken(30%), text: black),
  )

  let colors = theme-colors.at(theme, default: theme-colors.default)

  set document(title: name + " – Resume", author: name)
  set page(paper: "a4", margin: 2cm)
  set text(font: font, fill: colors.text, size: 1.1em)
  set par(justify: true)
  set heading(numbering: "1.")

  show raw: set text(font: font-code, size: 1.1em)
  show link: linked => context {
    if target() == "html" { linked } else { underline(stroke: colors.accent, linked) }
  }

  context {
    if target() == "html" {
      html.header(class: "resume-header")[
        #html.h1(name)
        #if profile-image != none { html.div(class: "profile-image", profile-image) }
        #html.address(class: "contact-links")[
          #link("mailto:" + email, email)
          #link("https://" + website, website)
          #link("tel:" + phone.replace(" ", ""), phone)
          #if pdf-download-path != none { link(pdf-download-path, "Download PDF") }
        ]
      ]
    } else {
      grid(
        columns: (1fr, 1fr, 1fr),
        align: (left + bottom, horizon, right + bottom),
        [
          #text(size: 22pt, weight: "bold")[#name]
        ],
        [#if profile-image != none [
          #v(-3em)
          #h(1em)#circular-profile(profile-image, radius: 2em)
        ]],
        text(size: 10pt)[
          #link("mailto:" + email) \
          #link(website) \
          #link("tel:" + phone)
        ],
      )
    }
  }

  context {
    if target() == "html" { html.main(body) } else { body }
  }
}
