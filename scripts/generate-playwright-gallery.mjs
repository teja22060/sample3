import fs from "node:fs"
import path from "node:path"
import { fileURLToPath } from "node:url"

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..")
const outDir = path.join(root, "tests", "reports", "playwright-gallery")
const outFile = path.join(outDir, "index.html")

const suites = [
  {
    id: "playwright",
    title: "Playwright",
    dir: path.join(root, "tests", "reports", "raw", "playwright", "screenshots"),
    rel: "../raw/playwright/screenshots",
  },
  {
    id: "selenium",
    title: "Selenium",
    dir: path.join(root, "tests", "reports", "raw", "selenium", "screenshots"),
    rel: "../raw/selenium/screenshots",
  },
]

function titleFromFilename(name) {
  const base = name.replace(/\.png$/i, "")
  const withoutStamp = base.replace(
    /-\d{4}-\d{2}-\d{2}T[\d-]+Z-(step|failure)$/i,
    "",
  )
  return withoutStamp.replace(/_/g, " ")
}

function kindFromFilename(name) {
  if (/-failure\.png$/i.test(name)) return "failure"
  if (/-step\.png$/i.test(name)) return "step"
  return "capture"
}

function listImages(dir) {
  return fs.existsSync(dir)
    ? fs
        .readdirSync(dir)
        .filter((f) => f.toLowerCase().endsWith(".png"))
        .sort((a, b) => b.localeCompare(a))
    : []
}

function renderCards(files, relToScreenshots) {
  if (!files.length) {
    return `<p class="empty">No screenshots yet.</p>`
  }
  return `<div class="grid">
${files
  .map((file) => {
    const href = `${relToScreenshots}/${encodeURIComponent(file)}`
    const title = titleFromFilename(file)
    const kind = kindFromFilename(file)
    const badge =
      kind === "failure"
        ? '<span class="badge failure">failure</span>'
        : '<span class="badge step">pass</span>'
    return `  <article class="card">
    <a class="thumb" href="${href}" target="_blank" rel="noopener" title="Open full size">
      <img src="${href}" alt="${title}" loading="lazy" />
    </a>
    <div class="meta">
      ${badge}
      <h2><a href="${href}" target="_blank" rel="noopener">${title}</a></h2>
      <p class="file">${file}</p>
    </div>
  </article>`
  })
  .join("\n")}
</div>`
}

const sections = suites
  .map((suite) => {
    const files = listImages(suite.dir)
    return `<section class="suite" id="${suite.id}">
  <h2>${suite.title} <span class="count">(${files.length})</span></h2>
  ${renderCards(files, suite.rel)}
</section>`
  })
  .join("\n")

const totalImages = suites.reduce((n, s) => n + listImages(s.dir).length, 0)

fs.mkdirSync(outDir, { recursive: true })

const html = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>UI test screenshot gallery</title>
  <style>
    :root { color-scheme: dark; }
    body { font-family: system-ui, sans-serif; margin: 0; padding: 2rem; background: #0a0a0a; color: #eee; }
    a { color: #7dd3fc; }
    header { max-width: 1100px; margin: 0 auto 1.5rem; }
    header p { color: #a3a3a3; line-height: 1.5; }
    .suite { max-width: 1100px; margin: 0 auto 2.5rem; }
    .suite h2 { font-size: 1.15rem; margin-bottom: 1rem; }
    .count { color: #737373; font-weight: normal; }
    .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 1.25rem; }
    .card { background: #141414; border: 1px solid #333; border-radius: 10px; overflow: hidden; }
    .thumb { display: block; background: #1a1a1a; }
    .thumb img { display: block; width: 100%; height: 160px; object-fit: cover; object-position: top; border-bottom: 1px solid #333; }
    .thumb:hover img { opacity: 0.92; }
    .meta { padding: 0.75rem 1rem 1rem; }
    .meta h2 { margin: 0.35rem 0; font-size: 0.95rem; font-weight: 600; line-height: 1.3; }
    .meta h2 a { text-decoration: none; color: #f5f5f5; }
    .meta h2 a:hover { text-decoration: underline; }
    .file { margin: 0; font-size: 0.7rem; color: #737373; word-break: break-all; }
    .badge { font-size: 0.65rem; text-transform: uppercase; letter-spacing: 0.04em; padding: 0.15rem 0.45rem; border-radius: 4px; font-weight: 600; }
    .badge.step { background: #14532d; color: #86efac; }
    .badge.failure { background: #7f1d1d; color: #fca5a5; }
    .empty { max-width: 1100px; margin: 2rem auto; color: #a3a3a3; }
    code { background: #262626; padding: 0.1rem 0.35rem; border-radius: 4px; font-size: 0.85em; }
  </style>
</head>
<body>
  <header>
    <h1>UI screenshot gallery</h1>
    <p>Generated ${new Date().toISOString()} · ${totalImages} image(s)</p>
    <p>
      <a href="../consolidated/index.html">Consolidated QA report</a>
      · Playwright: <code>tests/reports/raw/playwright/screenshots/</code>
      · Selenium: <code>tests/reports/raw/selenium/screenshots/</code>
    </p>
  </header>
  <main>
    ${sections}
  </main>
</body>
</html>
`

fs.writeFileSync(outFile, html)
console.log(`Screenshot gallery: ${outFile} (${totalImages} images)`)