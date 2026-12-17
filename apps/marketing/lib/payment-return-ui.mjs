/** Maps GoPay return-status JSON to success-page view keys and app CTA visibility. */

export function viewOf(body) {
  if (!body || !body.state) return "unknown";
  if (body.state === "PAID" && body.mismatch) return "mismatch";
  if (body.state === "PAID") return "paid";
  if (body.state === "PAYMENT_METHOD_CHOSEN") return "method";
  if (body.state === "AUTHORIZED") return "authorized";
  if (body.state === "CANCELED") return "canceled";
  if (body.state === "TIMEOUTED") return "timeout";
  if (body.state === "REFUNDED") return "refunded";
  if (body.state === "PARTIALLY_REFUNDED") return "partial";
  if (body.state === "CREATED") return "created";
  return "created";
}

/** `page` is an entry from the success.html copy map; `platform` is dataset.appPlatform. */
export function shouldShowAppCallToAction(page, platform) {
  return Boolean(page && page.action === "app" && platform !== "ios");
}

/** Display value for #open-app — inline-flex must win over Tailwind utility classes. */
export function openAppButtonDisplay(show) {
  return show ? "inline-flex" : "none";
}