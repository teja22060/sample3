const LIMITS = { businessPanMb: 5, moaAoaMb: 15, signatoryPanMb: 5 };
const PAN_RE = /^[A-Z]{5}[0-9]{4}[A-Z]$/;
const GST_RE = /^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$/;

const state = {
  entity: null,
  uploads: {},
  gstin: null,
  mobile: null,
};

const steps = {
  auth: { heading: "Select the country your business is incorporated in", route: "auth" },
  profiling: { heading: "Tell us your Business PAN", route: "profiling" },
  profilingType: { heading: "Select your business type", route: "profiling-type" },
  hub: { heading: "Onboarding", route: "hub", spinner: true },
  businessType: { heading: "Select your Business Type", route: "business-type" },
  businessSubtype: { heading: "Select your Business Subtype", route: "business-subtype", skeleton: true },
  businessPanUpload: { heading: "Upload your Business PAN", route: "business-pan-upload", upload: "business_pan" },
  businessPanText: { heading: "Add your Business PAN", route: "business-pan-text" },
  businessPanName: { heading: "Add your Business PAN Name", route: "business-pan-name" },
  incorporation: { heading: "Confirm Date of Incorporation", route: "incorporation" },
  ckycBusiness: { heading: "Information fetched from Central KYC", route: "ckyc-business" },
  brand: { heading: "Select your brand name", route: "brand" },
  reviewBusiness: { heading: "Review/ Edit Business details", route: "review-business" },
  documents: { heading: "Upload Additional Documents", route: "documents" },
  gstin: { heading: "Select GSTIN", route: "gstin" },
  reviewDocs: { heading: "Review/ Edit", sub: "Business documents", route: "review-docs" },
  board: { heading: "Upload Board Resolution Or Power of Attorney", route: "board" },
  signatoryPanText: { heading: "Share PAN details for Authorised Signatory", route: "signatory-pan-text" },
  signatoryPanUpload: { heading: "Upload your Signatory PAN", route: "signatory-pan-upload", upload: "signatory_pan" },
  identity: { heading: "Add identity proof for authorised signatory", route: "identity" },
  otpMobile: { heading: "Auto-fill KYC details", route: "otp-mobile" },
  otpEnter: { heading: "Enter OTP", route: "otp-enter" },
  ckycSignatory: { heading: "Information fetched from Central KYC", route: "ckyc-signatory" },
  address: { heading: "Review Registered Business Address", route: "address" },
  bank: { heading: "Add your Bank details", route: "bank" },
  dashboard: { heading: "welcome to Razorpay", route: "dashboard" },
};

function currentStepKey() {
  const hash = location.hash.replace(/^#\/?/, "") || "auth";
  return hash;
}

function showLoader(id, ms) {
  const el = document.getElementById(id);
  if (!el) return Promise.resolve();
  el.classList.remove("hidden");
  return new Promise((r) => setTimeout(() => { el.classList.add("hidden"); r(); }, ms));
}

function alert(msg, cls = "error") {
  const box = document.getElementById("alerts");
  const p = document.createElement("p");
  p.className = cls;
  p.textContent = msg;
  box.appendChild(p);
}

function clearAlerts() {
  document.getElementById("alerts").innerHTML = "";
}

async function validatePanApi(pan) {
  if (!PAN_RE.test(pan)) {
    return { valid: false, message: "PAN validation error" };
  }
  const res = await fetch("/api/v1/pan/validate", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ pan }),
  });
  return res.json();
}

async function validateGstApi(gstin) {
  if (!GST_RE.test(gstin)) {
    return { valid: false, message: "GSTIN validation error" };
  }
  const res = await fetch("/api/v1/gstin/validate", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ gstin }),
  });
  return res.json();
}

function fileLimitMb(kind) {
  if (kind === "business_pan" || kind === "signatory_pan") return LIMITS.businessPanMb;
  return LIMITS.moaAoaMb;
}

function checkUpload(file, kind) {
  const max = fileLimitMb(kind) * 1024 * 1024;
  if (file.size > max) {
    return { ok: false, error: `File exceeds ${fileLimitMb(kind)} MB` };
  }
  const name = file.name.toLowerCase();
  if (kind === "business_pan" || kind === "signatory_pan") {
    if (!/\.(pdf|jpe?g|png)$/.test(name)) return { ok: false, error: "Invalid format" };
  } else {
    if (!/\.(pdf|jpe?g|png|heic|heif)$/.test(name)) return { ok: false, error: "Invalid format" };
  }
  return { ok: true };
}

