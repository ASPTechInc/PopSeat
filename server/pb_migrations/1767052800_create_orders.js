// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

/// <reference path="../pb_data/types.d.ts" />

migrate((app) => {
  // Accounts for cinema staff. Only an administrator can create them.
  app.save(new Collection({
    type: 'auth',
    name: 'staff',
    listRule: null,
    viewRule: 'id = @request.auth.id',
    createRule: null,
    updateRule: null,
    deleteRule: null,
  }))

  // Only the hook in pb_hooks creates orders. Only staff can read them.
  const staffOnly = "@request.auth.collectionName = 'staff'"
  app.save(new Collection({
    type: 'base',
    name: 'orders',
    listRule: staffOnly,
    viewRule: staffOnly,
    createRule: null,
    updateRule: null,
    deleteRule: staffOnly,
    fields: [
      // Made by the application for each order. Hidden, as staff do not need it.
      { type: 'text', name: 'key', required: true, max: 32, hidden: true },
      { type: 'text', name: 'seat', required: true, max: 20 },
      { type: 'json', name: 'items', required: true, maxSize: 20000 },
      { type: 'number', name: 'total', required: true, min: 0 },
      { type: 'autodate', name: 'created', onCreate: true },
    ],
    indexes: [
      'CREATE INDEX idx_orders_created ON orders (created)',
      'CREATE UNIQUE INDEX idx_orders_key ON orders (key)',
    ],
  }))

  const settings = app.settings()
  settings.meta.appName = 'PopSeat orders'
  settings.rateLimits.enabled = true
  settings.rateLimits.rules = [
    // High, as a whole cinema can share one address. The hook limits each seat.
    { label: 'POST /api/cinema/orders', maxRequests: 120, duration: 60 },
    { label: '*:auth', maxRequests: 5, duration: 60 },
    { label: '/api/', maxRequests: 300, duration: 10 },
  ]
  app.save(settings)
}, (app) => {
  app.delete(app.findCollectionByNameOrId('orders'))
  app.delete(app.findCollectionByNameOrId('staff'))
})
