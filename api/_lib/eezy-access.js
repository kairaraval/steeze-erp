// Eezy access rules: which tables each role may ask about.
//
// Eezy always reads with the signed-in person's own Supabase session, so the
// database's row-level security still applies. On top of that, these rules
// mirror what each role can open in the app's sidebar, because some database
// rules are wider than the screens (for example every staff member can
// technically read sales orders, but only Sales / Finance see that screen).

// Each readable table: the area it belongs to and a one-line description for
// the AI. `own` = column that must equal the user's id when the role only gets
// its own rows for that table.
const TABLES = {
  // Sales
  leads:               { area: 'sales', about: 'Sales pipeline deals/projects. stage = pipeline stage, value = deal value (PHP), manager_id = sales owner (profiles.id), expected_close / forecast_close_date, delivery_date, stage_changed_at = last stage move.' },
  clients:             { area: 'sales', about: 'Client companies. manager_id = account owner.' },
  estimates:           { area: 'sales', about: 'Quotations sent to clients.' },
  sales_tickets:       { area: 'sales', about: 'Sales support tickets/tasks. status open/in_progress/blocked/done, assignee_id, due_date.' },
  client_orders:       { area: 'sales', about: 'Orders submitted by clients through the client portal.' },
  // Sales orders and invoicing
  sales_orders:        { area: 'orders', about: 'Sales Orders (SO). status open/partial/paid/cancelled, total, amount_paid, balance_due, expected_delivery, manager_id = sales owner.' },
  invoices:            { area: 'orders', about: 'Invoices to clients. total, balance_due, due_date, status.' },
  sales_order_payments:{ area: 'orders', about: 'Payments received against sales orders.' },
  // Production
  production_jobs:     { area: 'production', about: 'Main production jobs (one per sold order). status = current flow step, due_date, priority, sales_owner_id, quantity.' },
  sampling_jobs:       { area: 'production', about: 'Sample production jobs.' },
  graphic_design_jobs: { area: 'production', about: 'Graphic design jobs.' },
  printing_jobs:       { area: 'production', about: 'Printing (sublimation / DTF) jobs.' },
  embroidery_jobs:     { area: 'production', about: 'Embroidery jobs.' },
  knitting_jobs:       { area: 'production', about: 'Knitting jobs.' },
  sewing_jobs:         { area: 'production', about: 'In-house sewing jobs.' },
  packing_jobs:        { area: 'production', about: 'Packing jobs.' },
  qc_reports:          { area: 'production', about: 'Quality check reports. reject_count, status.' },
  // Purchasing
  purchase_requests:   { area: 'purchasing', about: 'Purchase Requests (PR). status, urgency, lines = requested items.' },
  purchase_orders:     { area: 'purchasing', about: 'Purchase Orders (PO) to suppliers. status draft/open(placed)/partial/received/cancelled, total, payment_status, expected_date.' },
  suppliers:           { area: 'purchasing', about: 'Suppliers.' },
  rfps:                { area: 'purchasing', about: 'Requests for Payment to suppliers. status, amount, due_date.' },
  // Sewing costs (what Steeze pays per garment). Only roles that see the
  // Subcon Sewing / In-House Sewing Payroll screens.
  subcons:             { area: 'sewing_costs', about: 'Sewing subcontractors. name, default_rate = their usual rate per garment (PHP), weekly_capacity, active.' },
  subcon_sends:        { area: 'sewing_costs', about: 'Batches sent out to a sewing subcon. garment (e.g. polo shirt), quantity_sent, rate_per_garment = price paid per piece (PHP), date_sent, subcon_id, client_name, status.' },
  subcon_payroll_items:{ area: 'sewing_costs', about: 'Lines of weekly subcon sewing payrolls: garment, garments_paid, rate_per_garment, line_total.' },
  inhouse_sew_ops:     { area: 'sewing_costs', about: 'In-house sewing operations set up per job: op_name (e.g. attach collar), rate = piece rate paid to the sewer for that operation (PHP), job_id / lead_id, garment_id (payroll_garments). The in-house sewing cost of one garment = sum of the rates of all its operations on that job.' },
  payroll_garments:    { area: 'sewing_costs', about: 'Garment types for in-house sewing pay, with operations = list of {name, price} piece rates. Sum of prices = standard in-house labour per garment.' },
  // Sales Resources library (size charts, designs, sizers, payment channels).
  sales_resources:     { area: 'resources', about: 'Sales → Resources library. category: size_charts, designs, sizers, payment_channels, pricelist. folder (size charts: TRADITIONAL, SUBLIMATION, INTERNAL (RM), BRAND), title, garment_type, file_type (image/... for photos). To show a photo, find the rows here and call show_images with their ids.', cols: ['id', 'category', 'title', 'folder', 'garment_type', 'file_name', 'file_type', 'notes', 'moq', 'unit_price', 'created_at', 'deleted_at'] },
  // Logistics (every role sees the logistics screens)
  logistics_deliveries:{ area: 'logistics', about: 'Daily delivery schedule. date, client_name, status, driver_id, delivered_at.' },
  trip_tickets:        { area: 'logistics', about: 'Driver trip tickets.' },
  delivery_receipts:   { area: 'logistics', about: 'Delivery Receipts (DR).' },
  // Budget requests (everyone can file one; most people see only their own)
  budget_requests:     { area: 'budgets', about: 'Budget Requests (BR). number BR-YYYY-MM-NNN, status pending/approved/rejected/spent, agm_approval, amount, date_needed, requested_by, liquidation fields.', own: 'requested_by' },
  // People directory (names + roles only, to turn ids into names)
  profiles:            { area: 'people', about: 'Staff directory: id, name, role. Use it to turn any *_id / *_by user id into a name.', cols: ['id', 'name', 'role', 'deleted_at'] },
};

