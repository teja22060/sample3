#!/usr/bin/env node
/**
 * Build one self-contained Selenium/Cucumber HTML report from cucumber.json.
 * Usage: build-selenium-report.mjs <cucumber.json> <output.html> [--screenshots relDir]
 */
import { readFileSync, writeFileSync, existsSync } from "node:fs"
import path from "node:path"
import { fileURLToPath } from "node:url"

function esc(s) {
  return String(s)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
}

function nsToMs(ns) {
  if (!ns) return "—"
  return `${(Number(ns) / 1_000_000).toFixed(0)} ms`
}

function scenarioStatus(steps) {
  let failed = false
  let skipped = false
  for (const step of steps) {
    const st = step.result?.status
    if (st === "failed") failed = true
    if (st === "skipped") skipped = true
  }
  if (failed) return "failed"
  if (skipped) return "skipped"
  return "passed"
}

function collectScenarios(features) {
  const rows = []
  for (const feature of features) {
    const featureName = feature.name ?? feature.uri ?? "Feature"
    const tags = (feature.tags ?? []).map((t) => t.name).join(" ")
    for (const el of feature.elements ?? []) {
      if (el.type !== "scenario") continue
      const steps = [...(el.steps ?? [])]
      const status = scenarioStatus(steps)
      const scenarioTags = [...(el.tags ?? []).map((t) => t.name), tags].filter(Boolean).join(" ")
      let duration = 0
      for (const s of steps) {
        duration += Number(s.result?.duration ?? 0)
      }
      const failStep = steps.find((s) => s.result?.status === "failed" || s.result?.status === "skipped")
      const err = failStep?.result?.error_message?.split("\n")[0] ?? ""
      rows.push({
        feature: featureName,
        name: el.name,
        tags: scenarioTags,
        status,
        duration,
        steps,
        err,
      })
    }
  }
  return rows
}

/**
 * @param {string} file
 * @param {{ title?: string, screenshotsRel?: string|null }} [opts]
 */
export function renderSeleniumReportHtml(file, opts = {}) {
  if (!existsSync(file)) {
    return `<section class="selenium-missing"><p>No Cucumber JSON at ${esc(file)}</p></section>`
  }
  const features = JSON.parse(readFileSync(file, "utf8"))
  const rows = collectScenarios(features)
  let passed = 0
  let failed = 0
  let skipped = 0
  for (const r of rows) {
    if (r.status === "passed") passed++
    else if (r.status === "failed") failed++
    else skipped++
  }
  const title = opts.title ?? "Selenium Cucumber @smoke"
  const shotRel = opts.screenshotsRel ?? null

  const scenarioRows = rows
    .map((r) => {
      const badge = r.status
      const stepRows = r.steps
        .map((s) => {
          const st = s.result?.status ?? "unknown"
          return `<tr class="step-${st}"><td>${esc(s.keyword ?? "")}${esc(s.name ?? "")}</td><td>${st}</td><td>${nsToMs(s.result?.duration)}</td></tr>`
        })
        .join("")
      const safeName = r.name.replace(/[^\w.-]+/g, "_").slice(0, 80)
      const shot =
        shotRel && badge !== "passed"
          ? `<p class="shot"><img alt="screenshot" src="${esc(shotRel)}/${esc(safeName)}.png" onerror="this.style.display='none'"/></p>`
          : ""
      return `<details class="scenario ${badge}">
<summary><span class="badge ${badge}">${badge.toUpperCase()}</span> <strong>${esc(r.name)}</strong>
<span class="meta">${esc(r.feature)} · ${nsToMs(r.duration)} · ${esc(r.tags)}</span>
${r.err ? `<span class="err-hint">${esc(r.err)}</span>` : ""}</summary>
<table><thead><tr><th>Step</th><th>Status</th><th>Duration</th></tr></thead><tbody>${stepRows}</tbody></table>
${shot}
</details>`
    })
    .join("\n")

  return `<section id="selenium-report">
<style>
#selenium-report{font-family:system-ui,sans-serif;font-size:14px}
#selenium-report .summary{display:flex;gap:1rem;flex-wrap:wrap;margin:0 0 1rem}
#selenium-report .card{padding:.75rem 1rem;border-radius:8px;background:#f4f4f5;min-width:8rem}
#selenium-report .card.fail{background:#fef2f2}
#selenium-report .card.skip{background:#fffbeb}
#selenium-report details.scenario{border:1px solid #e4e4e7;border-radius:8px;margin:.5rem 0;padding:.5rem}
#selenium-report summary{cursor:pointer;list-style:disclosure-closed}
#selenium-report .badge{font-size:11px;font-weight:700;padding:2px 6px;border-radius:4px;margin-right:6px}
#selenium-report .badge.passed{background:#dcfce7;color:#166534}
#selenium-report .badge.failed{background:#fee2e2;color:#991b1b}
#selenium-report .badge.skipped{background:#fef3c7;color:#92400e}
#selenium-report .meta{color:#71717a;margin-left:8px;font-size:12px}
#selenium-report .err-hint{color:#b91c1c;font-size:12px;display:block;margin-top:4px}
#selenium-report table{width:100%;border-collapse:collapse;margin-top:8px;font-size:13px}
#selenium-report th,#selenium-report td{border:1px solid #e4e4e7;padding:4px 8px;text-align:left}
#selenium-report tr.step-failed td{background:#fef2f2}
#selenium-report tr.step-skipped td{background:#fffbeb}
#selenium-report .shot img{max-width:100%;border:1px solid #ccc;margin-top:8px}
</style>
<h2>${esc(title)}</h2>
<div class="summary">
<div class="card">Scenarios: <strong>${rows.length}</strong></div>
<div class="card">Passed: <strong>${passed}</strong></div>
<div class="card fail">Failed: <strong>${failed}</strong></div>
<div class="card skip">Skipped: <strong>${skipped}</strong></div>
</div>
${scenarioRows}
</section>`
}

export function buildSeleniumStandalonePage(file, opts = {}) {
  const body = renderSeleniumReportHtml(file, opts)
  return `<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Selenium QA Report</title></head><body style="margin:1.5rem">${body}</body></html>`
}

const isCli =
  process.argv[1] && path.resolve(fileURLToPath(import.meta.url)) === path.resolve(process.argv[1])

if (isCli) {
  const args = process.argv.slice(2)
  const jsonPath = args[0]
  const outHtml = args[1]
  const screenshotsIdx = args.indexOf("--screenshots")
  const screenshotsRel = screenshotsIdx >= 0 ? args[screenshotsIdx + 1] : null
  if (!jsonPath || !outHtml) {
    console.error("Usage: build-selenium-report.mjs <cucumber.json> <output.html> [--screenshots dir]")
    process.exit(1)
  }
  const html = buildSeleniumStandalonePage(jsonPath, { screenshotsRel })
  writeFileSync(outHtml, html)
  console.log(`Wrote ${outHtml}`)
}