function renderStep(key) {
  clearAlerts();
  const meta = Object.entries(steps).find(([, v]) => v.route === key);
  const step = meta ? meta[1] : steps.auth;
  document.getElementById("step-heading").textContent = step.heading;
  document.getElementById("step-sub").textContent = step.sub || "";
  const body = document.getElementById("step-body");
  body.innerHTML = "";
  document.getElementById("loader-hub").classList.toggle("hidden", !step.spinner);
  document.getElementById("btn-continue").disabled = false;
  document.getElementById("btn-continue").classList.remove("loading");

  if (key === "auth") {
    body.innerHTML = '<select id="country"><option>India</option><option>Singapore</option><option>United States</option></select>';
  } else if (key === "profiling") {
    body.innerHTML = '<input id="pan-input" placeholder="Enter PAN" data-testid="profiling-pan"/>';
  } else if (key === "business-pan-text") {
    body.innerHTML = '<input id="pan-input" data-testid="business-pan-text" placeholder="Business PAN"/>';
  } else if (key === "business-subtype") {
    body.innerHTML = '<div id="subtype-skeleton">Loading journey</div><div id="subtype-options" class="hidden"><button type="button" data-subtype="Private Limited">Private Limited</button></div>';
    setTimeout(() => {
      document.getElementById("subtype-skeleton").classList.add("hidden");
      document.getElementById("subtype-options").classList.remove("hidden");
    }, 300);
  } else if (step.upload) {
    body.innerHTML = `<div class="upload-zone" data-upload="${step.upload}"><input type="file" data-upload-input="${step.upload}"/></div><div data-upload-status="${step.upload}"></div>`;
    body.querySelector("input[type=file]").addEventListener("change", (e) => onFile(e, step.upload));
  } else if (key === "documents") {
    body.innerHTML = `
      <div class="upload-zone" data-upload="moa"><label>MOA</label><input type="file" data-upload-input="moa"/></div>
      <div class="upload-zone" data-upload="aoa"><label>AOA</label><input type="file" data-upload-input="aoa"/></div>`;
    body.querySelectorAll("input[type=file]").forEach((inp) => inp.addEventListener("change", (e) => onFile(e, inp.dataset.uploadInput)));
  } else if (key === "gstin") {
    body.innerHTML = `<label><input type="radio" name="gst" value="suggested" checked/> <span id="suggested-gstin">29AAACW1234C1Z5</span></label>
      <label><input type="radio" name="gst" value="manual"/> Enter a different GSTIN</label>
      <input id="gst-manual" placeholder="GSTIN" class="hidden"/>`;
  } else if (key === "otp-mobile") {
    body.innerHTML = '<input id="mobile-input" placeholder="Mobile" data-testid="ckyc-mobile"/>';
  } else if (key === "otp-enter") {
    body.innerHTML = '<div id="otp-inputs"></div><p id="resend">Resend OTP in 74s</p>';
    const wrap = document.getElementById("otp-inputs");
    for (let i = 0; i < 6; i++) {
      const inp = document.createElement("input");
      inp.maxLength = 1;
      inp.className = "otp-box";
      inp.dataset.otpIndex = String(i);
      wrap.appendChild(inp);
    }
  } else if (key === "bank") {
    body.innerHTML = '<input id="bank-acct" placeholder="Bank Account number"/><input id="bank-ifsc" placeholder="Bank IFSC code"/>';
  } else if (key === "dashboard") {
    body.innerHTML = '<p>Hey Raviteja, welcome to Razorpay</p><p>Test collecting payments in 2 easy steps</p><button type="button" id="complete-onboarding">Complete Onboarding</button>';
    document.getElementById("test-mode-toggle").checked = true;
  }
  renderMilestones(key);
}

