// Regenerates orders.json. Run: node generate.js
// The first few orders are hand-picked edge cases used in the decks.
const fs = require("fs");

const titles = ["Assam tea, 500 g", "Ceramic mug", "Chai masala", "Steel tumbler", "Pour-over kettle",
  "Darjeeling tea, 250 g", "Tea strainer", "Cardamom pods", "Bamboo tray", "Honey, 1 kg",
  "Green tea, 100 bags", "Ginger biscuits", "Glass teapot", "Coasters, set of 6", "Oolong sampler"];
const statuses = ["placed", "shipped", "delivered", "placed", "shipped"];

const orders = [
  // Normal, shipped: cancelling returns 409
  { id: "1001", order_number: "A-1001", title: "Assam tea, 500 g", status: "shipped", total_minor: 34900,
    currency: "INR", placed_at: "2026-11-02T09:15:00Z", note: "Leave at the door",
    tracking_url: "https://track.example.com/A-1001", items: [{ sku: "TEA-ASM-500", name: "Assam tea, 500 g", qty: 1 }] },
  // Placed: can be cancelled
  { id: "1002", order_number: "A-1002", title: "Ceramic mug", status: "placed", total_minor: 49900,
    currency: "INR", placed_at: "2026-11-05T14:02:00Z", note: null, tracking_url: null,
    items: [{ sku: "MUG-CER-01", name: "Ceramic mug", qty: 2 }] },
  // Session 15 warm-up: a status old clients don't know
  { id: "1003", order_number: "A-1003", title: "Chai masala", status: "on_hold", total_minor: 19900,
    currency: "INR", placed_at: "2026-11-07T08:40:00Z", note: "Gift wrap",
    tracking_url: null, items: [{ sku: "SPC-CHAI-100", name: "Chai masala", qty: 1 }] },
  // Session 24 warm-up: "note" missing entirely, tracking_url null
  { id: "1004", order_number: "A-1004", title: "Steel tumbler", status: "delivered", total_minor: 59900,
    currency: "INR", placed_at: "2026-10-28T17:20:00Z", tracking_url: null,
    items: [{ sku: "TMB-STL-01", name: "Steel tumbler", qty: 1 }], extra_field_from_new_backend: { tier: "gold" } },
];

for (let i = 5; i <= 45; i++) {
  const title = titles[i % titles.length];
  orders.push({
    id: String(1000 + i), order_number: `A-${1000 + i}`, title, status: statuses[i % statuses.length],
    total_minor: 9900 + (i * 3700) % 90000, currency: "INR",
    placed_at: new Date(Date.UTC(2026, 9, 1 + (i % 28), 8 + (i % 10), 0)).toISOString(),
    note: i % 4 === 0 ? "Call before delivery" : null,
    tracking_url: i % 5 === 1 ? `https://track.example.com/A-${1000 + i}` : null,
    items: [{ sku: `SKU-${i}`, name: title, qty: 1 + (i % 3) }],
  });
}

fs.writeFileSync(__dirname + "/orders.json", JSON.stringify(orders, null, 2) + "\n");
console.log(`wrote ${orders.length} orders`);
