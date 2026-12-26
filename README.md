# Resume

This is my personal software engineer CV / resume + template.

Feel free to import the `template.typ` file (and its dependencies) for creating your own resume. It is flexible in terms of pages using a ranking system.

_Reminder for myself: always run `typst compile resume.typ` before pushing._

## Web version

`nix build .#resume-site` renders the same `resume.typ` with Typst's experimental HTML export and bundles it with `resume.css`, the PDF and the web fonts. The result is served at [cv.willemvanhulle.be](https://cv.willemvanhulle.be). `template.typ` picks HTML elements or the paged layout based on `target()`.