function onFile(e, kind) {
  const file = e.target.files[0];
  if (!file) return;
  const result = checkUpload(file, kind);
  const status = document.querySelector(`[data-upload-status="${kind}"]`) || e.target.closest(".upload-zone");
  if (!result.ok) {
    alert(result.error);
    return;
  }
  state.uploads[kind] = file.name;
  if (status) status.innerHTML = `<span class="success">Uploaded ${file.name}</span>`;
}

function renderMilestones(activeRoute) {
  const ul = document.getElementById("milestones");
  const names = ["Basic details", "Business details", "Business documents", "KYC details"];
  ul.innerHTML = names.map((n) => `<li class="milestone">${n}</li>`).join("");
}

async function onContinue() {
  const key = currentStepKey();
  const btn = document.getElementById("btn-continue");
  btn.classList.add("loading");
  clearAlerts();

  const next = {
    auth: "profiling",
    profiling: "profiling-type",
    "profiling-type": "hub",
    hub: "business-type",
    "business-type": "business-subtype",
    "business-subtype": "business-pan-upload",
    "business-pan-upload": "business-pan-text",
    "business-pan-text": "business-pan-name",
    "business-pan-name": "incorporation",
    incorporation: "ckyc-business",
    "ckyc-business": "brand",
    brand: "review-business",
    "review-business": "documents",
    documents: "gstin",
    gstin: "review-docs",
    "review-docs": "board",
    board: "signatory-pan-text",
    "signatory-pan-text": "signatory-pan-upload",
    "signatory-pan-upload": "identity",
    identity: "otp-mobile",
    "otp-mobile": "otp-enter",
    "otp-enter": "ckyc-signatory",
    "ckyc-signatory": "address",
    address: "bank",
    bank: "dashboard",
  };

  if (key === "business-pan-text") {
    const pan = document.getElementById("pan-input").value.trim().toUpperCase();
    const api = await validatePanApi(pan);
    if (!api.valid) { alert(api.message || "PAN validation error"); btn.classList.remove("loading"); return; }
  }
  if (key === "profiling") {
    const pan = document.getElementById("pan-input").value.trim().toUpperCase();
    const api = await validatePanApi(pan);
    if (!api.valid) { alert(api.message || "PAN validation error"); btn.classList.remove("loading"); return; }
  }
  if (key === "business-pan-upload" && !state.uploads.business_pan) {
    alert("Upload required"); btn.classList.remove("loading"); return;
  }
  if (key === "documents") {
    if (!state.uploads.moa || !state.uploads.aoa) {
      alert("MOA and AOA required"); btn.classList.remove("loading"); return;
    }
    document.getElementById("loader-fetching").classList.remove("hidden");
    await new Promise((r) => setTimeout(r, 400));
    document.getElementById("loader-fetching").classList.add("hidden");
  }
  if (key === "incorporation") {
    await showLoader("loader-processing", 400);
    await showLoader("loader-fetching-smooth", 400);
  }
  if (key === "gstin") {
    const manual = document.getElementById("gst-manual");
    const gst = document.querySelector('input[name="gst"]:checked').value === "manual"
      ? manual.value.trim().toUpperCase()
      : document.getElementById("suggested-gstin").textContent;
    const api = await validateGstApi(gst);
    if (!api.valid) { alert(api.message || "GSTIN validation error"); btn.classList.remove("loading"); return; }
    state.gstin = gst;
  }
  if (key === "bank") {
    const acct = document.getElementById("bank-acct").value.trim();
    if (!/^\d+$/.test(acct)) {
      alert("bank account number validation error");
      btn.classList.remove("loading");
      return;
    }
  }
  if (key === "otp-enter") {
    const otp = Array.from(document.querySelectorAll(".otp-box")).map((i) => i.value).join("");
    if (!/^\d{6}$/.test(otp) || otp === "000000") {
      alert("OTP verification error");
      btn.classList.remove("loading");
      return;
    }
    const res = await fetch("/api/v1/otp/verify", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ otp })});
    const body = await res.json();
    if (!body.valid) { alert(body.message || "OTP verification error"); btn.classList.remove("loading"); return; }
  }

  btn.classList.remove("loading");
  const n = next[key] || key;
  location.hash = "#/" + n;
}

document.getElementById("btn-continue").addEventListener("click", onContinue);
window.addEventListener("hashchange", () => renderStep(currentStepKey()));
renderStep(currentStepKey());