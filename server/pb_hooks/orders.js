// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Checks orders before they are saved. Loaded by cinema.pb.js.

const MAX_LINES = 50
const MAX_QUANTITY = 20
const MAX_PER_SEAT = 5 // New orders a minute

/** The code printed next to a seat number, e.g. "7k3f9a2c". */
function seatCode(seat, secret) {
  return $security.hs256(seat, secret).slice(0, 8)
}

/**
 * Returns the seat number or throws. When SEAT_SECRET is set, the text must
 * end with the seat's code ("A12-7k3f9a2c"), so that nobody can order to a seat
 * whose code they have not seen.
 */
function readSeat(text) {
  if (typeof text !== "string") throw new BadRequestError("Invalid seat.")
  const secret = $os.getenv("SEAT_SECRET")
  const parts = text.trim().split("-") // The seat, then its code
  const seat = parts[0].toUpperCase()
  if (!/^[A-Z0-9]{2,10}$/.test(seat)) throw new BadRequestError("Invalid seat.")
  if (!secret) {
    if (parts.length !== 1) throw new BadRequestError("Invalid seat.")
    return seat
  }
  // $security.equal takes the same time for every wrong code, so the time
  // does not reveal how much of a guess was right
  const code = (parts[1] || "").toLowerCase()
  if (parts.length !== 2 || !$security.equal(code, seatCode(seat, secret))) {
    throw new BadRequestError("Invalid seat code.")
  }
  return seat
}

/** The random text the application gives each order, so that a repeat is recognised. */
function readKey(text) {
  if (typeof text !== "string" || !/^[0-9a-f]{32}$/.test(text)) {
    throw new BadRequestError("Invalid key.")
  }
  return text
}

/** The order saved with this key or null. */
function findByKey(key) {
  return $app.findRecordsByFilter("orders", "key = {:key}", "", 1, 0, { key })[0] || null
}

/** The time some milliseconds ago, as PocketBase stores it: a space, not a T. */
function timeAgo(milliseconds) {
  return new Date(Date.now() - milliseconds).toISOString().replace("T", " ")
}

/**
 * Limits orders by seat, because everyone on the cinema's Wi-Fi can have the
 * same IP address.
 */
function checkSeatLimit(seat) {
  const recent = $app.countRecords("orders", $dbx.exp(
    "seat = {:seat} AND created > {:since}", { seat, since: timeAgo(60 * 1000) }))
  if (recent >= MAX_PER_SEAT) {
    throw new TooManyRequestsError("Too many orders for this seat.")
  }
}

/** Returns the lines with the prices from menu.json; the application sends no prices. */
function readItems(items) {
  const menu = {}
  for (const section of require(`${__hooks}/menu.json`).sections) {
    for (const item of section.items) menu[item.name] = item.price
  }
  if (!Array.isArray(items) || !items.length || items.length > MAX_LINES) {
    throw new BadRequestError("Invalid items.")
  }
  return items.map((item) => {
    const name = item && item.name
    const quantity = item && item.quantity
    if (typeof name !== "string" || !Object.keys(menu).includes(name)) {
      throw new BadRequestError("Unknown product.")
    }
    if (!Number.isInteger(quantity) || quantity < 1 || quantity > MAX_QUANTITY) {
      throw new BadRequestError("Invalid quantity.")
    }
    return { name, quantity, price: menu[name] }
  })
}

/** Adds up in cents, because sums of decimals such as 0.1 + 0.2 are not exact. */
function total(items) {
  const cents = items.reduce(
    (sum, item) => sum + Math.round(item.price * 100) * item.quantity, 0)
  return cents / 100
}

module.exports = {
  seatCode, readSeat, readItems, readKey, findByKey, checkSeatLimit, timeAgo, total,
}
