// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

/// <reference path="../pb_data/types.d.ts" />

// PocketBase runs each handler separately, so each one loads what it needs.

routerAdd("POST", "/api/cinema/orders", (e) => {
  const orders = require(`${__hooks}/orders.js`)
  const body = e.requestInfo().body
  const key = orders.readKey(body.key)
  const seat = orders.readSeat(body.seat)
  const items = orders.readItems(body.items)

  // The application repeats an order when it did not get the reply. Answer with the
  // order that is already there instead of saving it twice.
  const answerRepeat = (saved) => {
    if (saved.get("seat") !== seat) throw new BadRequestError("Invalid key.")
    return e.json(200, { id: saved.id, total: saved.get("total") })
  }
  const saved = orders.findByKey(key)
  if (saved) return answerRepeat(saved)
  orders.checkSeatLimit(seat)

  const record = new Record($app.findCollectionByNameOrId("orders"))
  record.set("key", key)
  record.set("seat", seat)
  record.set("items", items)
  record.set("total", orders.total(items))
  try {
    $app.save(record)
  } catch (error) {
    // Keys are unique, so of two copies at the same moment one fails to save
    const other = orders.findByKey(key)
    if (other) return answerRepeat(other)
    throw error
  }

  return e.json(201, { id: record.id, total: record.get("total") })
}, $apis.bodyLimit(20000))

// The menu the application shows. Edit menu.json to change it.
routerAdd("GET", "/api/cinema/menu", (e) => {
  return e.json(200, require(`${__hooks}/menu.json`))
})

// Every hour, delete orders older than ORDER_RETENTION_HOURS (24 by default)
cronAdd("deleteOldOrders", "0 * * * *", () => {
  // A value that is not a number must not stop orders being deleted
  const setting = parseFloat($os.getenv("ORDER_RETENTION_HOURS"))
  const hours = setting >= 0 ? setting : 24
  const limit = require(`${__hooks}/orders.js`).timeAgo(hours * 3600 * 1000)
  $app.db().delete("orders", $dbx.exp("created < {:limit}", { limit })).execute()
})

// pocketbase seat-codes A1 A2 ... prints the text to put on each seat
$app.rootCmd.addCommand(new Command({
  use: "seat-codes",
  run: (cmd, args) => {
    const orders = require(`${__hooks}/orders.js`)
    const secret = $os.getenv("SEAT_SECRET")
    if (!secret) throw new Error("Set SEAT_SECRET first.")
    for (const arg of args) {
      const seat = arg.toUpperCase()
      cmd.println(`${seat}-${orders.seatCode(seat, secret)}`)
    }
  },
}))