const ALL = ['sales', 'orders', 'production', 'sewing_costs', 'purchasing', 'logistics', 'budgets', 'people'];
// Roles that open the Subcon Sewing / In-House Sewing Payroll screens.
const SEWING_COST_ROLES = ['production', 'production_supervisor', 'production_assistant', 'sewing_lead', 'purchasing_admin'];
const SALES_ROLES = ['manager', 'sales_representative', 'assistant'];
const FINANCE_ROLES = ['accounting', 'accounting_officer'];
const PURCHASING_ROLES = ['purchasing', 'purchasing_admin', 'purchasing_personnel'];

// Areas per role, and whether the role sees every budget request or only its own.
// Roles that see Sales → Resources in the sidebar.
const RESOURCE_ROLES = ['admin', 'agm', ...SALES_ROLES];

function accessFor(role) {
  role = role || '';
  const a = baseAccess(role);
  if (RESOURCE_ROLES.includes(role)) a.areas = [...a.areas, 'resources'];
  if (SEWING_COST_ROLES.includes(role) && !a.areas.includes('sewing_costs')) a.areas = [...a.areas, 'sewing_costs'];
  return a;
}
function baseAccess(role) {
  if (role === 'admin' || role === 'agm') return { areas: ALL, allBudgets: true };
  if (FINANCE_ROLES.includes(role)) return { areas: ALL, allBudgets: true };
  if (SALES_ROLES.includes(role)) return { areas: ['sales', 'orders', 'production', 'logistics', 'budgets', 'people'], allBudgets: false };
  if (PURCHASING_ROLES.includes(role)) return { areas: ['purchasing', 'production', 'logistics', 'budgets', 'people'], allBudgets: false };
  // Production floor, QC, packing, pattern, cutting, graphic, printing, inventory and process heads.
  if (/production|graphic|printing|sewing|knit|embro|pattern|cutting|qc|packing|inventory|sorting|pressing|_head$/.test(role)) {
    return { areas: ['production', 'logistics', 'budgets', 'people'], allBudgets: false };
  }
  // HR, logistics, video editor and any other role.
  return { areas: ['logistics', 'budgets', 'people'], allBudgets: false };
}

// The tables a role may read, with any "own rows only" filter.
function tablesFor(role) {
  const a = accessFor(role);
  const out = {};
  for (const [name, t] of Object.entries(TABLES)) {
    if (!a.areas.includes(t.area)) continue;
    out[name] = { ...t, ownOnly: !!(t.own && !(name === 'budget_requests' && a.allBudgets)) };
  }
  return out;
}

module.exports = { TABLES, accessFor, tablesFor };
