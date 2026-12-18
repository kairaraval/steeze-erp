-- Steeze OS: database structure baseline
-- Snapshot of the live Supabase database (project hibcadppdeeizlzlttjg), taken 2026-11-30.
-- Latest migration recorded in the live database: 20261129070316  chat_message_reactions
--
-- STRUCTURE ONLY. No data, no users, no secrets.
-- This file is a reference record. It is NOT a migration and is never run
-- automatically. Do not run it against the live database.
-- See database/README.md for what is (and is not) included.

set check_function_bodies = off;


-- ==========================================================================
-- Extensions (6)
-- ==========================================================================

create extension if not exists pg_net with schema extensions; -- version 0.20.3
create extension if not exists pg_stat_statements with schema extensions; -- version 1.11
create extension if not exists pgcrypto with schema extensions; -- version 1.3
create extension if not exists plpgsql with schema pg_catalog; -- version 1.0
create extension if not exists supabase_vault with schema vault; -- version 0.3.1
create extension if not exists "uuid-ossp" with schema extensions; -- version 1.1



-- ==========================================================================
-- Tables (205)
-- ==========================================================================

create table public._pr_unassigned_cleanup_backup (
  backup_at timestamp with time zone default now(),
  pr_id uuid,
  number text,
  status text,
  lines jsonb
);

create table public.admin_contacts (
  id uuid default gen_random_uuid() not null,
  category text default 'Other'::text not null,
  name text not null,
  company text,
  role_title text,
  phone text,
  alt_phone text,
  email text,
  address text,
  notes text,
  is_emergency boolean default false not null,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.admin_maintenance_log (
  id uuid default gen_random_uuid() not null,
  asset_label text,
  asset_id uuid,
  category text default 'Other'::text not null,
  service_date date,
  next_service_date date,
  vendor_name text,
  contact_id uuid,
  cost numeric,
  status text default 'done'::text,
  details text,
  attachments jsonb default '[]'::jsonb not null,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.admin_permits (
  id uuid default gen_random_uuid() not null,
  name text not null,
  permit_type text default 'Other'::text not null,
  authority text,
  permit_no text,
  issue_date date,
  expiry_date date,
  amount numeric,
  status text default 'active'::text,
  notes text,
  attachments jsonb default '[]'::jsonb not null,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.admin_requests (
  id uuid default gen_random_uuid() not null,
  number text,
  title text not null,
  category text default 'Other'::text not null,
  details text,
  requested_by uuid,
  requested_by_name text,
  priority text default 'normal'::text not null,
  status text default 'open'::text not null,
  due_date date,
  assigned_to uuid,
  attachments jsonb default '[]'::jsonb not null,
  done_at timestamp with time zone,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.annual_sales_manual (
  ym text not null,
  amount numeric default 0 not null,
  note text,
  updated_by uuid,
  updated_at timestamp with time zone default now()
);

create table public.ap_vouchers (
  id uuid default gen_random_uuid() not null,
  number text not null,
  rfp_id uuid,
  po_id uuid,
  supplier_name text,
  amount numeric default 0 not null,
  particulars text,
  payment_method text,
  payment_method_detail text,
  due_date date,
  bank_name text,
  bank_account_name text,
  bank_account_number text,
  finance_approved_by uuid,
  finance_approved_at timestamp with time zone,
  admin_approved_by uuid,
  admin_approved_at timestamp with time zone,
  status text default 'for_payment'::text,
  paid_at timestamp with time zone,
  voucher_id uuid,
  bank_transaction_id uuid,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  amount_paid numeric default 0,
  attachments jsonb default '[]'::jsonb,
  return_note text,
  returned_at timestamp with time zone
);

create table public.app_settings (
  key text not null,
  value jsonb default '{}'::jsonb not null,
  updated_at timestamp with time zone default now() not null,
  updated_by uuid
);

create table public.assets (
  id uuid default gen_random_uuid() not null,
  asset_code text,
  name text not null,
  category text,
  description text,
  serial_number text,
  assigned_to_id uuid,
  assigned_to_name text,
  department text,
  location text,
  purchase_date date,
  cost numeric default 0,
  salvage_value numeric default 0,
  useful_life_years numeric default 5,
  status text default 'in_use'::text,
  disposed_at date,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  attachments jsonb default '[]'::jsonb not null
);

create table public.attendance_filings (
  id uuid default gen_random_uuid() not null,
  employee_id uuid,
  kind text not null,
  filing_date date not null,
  reason text,
  status text default 'pending'::text not null,
  time_in time without time zone,
  time_out time without time zone,
  rest_day boolean default false,
  with_break boolean default true,
  coa_missing text,
  applied boolean default false,
  approved_by uuid,
  approved_at timestamp with time zone,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  ot_type text,
  ot_hours numeric,
  special_case boolean default false,
  offset_hours numeric,
  undertime_min numeric,
  leave_type text,
  end_date date,
  leave_paid boolean,
  appr1_by uuid,
  appr1_at timestamp with time zone,
  appr2_by uuid,
  appr2_at timestamp with time zone
);

create table public.attendance_punches (
  id uuid default gen_random_uuid() not null,
  employee_id uuid,
  enroll_id text,
  device_id uuid,
  punch_ts timestamp with time zone not null,
  direction text default 'unknown'::text,
  source text default 'device'::text,
  raw jsonb,
  created_at timestamp with time zone default now()
);

create table public.audit_reports (
  id uuid default gen_random_uuid() not null,
  period_label text not null,
  period_start date not null,
  period_end date not null,
  scope text default 'finance'::text not null,
  generated_at timestamp with time zone default now() not null,
  generated_by uuid,
  auto boolean default false not null,
  pass_count integer default 0 not null,
  fail_count integer default 0 not null,
  flag_count integer default 0 not null,
  summary text,
  checks jsonb default '[]'::jsonb not null,
  flags jsonb default '[]'::jsonb not null,
  metrics jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone
);

create table public.bank_accounts (
  id uuid default gen_random_uuid() not null,
  code text not null,
  name text not null,
  bank_name text not null,
  account_name text,
  account_number text,
  opening_balance numeric default 0,
  active boolean default true,
  "position" integer default 0,
  notes text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

create table public.bank_transactions (
  id uuid default gen_random_uuid() not null,
  bank_id uuid not null,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  direction text not null,
  amount numeric not null,
  description text,
  ref_type text,
  ref_id uuid,
  reference_number text,
  reconciled boolean default false,
  reconciled_at timestamp with time zone,
  reconciled_by uuid,
  created_by uuid,
  created_at timestamp with time zone default now(),
  bank_ref text,
  txn_type text
);

create table public.biometric_devices (
  id uuid default gen_random_uuid() not null,
  name text not null,
  serial text,
  device_key text not null,
  timezone text default 'Asia/Manila'::text,
  active boolean default true,
  last_seen_at timestamp with time zone,
  last_punch_at timestamp with time zone,
  note text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone
);

create table public.block_sizes (
  id uuid default gen_random_uuid() not null,
  name text not null,
  width_cm numeric,
  length_cm numeric,
  notes text,
  active boolean default true,
  created_at timestamp with time zone default now(),
  created_by uuid
);

create table public.budget_requests (
  id uuid default gen_random_uuid() not null,
  number text,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  department text,
  requested_by uuid,
  purpose text,
  amount numeric not null,
  date_needed date,
  status text default 'pending'::text,
  approved_by uuid,
  approved_at timestamp with time zone,
  notes text,
  attachment_url text,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  attachments jsonb default '[]'::jsonb,
  liquidation_lines jsonb default '[]'::jsonb,
  liquidation_receipts jsonb default '[]'::jsonb,
  amount_liquidated numeric,
  liquidated_at timestamp with time zone,
  liquidated_by uuid,
  liq_approval text,
  liq_agm_by uuid,
  liq_agm_at timestamp with time zone,
  liq_admin_by uuid,
  liq_admin_at timestamp with time zone,
  liq_note text,
  bank_name text,
  bank_account_name text,
  bank_account_number text,
  request_attachments jsonb default '[]'::jsonb not null,
  returns jsonb default '[]'::jsonb not null,
  agm_approval text,
  agm_by uuid,
  agm_at timestamp with time zone
);

create table public.calendar_events (
  id uuid default gen_random_uuid() not null,
  date date not null,
  title text not null,
  amount numeric default 0,
  direction text default 'out'::text,
  category text,
  notes text,
  status text default 'pinned'::text,
  created_by uuid,
  created_at timestamp with time zone default now()
);

create table public.cash_advance_activity (
  id uuid default gen_random_uuid() not null,
  cash_advance_id uuid,
  actor_id uuid,
  type text default 'comment'::text,
  text text,
  mentions uuid[] default '{}'::uuid[],
  read_by uuid[] default '{}'::uuid[],
  archived_by uuid[] default '{}'::uuid[],
  attachments jsonb default '[]'::jsonb,
  attachment jsonb,
  reactions jsonb default '{}'::jsonb,
  created_at timestamp with time zone default now() not null
);

create table public.cash_advances (
  id uuid default gen_random_uuid() not null,
  number text,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  custodian_id uuid,
  custodian_name text,
  purpose text,
  amount numeric not null,
  status text default 'open'::text,
  liquidated_at date,
  amount_liquidated numeric default 0,
  amount_returned numeric default 0,
  receipts jsonb default '[]'::jsonb,
  bank_id uuid,
  bank_transaction_id uuid,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  kind text default 'cash_advance'::text not null,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  carried_from uuid,
  carry_in numeric,
  replenished_in numeric,
  excess_returned_at timestamp with time zone,
  excess_return_method text,
  overexpense_reimbursed_at timestamp with time zone,
  overexpense_method text,
  supporting_docs jsonb default '[]'::jsonb,
  liq_approval text,
  liq_agm_by uuid,
  liq_agm_at timestamp with time zone,
  liq_admin_by uuid,
  liq_admin_at timestamp with time zone,
  liq_note text,
  source text,
  liq_prepared_by uuid,
  liq_prepared_at timestamp with time zone,
  liq_checked_by uuid,
  liq_checked_at timestamp with time zone,
  payout_bank_name text,
  payout_account_name text,
  payout_account_number text,
  returns jsonb default '[]'::jsonb not null,
  return_destination text,
  return_bank_id uuid
);

create table public.chart_accounts (
  id uuid default gen_random_uuid() not null,
  code text not null,
  name text not null,
  type text not null,
  active boolean default true,
  created_at timestamp with time zone default now()
);

create table public.chat_channel_members (
  channel_id uuid not null,
  profile_id uuid not null,
  added_by uuid,
  added_at timestamp with time zone default now()
);

create table public.chat_channels (
  id uuid default gen_random_uuid() not null,
  slug text,
  name text not null,
  description text,
  emoji text default '💬'::text,
  sort integer default 100,
  archived_at timestamp with time zone,
  created_by uuid,
  created_at timestamp with time zone default now(),
  visibility text default 'open'::text not null
);

create table public.chat_message_reactions (
  message_id uuid not null,
  profile_id uuid not null,
  emoji text not null,
  created_at timestamp with time zone default now()
);

create table public.chat_messages (
  id uuid default gen_random_uuid() not null,
  channel_id uuid not null,
  author_id uuid not null,
  text text,
  attachments jsonb default '[]'::jsonb,
  mentions jsonb default '[]'::jsonb,
  created_at timestamp with time zone default now(),
  edited_at timestamp with time zone,
  deleted_at timestamp with time zone,
  leads jsonb default '[]'::jsonb
);

create table public.chat_reads (
  channel_id uuid not null,
  profile_id uuid not null,
  last_read_at timestamp with time zone default now()
);

create table public.check_booklets (
  id uuid default gen_random_uuid() not null,
  bank_id uuid,
  booklet_no text,
  start_no bigint not null,
  end_no bigint not null,
  active boolean default true not null,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.checks (
  id uuid default gen_random_uuid() not null,
  bank_id uuid,
  booklet_id uuid,
  check_no bigint not null,
  status text default 'issued'::text not null,
  date_issued date,
  payee text,
  amount numeric,
  particulars text,
  date_cleared date,
  rfp_id uuid,
  voucher_id uuid,
  reference text,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  attachments jsonb default '[]'::jsonb not null
);

create table public.client_designs (
  id uuid default gen_random_uuid() not null,
  client_id uuid not null,
  name text,
  notes text,
  attachments jsonb default '[]'::jsonb not null,
  active boolean default true not null,
  created_by uuid,
  created_at timestamp with time zone default now() not null
);

create table public.client_orders (
  id uuid default gen_random_uuid() not null,
  number text,
  client_id uuid not null,
  submitted_by uuid,
  title text,
  status text default 'submitted'::text not null,
  items jsonb default '[]'::jsonb not null,
  notes text,
  attachments jsonb default '[]'::jsonb not null,
  lead_id uuid,
  reviewed_by uuid,
  reviewed_at timestamp with time zone,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  design_id uuid,
  delivery_date date
);

create table public.client_users (
  id uuid not null,
  client_id uuid not null,
  name text,
  email text,
  active boolean default true not null,
  created_by uuid,
  created_at timestamp with time zone default now() not null
);

create table public.clients (
  id uuid default gen_random_uuid() not null,
  company text not null,
  contact text default ''::text,
  email text default ''::text,
  phone text default ''::text,
  industry text default ''::text,
  address text default ''::text,
  manager_id uuid,
  tags text[] default '{}'::text[],
  notes text default ''::text,
  created_at timestamp with time zone default now() not null,
  contacts jsonb default '[]'::jsonb
);

create table public.commission_adjustments (
  id uuid default gen_random_uuid() not null,
  manager_id uuid not null,
  amount numeric not null,
  reason text,
  so_id uuid,
  status text default 'pending'::text not null,
  voucher_id uuid,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  paid_at timestamp with time zone,
  deleted_at timestamp with time zone
);

create table public.company_goals (
  id uuid default gen_random_uuid() not null,
  parent_id uuid,
  kind text default 'goal'::text not null,
  title text not null,
  description text,
  owner_name text,
  status text default 'on_track'::text,
  metric_type text default 'checklist'::text,
  target_value numeric,
  current_value numeric,
  unit text,
  auto_metric text,
  manual_pct numeric,
  milestones jsonb default '[]'::jsonb,
  due_date date,
  sort integer default 0,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  created_by uuid
);

create table public.cost_centers (
  id uuid default gen_random_uuid() not null,
  name text not null,
  active boolean default true,
  created_by uuid,
  created_at timestamp with time zone default now(),
  code text
);

create table public.costings (
  id uuid default gen_random_uuid() not null,
  name text,
  item text,
  quantity integer,
  target_margin numeric,
  unit_cost numeric,
  srp numeric,
  components jsonb,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  overhead_pct numeric default 0,
  reject_pct numeric default 0
);

create table public.cutting_people (
  id uuid default gen_random_uuid() not null,
  name text not null,
  contact_name text,
  phone text,
  address text,
  default_rate numeric,
  active boolean default true,
  notes text,
  bank_name text,
  bank_account_name text,
  bank_account_number text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.cutting_worklist (
  id uuid default gen_random_uuid() not null,
  source_type text default 'manual'::text not null,
  source_job_id uuid,
  lead_id uuid,
  item text,
  client_name text,
  title text,
  status text default 'open'::text not null,
  start_date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  done_at timestamp with time zone,
  notes text,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null,
  pattern_number text,
  size_consumption jsonb default '[]'::jsonb not null,
  total_consumption numeric,
  fabrics jsonb,
  "position" integer,
  start_at timestamp with time zone,
  end_at timestamp with time zone,
  work_ms bigint default 0,
  run_since timestamp with time zone,
  cut_qty numeric default 0 not null,
  assigned_to text
);

create table public.daily_checkins (
  id uuid default gen_random_uuid() not null,
  department text not null,
  checkin_date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  status text default 'green'::text not null,
  output text,
  blockers text,
  plan text,
  submitted_by uuid,
  submitted_by_name text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

create table public.delivery_receipts (
  id uuid default gen_random_uuid() not null,
  number text not null,
  date date default CURRENT_DATE not null,
  kind text default 'production'::text,
  client_id uuid,
  sales_order_id uuid,
  production_job_id uuid,
  sampling_job_id uuid,
  prepared_by uuid,
  released_by_name text,
  released_at timestamp with time zone,
  received_by_name text,
  received_at date,
  vehicle text,
  notes text,
  status text default 'draft'::text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  signed_at timestamp with time zone,
  po_number text
);

create table public.departments (
  id uuid default gen_random_uuid() not null,
  name text not null,
  description text default ''::text,
  created_at timestamp with time zone default now() not null
);

create table public.dept_job_activity (
  id uuid default gen_random_uuid() not null,
  job_id uuid not null,
  job_type text not null,
  actor_id uuid,
  type text default 'comment'::text not null,
  text text default ''::text,
  mentions uuid[] default '{}'::uuid[],
  attachment jsonb,
  read_by uuid[] default '{}'::uuid[],
  created_at timestamp with time zone default now() not null,
  attachments jsonb default '[]'::jsonb,
  archived_by uuid[] default '{}'::uuid[],
  reactions jsonb default '{}'::jsonb
);

create table public.design_resource_boards (
  id uuid default gen_random_uuid() not null,
  name text not null,
  color text,
  "position" integer default 0,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.design_resources (
  id uuid default gen_random_uuid() not null,
  board_id uuid,
  title text,
  url text,
  file_path text,
  file_name text,
  file_type text,
  notes text,
  "position" integer default 0,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.device_builds (
  profile_id uuid not null,
  build text,
  build_label text,
  user_agent text,
  seen_at timestamp with time zone default now()
);

create table public.dr_items (
  id uuid default gen_random_uuid() not null,
  dr_id uuid,
  description text,
  style text,
  size text,
  color text,
  quantity numeric default 0,
  uom text default 'pcs'::text,
  "position" integer default 0,
  created_at timestamp with time zone default now()
);

create table public.dtr_days (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  work_date date not null,
  cutoff_key text,
  time_in timestamp with time zone,
  time_out timestamp with time zone,
  hours_worked numeric default 0,
  late_min integer default 0,
  undertime_min integer default 0,
  ot_hours numeric default 0,
  nd_hours numeric default 0,
  status text default 'present'::text,
  leave_paid boolean,
  holiday_type text,
  approved boolean default false,
  approved_by uuid,
  approved_at timestamp with time zone,
  notes text,
  source text default 'computed'::text,
  edited_by uuid,
  updated_at timestamp with time zone default now(),
  created_at timestamp with time zone default now(),
  half_day boolean default false
);

create table public.embroidery_jobs (
  id uuid default gen_random_uuid() not null,
  number text,
  source_job_id uuid,
  lead_id uuid,
  client_name text default ''::text,
  item text default ''::text,
  items jsonb default '[]'::jsonb,
  quantity numeric default 0,
  graphic_type text default ''::text,
  image text,
  attachments jsonb default '[]'::jsonb,
  status text default 'to do'::text not null,
  due_date date,
  notes text default ''::text,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  source text default 'graphic'::text,
  start_at timestamp with time zone,
  end_at timestamp with time zone,
  work_ms bigint default 0,
  run_since timestamp with time zone
);

create table public.employee_documents (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  doc_type text,
  name text not null,
  url text not null,
  notes text,
  uploaded_by uuid,
  uploaded_at timestamp with time zone default now()
);

create table public.employee_loan_installments (
  id uuid default gen_random_uuid() not null,
  loan_id uuid not null,
  seq integer not null,
  due_date date not null,
  amount numeric default 0 not null,
  paid boolean default false not null,
  paid_date date,
  created_at timestamp with time zone default now() not null
);

create table public.employee_loan_payments (
  id uuid default gen_random_uuid() not null,
  loan_id uuid not null,
  date date not null,
  amount numeric not null,
  method text,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now() not null
);

create table public.employee_loans (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  principal numeric not null,
  rate_pct numeric default 3 not null,
  date_granted date not null,
  term_months integer,
  purpose text,
  notes text,
  status text default 'active'::text not null,
  settled_at date,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  repayment_frequency text default 'weekly'::text not null,
  approved_by uuid,
  approved_at timestamp with time zone,
  processed_by uuid,
  processed_at timestamp with time zone,
  rejected_reason text,
  disbursement_voucher_id uuid,
  disbursed_at timestamp with time zone,
  amount_paid numeric default 0
);

create table public.employee_memos (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  type text not null,
  subject text,
  description text,
  resolution text,
  issued_by uuid,
  attachments jsonb default '[]'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.employee_notes (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  category text default 'note'::text,
  title text not null,
  description text,
  created_by uuid,
  created_at timestamp with time zone default now()
);

create table public.employees (
  id uuid default gen_random_uuid() not null,
  employee_number text,
  first_name text not null,
  middle_name text,
  last_name text not null,
  nickname text,
  gender text,
  civil_status text,
  date_of_birth date,
  photo_url text,
  phone text,
  personal_email text,
  work_email text,
  address text,
  emergency_contact_name text,
  emergency_contact_relationship text,
  emergency_contact_phone text,
  "position" text,
  department text,
  hire_date date,
  status text default 'probationary'::text,
  regularization_date date,
  resignation_date date,
  manager_id uuid,
  sss text,
  philhealth text,
  pagibig text,
  tin text,
  bank_name text,
  bank_account_name text,
  bank_account_number text,
  basic_salary numeric,
  allowances numeric default 0,
  salary_notes text,
  sprout_employee_id text,
  sprout_url text,
  profile_id uuid,
  notes text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  created_by uuid,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  old_rate numeric,
  current_rate numeric,
  first_day date,
  benefit_holiday text,
  leave_credits text,
  hmo text,
  asset_1 text,
  asset_2 text,
  asset_3 text,
  rank text,
  is_active boolean default true not null,
  schedule_id uuid,
  pay_cycle text,
  pay_basis text,
  biometric_enroll_id text,
  pay_classification text default 'regular'::text,
  contribution_salary numeric,
  fixed_sss_ee numeric,
  fixed_philhealth_ee numeric,
  fixed_pagibig_ee numeric,
  approver_1_id uuid,
  approver_2_id uuid
);

create table public.estimates (
  id uuid default gen_random_uuid() not null,
  number text not null,
  lead_id uuid,
  client_id uuid,
  client_name text,
  title text,
  status text default 'draft'::text not null,
  items jsonb default '[]'::jsonb not null,
  subtotal numeric(14,2) default 0 not null,
  discount numeric(14,2) default 0 not null,
  discount_note text,
  vat_amount numeric(14,2) default 0 not null,
  total numeric(14,2) default 0 not null,
  payment_terms text,
  valid_until date,
  notes text,
  prepared_by uuid,
  sales_order_id uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  purpose text default 'production'::text not null,
  vat_inclusive boolean default false,
  terms jsonb
);

create table public.eval_reviews (
  id uuid default gen_random_uuid() not null,
  template_id uuid,
  template_name text,
  employee_id uuid,
  "position" text,
  reviewer_id uuid,
  start_date date,
  evaluation_date date,
  review_period text,
  employment_status text,
  immediate_supervisor text,
  two_raters boolean default true,
  answers jsonb default '{}'::jsonb,
  grand_score numeric,
  kpi_score numeric,
  competency_score numeric,
  band_level text,
  band_result text,
  areas_improvement text,
  strong_points text,
  employee_review text,
  outcome jsonb default '{}'::jsonb,
  status text default 'draft'::text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  assigned_to uuid,
  assigned_at timestamp with time zone,
  assigned_by uuid,
  submitted_at timestamp with time zone,
  submitted_by uuid,
  reviewer_b_id uuid,
  areas_improvement_b text,
  strong_points_b text
);

create table public.eval_templates (
  id uuid default gen_random_uuid() not null,
  name text not null,
  "position" text,
  description text,
  structure jsonb default '{}'::jsonb,
  two_raters boolean default true,
  active boolean default true,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

create table public.expense_categories (
  id uuid default gen_random_uuid() not null,
  name text not null,
  created_by uuid,
  created_at timestamp with time zone default now()
);

create table public.expenses (
  id uuid default gen_random_uuid() not null,
  number text,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  category text,
  vendor text,
  description text,
  amount numeric not null,
  paid_via text,
  bank_id uuid,
  voucher_id uuid,
  receipt_url text,
  tax_deductible boolean default true,
  bank_transaction_id uuid,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  petty_cash_id uuid,
  approval_status text default 'approved'::text not null,
  submitted_by uuid,
  sup_approved_by uuid,
  sup_approved_at timestamp with time zone,
  admin_approved_by uuid,
  admin_approved_at timestamp with time zone,
  cost_center_id uuid,
  gl_account_code text,
  input_vat numeric default 0,
  pc_liquidated_at timestamp with time zone
);

create table public.fabric_specs (
  id uuid default gen_random_uuid() not null,
  name text not null,
  fabric_name text,
  fabric_item_id uuid,
  fabric_width_in numeric,
  marker_length_in numeric,
  pieces_in_marker integer default 1,
  wastage_pct numeric default 0,
  yards_per_kilo numeric,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.garment_mockups (
  id uuid default gen_random_uuid() not null,
  name text not null,
  garment_type text default ''::text,
  front_image text default ''::text,
  back_image text default ''::text,
  section_sub_label text default ''::text,
  annotations jsonb default '[]'::jsonb,
  created_by uuid,
  created_at timestamp with time zone default now() not null
);

create table public.gov_loan_installments (
  id uuid default gen_random_uuid() not null,
  gov_loan_id uuid not null,
  seq integer not null,
  due_date date,
  amount numeric default 0 not null,
  paid boolean default false not null,
  paid_date date,
  created_at timestamp with time zone default now()
);

create table public.gov_loans (
  id uuid default gen_random_uuid() not null,
  employee_id uuid,
  department text,
  agency text,
  loan_type text,
  reference_no text,
  date_granted date,
  loan_amount numeric default 0,
  monthly_amortization numeric default 0,
  num_months integer,
  deduction_start_date date,
  amount_paid numeric default 0,
  remarks text,
  document_url text,
  status text default 'active'::text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.graphic_design_jobs (
  id uuid default gen_random_uuid() not null,
  number text,
  source_lead_id uuid,
  lead_id uuid,
  client_name text default ''::text,
  item text default ''::text,
  items jsonb default '[]'::jsonb,
  quantity numeric default 0,
  graphic_type text default ''::text,
  image text,
  attachments jsonb default '[]'::jsonb,
  status text default 'to do'::text not null,
  due_date date,
  notes text default ''::text,
  created_at timestamp with time zone default now() not null,
  clickup_id text,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  cl_assignee text,
  cl_position numeric,
  cl_done boolean default false
);

create table public.hr_applicants (
  id uuid default gen_random_uuid() not null,
  job_id uuid,
  first_name text not null,
  last_name text not null,
  email text,
  phone text,
  current_position text,
  resume_url text,
  current_stage text default 'applied'::text,
  source text,
  expected_salary numeric,
  applied_date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date,
  notes text,
  interview_date date,
  rejection_reason text,
  hired_employee_id uuid,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

create table public.hr_cases (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  case_type text default 'other'::text not null,
  title text not null,
  description text,
  status text default 'active'::text not null,
  severity text,
  opened_date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  closed_date date,
  resolution text,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null,
  sanction_type text,
  remarks text,
  attachments jsonb default '[]'::jsonb not null,
  activity jsonb default '[]'::jsonb,
  review_status text,
  review_requested_at timestamp with time zone,
  client_name text
);

create table public.hr_checklist_templates (
  id uuid default gen_random_uuid() not null,
  name text not null,
  type text not null,
  description text,
  items jsonb default '[]'::jsonb,
  active boolean default true,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

create table public.hr_checklists (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  template_id uuid,
  type text not null,
  title text,
  status text default 'active'::text,
  started_at timestamp with time zone default now(),
  target_completion_date date,
  completed_at timestamp with time zone,
  items jsonb default '[]'::jsonb,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now()
);

create table public.hr_engagements (
  id uuid default gen_random_uuid() not null,
  title text not null,
  engagement_type text default 'event'::text not null,
  event_date date not null,
  end_date date,
  location text,
  description text,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null,
  status text default 'finalized'::text
);

create table public.hr_escalations (
  id uuid default gen_random_uuid() not null,
  subject text,
  item text,
  client_name text,
  lead_id uuid,
  reject_qty integer,
  process text,
  department text,
  person_employee_id uuid,
  reason text,
  details text,
  status text default 'open'::text,
  created_by uuid,
  created_at timestamp with time zone default now()
);

create table public.hr_job_postings (
  id uuid default gen_random_uuid() not null,
  title text not null,
  department text,
  description text,
  requirements text,
  employment_type text,
  positions_to_fill integer default 1,
  status text default 'open'::text,
  posted_date date,
  closed_date date,
  hiring_manager_id uuid,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

create table public.hr_leaves (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  leave_type text default 'vacation'::text not null,
  start_date date not null,
  end_date date not null,
  reason text,
  status text default 'approved'::text not null,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null,
  paid boolean default true,
  days numeric,
  approved_by uuid,
  approved_at timestamp with time zone,
  appr1_by uuid,
  appr1_at timestamp with time zone,
  appr2_by uuid,
  appr2_at timestamp with time zone
);

create table public.hr_memos (
  id uuid default gen_random_uuid() not null,
  title text not null,
  body text,
  category text default 'general'::text not null,
  pinned boolean default false not null,
  memo_date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  posted_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  status text default 'draft'::text not null,
  approved_by uuid,
  approved_at timestamp with time zone,
  audience_type text default 'all'::text not null,
  audience_detail text,
  attachments jsonb default '[]'::jsonb,
  return_note text
);

create table public.hr_movements (
  id uuid default gen_random_uuid() not null,
  employee_id uuid,
  movement_type text not null,
  effective_date date,
  previous_position text,
  new_position text,
  previous_department text,
  new_department text,
  previous_salary numeric,
  new_salary numeric,
  reason text,
  remarks text,
  status text default 'proposed'::text,
  approved_by uuid,
  approved_at timestamp with time zone,
  attachments jsonb default '[]'::jsonb,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  npa_details jsonb default '{}'::jsonb,
  date_prepared date
);

create table public.hr_requests (
  id uuid default gen_random_uuid() not null,
  employee_id uuid,
  kind text,
  subject text,
  details text,
  status text default 'pending'::text,
  resolution text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  approved_by uuid,
  approved_at timestamp with time zone,
  deleted_at timestamp with time zone
);

create table public.hr_review_criteria (
  id uuid default gen_random_uuid() not null,
  label text not null,
  scope_type text default 'all'::text not null,
  scope_value text,
  weight numeric default 1 not null,
  sort_order integer default 0 not null,
  active boolean default true not null,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null
);

create table public.hr_review_cycles (
  id uuid default gen_random_uuid() not null,
  name text not null,
  period_start date,
  period_end date,
  status text default 'active'::text,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now()
);

create table public.hr_reviews (
  id uuid default gen_random_uuid() not null,
  cycle_id uuid,
  employee_id uuid not null,
  reviewer_id uuid,
  review_date date,
  overall_rating integer,
  strengths text,
  improvements text,
  goals text,
  manager_notes text,
  employee_comments text,
  status text default 'draft'::text,
  pip boolean default false,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  scores jsonb default '[]'::jsonb,
  avg_score numeric
);

create table public.hr_trainings (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  title text not null,
  category text default 'training'::text,
  provider text,
  date_completed date,
  expiry_date date,
  certificate_url text,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now()
);

create table public.inbox_stars (
  id uuid default gen_random_uuid() not null,
  profile_id uuid not null,
  thread_key text not null,
  created_at timestamp with time zone default now()
);

create table public.inhouse_sew_batches (
  id uuid default gen_random_uuid() not null,
  number text,
  status text default 'signed'::text,
  rfp_id uuid,
  signed_by uuid,
  signed_at timestamp with time zone,
  prepared_sig text,
  total_pcs numeric,
  total_amount numeric,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  adjustments jsonb default '[]'::jsonb,
  processed_at timestamp with time zone,
  processed_by uuid,
  processed_method text,
  processed_note text
);

create table public.inhouse_sew_logs (
  id uuid default gen_random_uuid() not null,
  op_id uuid,
  job_id uuid,
  lead_id uuid,
  sewer_id uuid,
  sewer_name text,
  op_name text,
  rate numeric,
  pcs numeric,
  log_date date,
  note text,
  status text default 'staged'::text,
  batch_id uuid,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  overtime boolean default false
);

create table public.inhouse_sew_ops (
  id uuid default gen_random_uuid() not null,
  job_id uuid,
  lead_id uuid,
  source_job_id uuid,
  garment_id uuid,
  op_name text not null,
  rate numeric,
  sewers jsonb default '[]'::jsonb,
  target_qty numeric,
  "position" integer default 0,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.invoices (
  id uuid default gen_random_uuid() not null,
  number text not null,
  sales_order_id uuid,
  lead_id uuid,
  client_id uuid,
  client_name text,
  invoice_type text default 'full'::text not null,
  items jsonb default '[]'::jsonb not null,
  subtotal numeric(14,2) default 0 not null,
  discount numeric(14,2) default 0 not null,
  vat_amount numeric(14,2) default 0 not null,
  total numeric(14,2) default 0 not null,
  dp_percent numeric(6,2),
  amount_due numeric(14,2) default 0 not null,
  payments_received numeric(14,2) default 0 not null,
  balance_due numeric(14,2) default 0 not null,
  status text default 'draft'::text not null,
  issue_date date,
  due_date date,
  payment_terms text,
  notes text,
  qb_invoice_number text,
  qb_invoice_url text,
  prepared_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  vat_inclusive boolean default false,
  bir_billing boolean default false,
  bir_reference text,
  bir_date date,
  file_for_bir boolean default false
);

create table public.items (
  id uuid default gen_random_uuid() not null,
  sku text default ''::text,
  name text not null,
  category text default ''::text,
  brand text default ''::text,
  model text default ''::text,
  color text default ''::text,
  size text default ''::text,
  unit text default 'pc'::text,
  qty numeric default 0,
  cost numeric default 0,
  price numeric default 0,
  reorder numeric default 0,
  dept_id uuid,
  supplier_id uuid,
  location text default ''::text,
  notes text default ''::text,
  created_at timestamp with time zone default now() not null,
  bucket text default 'other'::text,
  image_path text,
  client_ids uuid[] default '{}'::uuid[]
);

create table public.je_templates (
  id uuid default gen_random_uuid() not null,
  name text not null,
  lines jsonb default '[]'::jsonb,
  memo text,
  bank_id uuid,
  created_by uuid,
  created_at timestamp with time zone default now()
);

create table public.journal_entries (
  id uuid default gen_random_uuid() not null,
  number text not null,
  date date not null,
  reference text,
  memo text,
  lines jsonb default '[]'::jsonb,
  total_debit numeric default 0,
  total_credit numeric default 0,
  status text default 'posted'::text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  bank_id uuid,
  cancelled_by uuid,
  cancelled_at timestamp with time zone,
  cancel_reason text,
  cost_center_id uuid,
  attachments jsonb default '[]'::jsonb
);

create table public.knitting_jobs (
  id uuid default gen_random_uuid() not null,
  number text,
  source_job_id uuid,
  lead_id uuid,
  client_name text default ''::text,
  item text default ''::text,
  items jsonb default '[]'::jsonb,
  quantity numeric default 0,
  graphic_type text default ''::text,
  image text,
  attachments jsonb default '[]'::jsonb,
  status text default 'to do'::text not null,
  due_date date,
  notes text default ''::text,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  source text default 'graphic'::text,
  start_at timestamp with time zone,
  end_at timestamp with time zone,
  work_ms bigint default 0,
  run_since timestamp with time zone
);

create table public.kpi_targets (
  kpi_key text not null,
  period text default 'month'::text not null,
  target numeric,
  updated_by uuid,
  updated_at timestamp with time zone default now()
);

create table public.lead_activity (
  id uuid default gen_random_uuid() not null,
  lead_id uuid not null,
  actor_id uuid,
  type text default 'comment'::text not null,
  text text default ''::text,
  mentions uuid[] default '{}'::uuid[],
  attachment jsonb,
  read_by uuid[] default '{}'::uuid[],
  created_at timestamp with time zone default now() not null,
  attachments jsonb default '[]'::jsonb,
  archived_by uuid[] default '{}'::uuid[],
  reactions jsonb default '{}'::jsonb
);

create table public.leads (
  id uuid default gen_random_uuid() not null,
  client_id uuid,
  title text not null,
  value numeric default 0,
  subtotal_amount numeric default 0,
  vat_amount numeric default 0,
  stage text default 'new'::text not null,
  expected_close date,
  delivery_date date,
  manager_id uuid,
  items jsonb default '[]'::jsonb,
  attachments jsonb default '[]'::jsonb,
  techpack jsonb,
  won_at date,
  created_at timestamp with time zone default now() not null,
  payment_status text default 'unpaid'::text,
  clickup_id text,
  po_number text default ''::text,
  techpack_number text default ''::text,
  lead_source text default ''::text,
  notes text default ''::text,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  sales_order_id uuid,
  stage_changed_at timestamp with time zone,
  payment_terms text,
  contact_person text,
  contact_phone text,
  delivery_address text,
  forecast_close_date date,
  lead_type text default 'sale'::text,
  expense_cost numeric,
  commission_base numeric,
  companion_kind text,
  companion_amount numeric,
  companion_label text,
  checklist jsonb default '[]'::jsonb not null,
  needs_bir_invoice boolean default false,
  client_withholds_cwt boolean default false,
  so_not_needed boolean default false,
  so_not_needed_reason text,
  so_not_needed_at timestamp with time zone
);

create table public.leave_balances (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  cycle_start date,
  cycle_end date,
  vl_entitled numeric default 10 not null,
  sl_entitled numeric default 5 not null,
  vl_remaining numeric default 10 not null,
  sl_remaining numeric default 5 not null,
  updated_at timestamp with time zone default now(),
  updated_by uuid,
  paternity_entitled numeric default 0,
  paternity_remaining numeric default 0,
  solo_parent_entitled numeric default 0,
  solo_parent_remaining numeric default 0,
  maternity_entitled numeric default 0,
  maternity_remaining numeric default 0
);

create table public.leave_cashouts (
  id uuid default gen_random_uuid() not null,
  employee_id uuid not null,
  cycle_start date,
  cycle_end date,
  vl_days numeric default 0 not null,
  sl_days numeric default 0 not null,
  rate numeric default 0 not null,
  amount numeric default 0 not null,
  status text default 'for_accounting'::text not null,
  note text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  processed_at timestamp with time zone,
  processed_by uuid,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  employee_name text,
  anniversary_date date,
  hr_signed_by uuid,
  hr_signed_at timestamp with time zone,
  rfp_id uuid
);

create table public.logistics_day_assignments (
  date date not null,
  driver_id uuid not null,
  vehicle text default ''::text not null
);

create table public.logistics_deliveries (
  id uuid default gen_random_uuid() not null,
  date date not null,
  driver_id uuid,
  client_name text default ''::text,
  item text default ''::text,
  address text default ''::text,
  contact text default ''::text,
  contact_phone text default ''::text,
  notes text default ''::text,
  status text default 'pending'::text not null,
  delivered_at timestamp with time zone,
  "position" integer default 0,
  prod_job_id uuid,
  lead_id uuid,
  created_at timestamp with time zone default now() not null,
  client_id uuid,
  source_type text,
  source_id uuid
);

create table public.logistics_drivers (
  id uuid default gen_random_uuid() not null,
  name text not null,
  phone text default ''::text,
  vehicle text default ''::text,
  active boolean default true not null,
  created_at timestamp with time zone default now() not null
);

create table public.marketing_campaigns (
  id uuid default gen_random_uuid() not null,
  name text not null,
  objective text,
  channels jsonb,
  status text default 'planning'::text,
  start_date date,
  end_date date,
  budget numeric,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.marketing_content (
  id uuid default gen_random_uuid() not null,
  campaign_id uuid,
  title text,
  channel text,
  status text default 'idea'::text,
  scheduled_date date,
  copy text,
  hashtags text,
  link text,
  assets jsonb,
  notes text,
  owner_id uuid,
  "position" integer default 0,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  reach numeric,
  engagement numeric,
  clicks numeric,
  attachments jsonb default '[]'::jsonb not null
);

create table public.marketing_content_activity (
  id uuid default gen_random_uuid() not null,
  content_id uuid,
  actor_id uuid,
  type text default 'comment'::text,
  text text,
  mentions uuid[] default '{}'::uuid[],
  attachment jsonb,
  attachments jsonb default '[]'::jsonb,
  reactions jsonb default '{}'::jsonb,
  read_by jsonb default '[]'::jsonb,
  created_at timestamp with time zone default now(),
  archived_by jsonb default '[]'::jsonb not null
);

create table public.marketing_metrics (
  id uuid default gen_random_uuid() not null,
  period date not null,
  channel text not null,
  audience_size numeric,
  reach numeric,
  engagement numeric,
  clicks numeric,
  posts numeric,
  spend numeric,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.marketing_resources (
  id uuid default gen_random_uuid() not null,
  title text not null,
  category text,
  description text,
  link text,
  attachments jsonb default '[]'::jsonb,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.materials_library (
  id uuid default gen_random_uuid() not null,
  kind text default 'fabric'::text not null,
  name text not null,
  material_type text,
  composition text,
  gsm numeric,
  width_in numeric,
  colors text,
  swatch_path text,
  yield_ypk numeric,
  typical_use text,
  supplier_id uuid,
  supplier_name text,
  unit text default 'kg'::text,
  unit_price numeric,
  moq numeric,
  lead_time_days integer,
  care text,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  swatches jsonb default '[]'::jsonb not null
);

create table public.month_end_close (
  id uuid default gen_random_uuid() not null,
  month text not null,
  items jsonb default '[]'::jsonb not null,
  status text default 'open'::text not null,
  prepared_by uuid,
  prepared_at timestamp with time zone,
  reviewed_by uuid,
  reviewed_at timestamp with time zone,
  approved_by uuid,
  approved_at timestamp with time zone,
  reopened_by uuid,
  reopened_at timestamp with time zone,
  reopen_reason text,
  notes text,
  updated_by uuid,
  updated_at timestamp with time zone default now(),
  created_at timestamp with time zone default now()
);

create table public.notifications (
  id uuid default gen_random_uuid() not null,
  recipient_id uuid not null,
  actor_id uuid,
  text text,
  link_view text,
  ref_type text,
  ref_id uuid,
  type text default 'system'::text,
  read_by uuid[] default '{}'::uuid[],
  archived_by uuid[] default '{}'::uuid[],
  created_at timestamp with time zone default now()
);

create table public.office_item_log (
  id uuid default gen_random_uuid() not null,
  item_id uuid,
  direction text default 'out'::text not null,
  qty numeric default 0 not null,
  person_name text,
  person_id uuid,
  date date default CURRENT_DATE not null,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now() not null
);

create table public.office_items (
  id uuid default gen_random_uuid() not null,
  name text not null,
  category text default 'Other'::text not null,
  unit text default 'pcs'::text,
  qty_on_hand numeric default 0 not null,
  reorder_level numeric default 0 not null,
  location text,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.other_collections (
  id uuid default gen_random_uuid() not null,
  number text,
  date date default CURRENT_DATE not null,
  collection_type text default 'other'::text not null,
  payor text,
  description text,
  amount numeric default 0 not null,
  income_account_code text default '501003'::text not null,
  status text default 'unpaid'::text not null,
  payments jsonb default '[]'::jsonb not null,
  attachments jsonb default '[]'::jsonb not null,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.packing_jobs (
  id uuid default gen_random_uuid() not null,
  number text,
  source_job_id uuid,
  lead_id uuid,
  client_name text,
  item text,
  items jsonb default '[]'::jsonb,
  quantity numeric default 0,
  attachments jsonb default '[]'::jsonb,
  status text default 'to do'::text,
  packers jsonb default '[]'::jsonb,
  polybags jsonb default '[]'::jsonb,
  delivery_date date,
  source text default 'production'::text,
  due_date date,
  notes text,
  created_at timestamp with time zone default now(),
  created_by uuid,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  start_at timestamp with time zone,
  end_at timestamp with time zone,
  work_ms bigint default 0,
  run_since timestamp with time zone
);

create table public.packing_replacements (
  id uuid default gen_random_uuid() not null,
  packing_job_id uuid,
  reason text,
  qty numeric default 0,
  created_at timestamp with time zone default now(),
  created_by uuid
);

create table public.pattern_app_roles (
  role text not null,
  added_at timestamp with time zone default now() not null
);

create table public.pattern_grade_tables (
  id uuid default gen_random_uuid() not null,
  style text not null,
  rules jsonb not null,
  updated_by uuid default auth.uid(),
  updated_at timestamp with time zone default now() not null
);

create table public.pattern_markers (
  id uuid default gen_random_uuid() not null,
  style text not null,
  name text default ''::text not null,
  settings jsonb not null,
  layout jsonb not null,
  length_mm numeric,
  efficiency numeric,
  garments integer,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null
);

create table public.pattern_pieces (
  id uuid default gen_random_uuid() not null,
  pattern_id uuid,
  style text default ''::text not null,
  name text default ''::text not null,
  size text default ''::text not null,
  qty integer default 1 not null,
  mirror_pair boolean default false not null,
  notes text default ''::text not null,
  geometry jsonb not null,
  photo_path text,
  width_mm numeric,
  height_mm numeric,
  area_mm2 numeric,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null,
  updated_by uuid default auth.uid(),
  updated_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone
);

create table public.pattern_tasks (
  id uuid default gen_random_uuid() not null,
  title text not null,
  item_type text,
  notes text,
  status text default 'todo'::text not null,
  due_date date,
  done_at timestamp with time zone,
  pattern_id uuid,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null
);

create table public.pattern_worklist (
  id uuid default gen_random_uuid() not null,
  source_type text default 'manual'::text not null,
  source_job_id uuid,
  lead_id uuid,
  item text,
  client_name text,
  title text,
  status text default 'open'::text not null,
  start_date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  done_at timestamp with time zone,
  notes text,
  pattern_id uuid,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null,
  "position" integer,
  start_at timestamp with time zone,
  end_at timestamp with time zone,
  work_ms bigint default 0,
  run_since timestamp with time zone
);

create table public.patterns (
  id uuid default gen_random_uuid() not null,
  pattern_code text,
  name text,
  item_type text,
  sizes jsonb default '[]'::jsonb not null,
  size_chart_id uuid,
  notes text,
  lead_id uuid,
  source_job_id uuid,
  source_type text,
  status text default 'active'::text not null,
  attachments jsonb default '[]'::jsonb not null,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  library text default 'production'::text not null,
  sizes_male jsonb default '[]'::jsonb not null,
  sizes_female jsonb default '[]'::jsonb not null
);

create table public.payment_channels (
  id uuid default gen_random_uuid() not null,
  label text,
  details text,
  "position" integer default 0 not null,
  active boolean default true not null,
  created_at timestamp with time zone default now() not null
);

create table public.payroll_config (
  key text not null,
  value jsonb default '{}'::jsonb not null,
  updated_by uuid,
  updated_at timestamp with time zone default now()
);

create table public.payroll_entries (
  id uuid default gen_random_uuid() not null,
  date date not null,
  client text default ''::text,
  sewer_id uuid,
  garment_id uuid,
  operation_id text not null,
  quantity numeric default 0 not null,
  note text default ''::text,
  status text default 'pending'::text not null,
  time_slot text default 'regular'::text not null,
  created_at timestamp with time zone default now() not null,
  payout_id uuid,
  paid_at timestamp with time zone
);

create table public.payroll_garments (
  id uuid default gen_random_uuid() not null,
  name text not null,
  operations jsonb default '[]'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

create table public.payroll_items (
  id uuid default gen_random_uuid() not null,
  run_id uuid not null,
  employee_id uuid not null,
  days_worked numeric default 0,
  days_in_period numeric default 0,
  daily_rate numeric default 0,
  basic_pay numeric default 0,
  ot_pay numeric default 0,
  holiday_pay numeric default 0,
  allowances numeric default 0,
  other_earnings numeric default 0,
  gross numeric default 0,
  late_ut_ded numeric default 0,
  sss_ee numeric default 0,
  philhealth_ee numeric default 0,
  pagibig_ee numeric default 0,
  tax numeric default 0,
  gov_loan_ded numeric default 0,
  company_loan_ded numeric default 0,
  other_ded numeric default 0,
  total_deductions numeric default 0,
  net_pay numeric default 0,
  adjustments jsonb default '[]'::jsonb,
  breakdown jsonb default '{}'::jsonb,
  notes text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

create table public.payroll_payouts (
  id uuid default gen_random_uuid() not null,
  kind text not null,
  number text,
  period_start date,
  period_end date,
  headcount integer,
  total_amount numeric,
  lines jsonb,
  expense_category text,
  bank_id uuid,
  expense_id uuid,
  bank_transaction_id uuid,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.payroll_runs (
  id uuid default gen_random_uuid() not null,
  number text,
  cycle text default 'semi_monthly'::text not null,
  period_start date not null,
  period_end date not null,
  cutoff_key text,
  pay_date date,
  status text default 'draft'::text not null,
  contrib_factor numeric default 0.5,
  note text,
  totals jsonb default '{}'::jsonb,
  prepared_by uuid,
  prepared_at timestamp with time zone,
  reviewed_by uuid,
  reviewed_at timestamp with time zone,
  approved_by uuid,
  approved_at timestamp with time zone,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  agm_approved_by uuid,
  agm_approved_at timestamp with time zone,
  bank_file_at timestamp with time zone,
  bank_file_by uuid,
  payslips_released_at timestamp with time zone,
  payslips_released_by uuid
);

create table public.payroll_settings (
  id integer default 1 not null,
  currency text default '₱'::text not null,
  ot_multiplier numeric default 1 not null
);

create table public.payroll_sewers (
  id uuid default gen_random_uuid() not null,
  name text not null,
  active boolean default true not null,
  created_at timestamp with time zone default now() not null
);

create table public.payroll_tax_tables (
  id uuid default gen_random_uuid() not null,
  kind text not null,
  frequency text,
  effective_date date default CURRENT_DATE not null,
  data jsonb default '{}'::jsonb not null,
  note text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone
);

create table public.pending_client_invites (
  email text not null,
  client_id uuid not null,
  name text,
  invited_by uuid,
  created_at timestamp with time zone default now() not null
);

create table public.pending_invites (
  email text not null,
  role text default 'manager'::text not null,
  invited_by uuid,
  note text default ''::text,
  created_at timestamp with time zone default now() not null
);

create table public.personal_notes (
  user_id uuid not null,
  content text,
  updated_at timestamp with time zone default now()
);

create table public.personal_tasks (
  id uuid default gen_random_uuid() not null,
  user_id uuid default auth.uid() not null,
  title text not null,
  notes text,
  bucket text default 'today'::text not null,
  priority text default 'normal'::text not null,
  due_date date,
  done boolean default false not null,
  done_at timestamp with time zone,
  "position" bigint default 0 not null,
  created_at timestamp with time zone default now() not null
);

create table public.petty_cash_replenishments (
  id uuid default gen_random_uuid() not null,
  petty_cash_id uuid,
  amount numeric default 0 not null,
  status text default 'pending_admin'::text not null,
  note text,
  requested_by uuid,
  requested_at timestamp with time zone default now(),
  approved_by uuid,
  approved_at timestamp with time zone,
  released_by uuid,
  released_at timestamp with time zone,
  bank_id uuid,
  created_at timestamp with time zone default now(),
  agm_approved_by uuid,
  agm_approved_at timestamp with time zone
);

create table public.ph_holidays (
  id uuid default gen_random_uuid() not null,
  holiday_date date not null,
  name text not null,
  type text default 'regular'::text not null,
  note text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone
);

create table public.pr_activity (
  id uuid default gen_random_uuid() not null,
  pr_id uuid,
  actor_id uuid,
  type text default 'system'::text,
  text text,
  mentions uuid[] default '{}'::uuid[],
  read_by uuid[] default '{}'::uuid[],
  archived_by uuid[] default '{}'::uuid[],
  created_at timestamp with time zone default now() not null,
  attachments jsonb default '[]'::jsonb,
  attachment jsonb,
  reactions jsonb default '{}'::jsonb
);

create table public.pricing_items (
  id uuid default gen_random_uuid() not null,
  kind text default 'base'::text not null,
  item text,
  variant text,
  unit text,
  p1 numeric,
  p2 numeric,
  p3 numeric,
  p4 numeric,
  notes text,
  "position" integer default 0,
  active boolean default true,
  updated_by uuid,
  updated_at timestamp with time zone default now(),
  created_at timestamp with time zone default now()
);

create table public.printing_jobs (
  id uuid default gen_random_uuid() not null,
  number text,
  source_job_id uuid,
  lead_id uuid,
  client_name text default ''::text,
  item text default ''::text,
  items jsonb default '[]'::jsonb,
  quantity numeric default 0,
  graphic_type text default ''::text,
  image text,
  attachments jsonb default '[]'::jsonb,
  status text default 'to do'::text not null,
  due_date date,
  notes text default ''::text,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  source text default 'graphic'::text,
  start_at timestamp with time zone,
  end_at timestamp with time zone,
  work_ms bigint default 0,
  run_since timestamp with time zone
);

create table public.process_output_logs (
  id uuid default gen_random_uuid() not null,
  process text,
  worklist_id uuid,
  lead_id uuid,
  item text,
  client_name text,
  log_date date,
  machine text,
  operators jsonb default '[]'::jsonb,
  qty_done numeric default 0,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  item_label text
);

create table public.process_worklist (
  id uuid default gen_random_uuid() not null,
  process text not null,
  source_type text default 'production'::text,
  source_job_id uuid,
  lead_id uuid,
  item text,
  client_name text,
  title text,
  status text default 'open'::text,
  "position" integer,
  notes text,
  start_date timestamp with time zone default now(),
  done_at timestamp with time zone,
  created_by uuid,
  created_at timestamp with time zone default now(),
  handled_by uuid[],
  qty_done integer,
  reject_count integer,
  reject_types text[],
  start_at timestamp with time zone,
  end_at timestamp with time zone,
  work_ms bigint default 0,
  run_since timestamp with time zone,
  target_qty numeric
);

create table public.production_jobs (
  id uuid default gen_random_uuid() not null,
  number text,
  lead_id uuid,
  client_id uuid,
  client_name text default ''::text,
  item text default ''::text,
  items jsonb default '[]'::jsonb,
  quantity numeric default 0,
  status text default 'materials to purchase'::text not null,
  due_date date,
  priority text default 'normal'::text,
  notes text default ''::text,
  created_at timestamp with time zone default now() not null,
  sales_owner_id uuid,
  clickup_id text,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  materials_complete_at timestamp with time zone,
  materials_complete_by uuid,
  stage_plan jsonb default '{}'::jsonb not null,
  status_schedule jsonb default '{}'::jsonb not null,
  plan_processes jsonb default '[]'::jsonb,
  deliveries jsonb default '[]'::jsonb,
  due_date_history jsonb default '[]'::jsonb not null,
  original_due_date date
);

create table public.production_plan_entries (
  id uuid default gen_random_uuid() not null,
  production_job_id uuid not null,
  date date default CURRENT_DATE not null,
  stage text not null,
  sewing_mode text,
  subcon_id uuid,
  quantity numeric default 0 not null,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  entry_type text default 'actual'::text not null,
  done boolean default false not null,
  done_at timestamp with time zone,
  deadline date,
  released_qty numeric,
  released_at date,
  received_qty numeric,
  received_at date,
  release_batches jsonb default '[]'::jsonb,
  receive_batches jsonb default '[]'::jsonb
);

create table public.production_reports (
  id uuid default gen_random_uuid() not null,
  period_label text,
  period_start date,
  period_end date,
  generated_at timestamp with time zone default now() not null,
  generated_by uuid,
  auto boolean default false not null,
  summary text,
  attention_count integer default 0,
  active_count integer default 0,
  metrics jsonb default '{}'::jsonb,
  sections jsonb default '{}'::jsonb,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone
);

create table public.profiles (
  id uuid not null,
  name text default ''::text not null,
  email text,
  role text default 'manager'::text not null,
  avatar_color text default 'bg-indigo-500'::text,
  created_at timestamp with time zone default now() not null,
  signature_data text,
  commission_rate numeric default 0,
  deleted_at timestamp with time zone,
  commission_model text default 'flat'::text,
  commission_quota numeric,
  commission_tiers jsonb,
  hide_approval_inbox boolean default false
);

create table public.purchase_orders (
  id uuid default gen_random_uuid() not null,
  number text,
  date date default CURRENT_DATE,
  supplier_id uuid,
  pr_id uuid,
  status text default 'open'::text not null,
  notes text default ''::text,
  total numeric default 0,
  lines jsonb default '[]'::jsonb,
  received_at date,
  created_at timestamp with time zone default now() not null,
  finalized_at timestamp with time zone,
  finalized_by uuid,
  payment_method text,
  payment_method_detail text,
  payment_terms text,
  vat_enabled boolean default false,
  withholding_tax_enabled boolean default false,
  withholding_tax_rate numeric default 2.0,
  payment_status text default 'unpaid'::text,
  paid_at timestamp with time zone,
  paid_by uuid,
  amount_paid numeric,
  rfp_id uuid,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  transfer_bank_name text,
  transfer_bank_account_name text,
  transfer_bank_account_number text,
  signed_at timestamp with time zone,
  expected_date date,
  attachments jsonb default '[]'::jsonb,
  expected_pay_date date,
  vat_inclusive boolean default false,
  discount_amount numeric default 0,
  input_vat_amount numeric,
  ewt_amount numeric
);

create table public.purchase_requests (
  id uuid default gen_random_uuid() not null,
  number text,
  date date default CURRENT_DATE,
  requested_by uuid,
  dept_id uuid,
  urgency text default 'normal'::text,
  status text default 'submitted'::text not null,
  justification text default ''::text,
  approver_note text default ''::text,
  linked_po_id uuid,
  linked_lead_id uuid,
  lines jsonb default '[]'::jsonb,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  signed_at timestamp with time zone,
  source text,
  linked_sample_id uuid,
  attachments jsonb default '[]'::jsonb not null,
  agm_approved_by uuid,
  agm_approved_at timestamp with time zone,
  agm_note text,
  office_approved_by uuid,
  office_approved_at timestamp with time zone,
  office_note text
);

create table public.purchasing_reports (
  id uuid default gen_random_uuid() not null,
  period_label text not null,
  period_start date not null,
  period_end date not null,
  generated_at timestamp with time zone default now() not null,
  generated_by uuid,
  auto boolean default false not null,
  summary text,
  pass_count integer default 0 not null,
  fail_count integer default 0 not null,
  flag_count integer default 0 not null,
  metrics jsonb default '{}'::jsonb not null,
  sections jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone
);

create table public.purchasing_resources (
  id uuid default gen_random_uuid() not null,
  category text not null,
  folder text,
  title text,
  supplier text,
  unit text,
  unit_price numeric,
  moq numeric,
  notes text,
  url text,
  file_path text,
  file_name text,
  file_type text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.qc_batches (
  id uuid default gen_random_uuid() not null,
  qc_report_id uuid,
  lead_id uuid,
  item text,
  item_label text,
  client_name text,
  source_batch_id uuid,
  sewer_type text,
  subcon_id uuid,
  sewer_name text,
  qty_checked numeric default 0,
  qty_passed numeric default 0,
  reject_count numeric default 0,
  minor_repairs numeric default 0,
  major_repairs numeric default 0,
  human_error_count numeric default 0,
  reject_types jsonb default '[]'::jsonb,
  findings text,
  checked_by jsonb default '[]'::jsonb,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  qc_handlers jsonb default '[]'::jsonb
);

create table public.qc_reports (
  id uuid default gen_random_uuid() not null,
  source_type text default 'production'::text not null,
  source_job_id uuid,
  lead_id uuid,
  item text,
  client_name text,
  status text default 'open'::text not null,
  qc_handlers uuid[] default '{}'::uuid[],
  comments text,
  sizing_notes text,
  reject_count integer,
  reject_reason text,
  sample_result text,
  recommendation text,
  "position" integer,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  done_at timestamp with time zone,
  done_by uuid,
  reject_types text[],
  minor_repairs integer,
  major_repairs integer,
  sewer_type text,
  subcon_id uuid,
  sewer_name text,
  human_error_count integer,
  start_at timestamp with time zone,
  end_at timestamp with time zone,
  work_ms bigint default 0,
  run_since timestamp with time zone
);

create table public.replacement_requests (
  id uuid default gen_random_uuid() not null,
  process text,
  worklist_id uuid,
  lead_id uuid,
  item text,
  client_name text,
  department text not null,
  parts text,
  qty integer,
  notes text,
  status text default 'open'::text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  done_at timestamp with time zone,
  lines jsonb default '[]'::jsonb,
  reasons text[],
  reason_other text,
  routed_by uuid,
  routed_at timestamp with time zone,
  requested_department text,
  project_qty integer
);

create table public.rfps (
  id uuid default gen_random_uuid() not null,
  number text not null,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  po_id uuid,
  supplier_id uuid,
  supplier_name text,
  amount numeric not null,
  particulars text,
  payment_method text,
  payment_method_detail text,
  payment_terms text,
  due_date date,
  status text default 'pending_finance'::text,
  requested_by uuid,
  requested_at timestamp with time zone default now(),
  finance_approved_by uuid,
  finance_approved_at timestamp with time zone,
  finance_notes text,
  admin_approved_by uuid,
  admin_approved_at timestamp with time zone,
  admin_notes text,
  rejected_by uuid,
  rejected_at timestamp with time zone,
  rejected_reason text,
  voucher_id uuid,
  paid_at timestamp with time zone,
  notes text,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  bank_name text,
  bank_account_name text,
  bank_account_number text,
  amount_paid numeric default 0,
  attachments jsonb default '[]'::jsonb,
  returned_by uuid,
  returned_at timestamp with time zone,
  return_note text,
  return_thread jsonb default '[]'::jsonb not null,
  bank_paid_at timestamp with time zone,
  bank_paid_by uuid,
  bank_cancelled_at timestamp with time zone,
  bank_cancelled_by uuid,
  bank_cancel_reason text,
  bank_paid_bank_id uuid,
  bank_paid_reference text,
  origin text,
  agm_approved_by uuid,
  agm_approved_at timestamp with time zone,
  agm_note text,
  closed_reason text,
  closed_ref text,
  closed_note text,
  closed_by uuid,
  closed_at timestamp with time zone,
  reimburse_owner boolean default false,
  reimbursed_at timestamp with time zone,
  input_vat_amount numeric default 0,
  ewt_amount numeric default 0,
  tax_is_services boolean default false
);

create table public.sales_commissions (
  id uuid default gen_random_uuid() not null,
  sales_order_id uuid not null,
  manager_id uuid not null,
  kind text not null,
  rate numeric not null,
  base_amount numeric not null,
  amount numeric not null,
  earned_at timestamp with time zone default now(),
  paid_at timestamp with time zone,
  voucher_id uuid,
  notes text,
  created_at timestamp with time zone default now()
);

create table public.sales_manager_monthly (
  id uuid default gen_random_uuid() not null,
  manager_id uuid not null,
  ym text not null,
  amount numeric default 0 not null,
  note text,
  updated_by uuid,
  updated_at timestamp with time zone default now() not null
);

create table public.sales_order_activity (
  id uuid default gen_random_uuid() not null,
  sales_order_id uuid not null,
  actor_id uuid,
  type text default 'comment'::text not null,
  text text,
  mentions uuid[] default '{}'::uuid[],
  read_by uuid[] default '{}'::uuid[],
  archived_by uuid[] default '{}'::uuid[],
  attachment jsonb,
  attachments jsonb default '[]'::jsonb,
  created_at timestamp with time zone default now(),
  reactions jsonb default '{}'::jsonb
);

create table public.sales_order_payments (
  id uuid default gen_random_uuid() not null,
  sales_order_id uuid not null,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  amount numeric not null,
  method text,
  bank_id uuid,
  reference text,
  notes text,
  bank_transaction_id uuid,
  received_by uuid,
  created_at timestamp with time zone default now(),
  status text default 'verified'::text,
  attachment_url text,
  attachment_path text,
  bank_charge_amount numeric default 0,
  verify_notes text,
  verified_by uuid,
  verified_at timestamp with time zone,
  voided_by uuid,
  voided_at timestamp with time zone,
  void_reason text,
  invoice_id uuid,
  attachments jsonb default '[]'::jsonb,
  is_cwt boolean default false
);

create table public.sales_orders (
  id uuid default gen_random_uuid() not null,
  number text not null,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  lead_id uuid,
  client_id uuid,
  client_name text,
  items jsonb default '[]'::jsonb,
  subtotal numeric default 0,
  discount numeric default 0,
  vatable_sales numeric default 0,
  vat_exempt_sales numeric default 0,
  zero_rated_sales numeric default 0,
  vat_amount numeric default 0,
  total numeric default 0,
  amount_paid numeric default 0,
  balance_due numeric default 0,
  status text default 'open'::text,
  payment_terms text,
  expected_delivery date,
  delivered_at date,
  delivery_address text,
  qb_estimate_number text,
  qb_estimate_url text,
  qb_invoice_number text,
  qb_invoice_url text,
  qb_dr_number text,
  qb_dr_url text,
  decoration_notes text,
  packing_notes text,
  techpack_number text,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  kind text default 'production'::text not null,
  manager_id uuid,
  commission_base numeric,
  voided_at timestamp with time zone,
  voided_by uuid,
  void_reason text,
  needs_bir_invoice boolean default false,
  client_withholds_cwt boolean default false,
  created_via text,
  so_reviewed_at timestamp with time zone
);

create table public.sales_reports (
  id uuid default gen_random_uuid() not null,
  period_label text not null,
  period_start date not null,
  period_end date not null,
  generated_at timestamp with time zone default now() not null,
  generated_by uuid,
  auto boolean default false not null,
  summary text,
  metrics jsonb default '{}'::jsonb not null,
  sections jsonb default '{}'::jsonb not null,
  alert_count integer default 0 not null,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone
);

create table public.sales_resources (
  id uuid default gen_random_uuid() not null,
  category text not null,
  title text,
  url text,
  file_path text,
  file_name text,
  file_type text,
  notes text,
  "position" integer default 0,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  folder text,
  garment_type text,
  moq integer,
  unit_price numeric
);

create table public.sales_targets (
  id uuid default gen_random_uuid() not null,
  profile_id uuid not null,
  ym text not null,
  amount numeric default 0 not null,
  updated_by uuid,
  updated_at timestamp with time zone default now() not null
);

create table public.sales_tickets (
  id uuid default gen_random_uuid() not null,
  number text,
  title text not null,
  task_type text default 'other'::text not null,
  lead_id uuid,
  client_id uuid,
  requested_by uuid,
  priority text default 'normal'::text not null,
  due_date date,
  status text default 'open'::text not null,
  assignee_id uuid,
  claimed_at timestamp with time zone,
  done_at timestamp with time zone,
  notes text,
  auto_key text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  department text default 'sales'::text not null,
  board_job_id uuid,
  archived_at timestamp with time zone
);

create table public.sampling_jobs (
  id uuid default gen_random_uuid() not null,
  number text,
  lead_id uuid,
  client_id uuid,
  client_name text default ''::text,
  item text default ''::text,
  items jsonb default '[]'::jsonb,
  quantity numeric default 0,
  status text default 'endorsed'::text not null,
  due_date date,
  priority text default 'normal'::text,
  notes text default ''::text,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  plan_processes jsonb default '[]'::jsonb,
  stage_plan jsonb,
  status_schedule jsonb,
  deliveries jsonb default '[]'::jsonb,
  attachments jsonb default '[]'::jsonb
);

create table public.scanner_stations (
  id uuid default gen_random_uuid() not null,
  name text not null,
  calibration jsonb not null,
  updated_by uuid default auth.uid(),
  updated_at timestamp with time zone default now() not null
);

create table public.sewing_jobs (
  id uuid default gen_random_uuid() not null,
  number text,
  source_job_id uuid,
  lead_id uuid,
  client_name text,
  item text,
  items jsonb default '[]'::jsonb,
  quantity numeric default 0,
  attachments jsonb default '[]'::jsonb,
  status text default 'to do'::text,
  sewer_id uuid,
  sewer_name text,
  start_at timestamp with time zone,
  end_at timestamp with time zone,
  source text default 'production'::text,
  due_date date,
  notes text,
  created_at timestamp with time zone default now(),
  created_by uuid,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  sewers jsonb default '[]'::jsonb,
  work_ms bigint default 0,
  run_since timestamp with time zone,
  sew_items jsonb default '[]'::jsonb
);

create table public.sewing_replacements (
  id uuid default gen_random_uuid() not null,
  sewing_job_id uuid,
  sewer_id uuid,
  sewer_name text,
  reason text,
  qty numeric default 0,
  created_at timestamp with time zone default now(),
  created_by uuid
);

create table public.size_charts (
  id uuid default gen_random_uuid() not null,
  name text not null,
  garment_type text default ''::text,
  chart_image text default ''::text,
  title_heading text default ''::text,
  fabric_note text default ''::text,
  footer_note1 text default ''::text,
  footer_note2 text default ''::text,
  notes text default ''::text,
  created_by uuid,
  created_at timestamp with time zone default now() not null
);

create table public.sorting_batches (
  id uuid default gen_random_uuid() not null,
  process text,
  worklist_id uuid,
  lead_id uuid,
  item text,
  client_name text,
  batch_no integer,
  number text,
  destination_type text default 'subcon'::text,
  subcon_id uuid,
  subcon_name text,
  garment_qty numeric default 0,
  garment_sizes jsonb default '[]'::jsonb,
  trims jsonb default '[]'::jsonb,
  polybags numeric default 0,
  released_by jsonb default '[]'::jsonb,
  released_at date,
  expected_due_date date,
  notes text,
  status text default 'released'::text,
  returned_at date,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  item_label text
);

create table public.sourcing_checklist (
  id uuid default gen_random_uuid() not null,
  event text default 'INTERTEXTILE 2026'::text,
  item text,
  category text,
  qty text,
  target text,
  notes text,
  done boolean default false,
  done_at timestamp with time zone,
  "position" integer default 0,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  where_buy text,
  attachments jsonb default '[]'::jsonb
);

create table public.sourcing_itinerary (
  id uuid default gen_random_uuid() not null,
  event text default 'INTERTEXTILE 2026'::text,
  date date,
  start_time text,
  end_time text,
  title text,
  location text,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.sourcing_leads (
  id uuid default gen_random_uuid() not null,
  code text,
  event text default 'INTERTEXTILE 2026'::text,
  company text,
  hall_booth text,
  contact text,
  wechat_added boolean default false,
  category text,
  main_fabric text,
  composition text,
  gsm text,
  width text,
  price text,
  moq text,
  mcq text,
  lead_time text,
  stock_available boolean default false,
  custom_dye boolean default false,
  sample_requested boolean default false,
  rating integer,
  questions jsonb default '{}'::jsonb,
  notes text,
  attachments jsonb default '[]'::jsonb,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  type text default 'fabric'::text,
  specs jsonb default '{}'::jsonb,
  answers jsonb default '{}'::jsonb,
  "position" integer
);

create table public.stock_movements (
  id uuid default gen_random_uuid() not null,
  date date default CURRENT_DATE,
  item_id uuid,
  type text not null,
  qty numeric not null,
  reason text default ''::text,
  ref_type text default ''::text,
  ref_id uuid,
  actor_id uuid,
  created_at timestamp with time zone default now() not null
);

create table public.styles (
  id uuid default gen_random_uuid() not null,
  number text,
  name text not null,
  category text default ''::text,
  fabric text default ''::text,
  sell_price numeric default 0,
  decoration_cost numeric default 0,
  labor_cost numeric default 0,
  notes text default ''::text,
  techpack_lead_id uuid,
  bom_rows jsonb default '[]'::jsonb,
  created_at timestamp with time zone default now() not null
);

create table public.subcon_assignments (
  id uuid default gen_random_uuid() not null,
  lead_id uuid,
  subcon_id uuid,
  item_label text,
  target_return_date date,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  qty numeric,
  done boolean default false not null,
  done_at timestamp with time zone,
  done_by uuid,
  out_qty numeric,
  returns jsonb default '[]'::jsonb not null,
  released_date date
);

create table public.subcon_cut_payroll_batches (
  id uuid default gen_random_uuid() not null,
  number text,
  status text default 'signed'::text,
  rfp_id uuid,
  signed_by uuid,
  signed_at timestamp with time zone,
  prepared_sig text,
  total_pcs numeric,
  total_amount numeric,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.subcon_cut_payroll_queue (
  id uuid default gen_random_uuid() not null,
  subcon_id uuid,
  lead_id uuid,
  source_task_id uuid,
  item_label text,
  garment text,
  qty numeric,
  rate numeric,
  return_date date,
  status text default 'staged'::text,
  batch_id uuid,
  added_by uuid,
  created_at timestamp with time zone default now(),
  sent_at timestamp with time zone,
  sent_by uuid,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  client_name text
);

create table public.subcon_edit_log (
  id uuid default gen_random_uuid() not null,
  entity_type text not null,
  entity_id uuid,
  entity_number text,
  action text,
  changes jsonb default '[]'::jsonb,
  note text,
  actor_id uuid,
  actor_name text,
  created_at timestamp with time zone default now()
);

create table public.subcon_legacy_paid (
  id uuid default gen_random_uuid() not null,
  lead_id uuid,
  subcon_id uuid,
  qty numeric,
  note text,
  marked_by uuid,
  marked_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.subcon_payroll_batches (
  id uuid default gen_random_uuid() not null,
  number text,
  period_from date,
  period_to date,
  prepared_by uuid,
  prepared_at timestamp with time zone,
  signed_by uuid,
  signed_at timestamp with time zone,
  total_qty numeric default 0 not null,
  total_amount numeric default 0 not null,
  subcon_count integer default 0 not null,
  status text default 'signed'::text not null,
  rfp_id uuid,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.subcon_payroll_items (
  id uuid default gen_random_uuid() not null,
  payroll_id uuid,
  send_id uuid,
  garment text,
  garments_paid numeric default 0,
  rate_per_garment numeric default 0,
  line_total numeric default 0,
  "position" integer default 0
);

create table public.subcon_payroll_queue (
  id uuid default gen_random_uuid() not null,
  subcon_id uuid,
  lead_id uuid,
  item_label text,
  garment text,
  qty numeric default 0 not null,
  rate numeric,
  return_date date,
  status text default 'staged'::text not null,
  source text default 'subcon_sewing_floor'::text,
  source_assignment_id uuid,
  added_by uuid,
  created_at timestamp with time zone default now() not null,
  sent_at timestamp with time zone,
  sent_by uuid,
  sent_send_id uuid,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  batch_id uuid
);

create table public.subcon_payrolls (
  id uuid default gen_random_uuid() not null,
  number text not null,
  week_ending date not null,
  subcon_id uuid,
  total_garments numeric default 0,
  total_amount numeric default 0,
  status text default 'draft'::text,
  voucher_id uuid,
  paid_at timestamp with time zone,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  payout_id uuid,
  deduction numeric default 0,
  deduction_reason text,
  updated_by uuid,
  submitted_by uuid,
  submitted_at timestamp with time zone,
  approved_by uuid,
  approved_at timestamp with time zone,
  approval_note text
);

create table public.subcon_projects (
  id uuid default gen_random_uuid() not null,
  number text not null,
  name text not null,
  garment text,
  target_qty numeric default 0,
  client_id uuid,
  lead_id uuid,
  production_job_id uuid,
  notes text,
  status text default 'open'::text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  size_breakdown jsonb
);

create table public.subcon_returns (
  id uuid default gen_random_uuid() not null,
  send_id uuid,
  date_returned date default CURRENT_DATE not null,
  quantity_returned numeric default 0,
  variance_qty numeric default 0,
  variance_reason text,
  variance_notes text,
  received_by_name text,
  received_by_user uuid,
  notes text,
  created_at timestamp with time zone default now(),
  dr_number text
);

create table public.subcon_sends (
  id uuid default gen_random_uuid() not null,
  number text not null,
  date_sent date default CURRENT_DATE not null,
  subcon_id uuid,
  lead_id uuid,
  production_job_id uuid,
  client_name text,
  garment text not null,
  quantity_sent numeric default 0,
  rate_per_garment numeric default 0,
  expected_return_date date,
  notes text,
  status text default 'in_progress'::text,
  prepared_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  project_id uuid,
  size_breakdown jsonb,
  created_by uuid,
  updated_by uuid
);

create table public.subcon_tasks (
  id uuid default gen_random_uuid() not null,
  stage text not null,
  source_job_id uuid,
  lead_id uuid,
  subcon_id uuid,
  item text,
  client_name text,
  qty numeric default 0,
  qty_out numeric default 0,
  qty_returned numeric default 0,
  due_date date,
  done boolean default false,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  returns jsonb default '[]'::jsonb not null,
  item_label text
);

create table public.subcons (
  id uuid default gen_random_uuid() not null,
  name text not null,
  contact_name text,
  phone text,
  address text,
  default_rate numeric default 0,
  active boolean default true,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  bank_name text,
  bank_account_name text,
  bank_account_number text,
  weekly_capacity numeric,
  bank_changed_at timestamp with time zone,
  bank_changed_by uuid,
  bank_prev jsonb
);

create table public.subli_cut_assignments (
  id uuid default gen_random_uuid() not null,
  lead_id uuid,
  cutter_id uuid,
  item_label text,
  qty numeric,
  out_qty numeric,
  returns jsonb default '[]'::jsonb,
  target_return_date date,
  rate numeric,
  done boolean default false,
  done_at timestamp with time zone,
  done_by uuid,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.subli_cut_payroll_batches (
  id uuid default gen_random_uuid() not null,
  number text,
  status text default 'signed'::text,
  rfp_id uuid,
  signed_by uuid,
  signed_at timestamp with time zone,
  prepared_sig text,
  total_pcs numeric,
  total_amount numeric,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  verified_by uuid,
  verified_at timestamp with time zone,
  approved_by uuid,
  approved_at timestamp with time zone
);

create table public.subli_cut_payroll_queue (
  id uuid default gen_random_uuid() not null,
  cutter_id uuid,
  lead_id uuid,
  item_label text,
  garment text,
  qty numeric,
  rate numeric,
  return_date date,
  status text default 'staged'::text,
  batch_id uuid,
  source_assignment_id uuid,
  added_by uuid,
  created_at timestamp with time zone default now(),
  sent_at timestamp with time zone,
  sent_by uuid,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.supplier_returns (
  id uuid default gen_random_uuid() not null,
  number text,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  supplier_id uuid,
  supplier_name text,
  po_id uuid,
  lines jsonb default '[]'::jsonb not null,
  total numeric default 0 not null,
  settlement text default 'refund'::text not null,
  bank_id uuid,
  refund_received_at timestamp with time zone,
  gl_account_code text default '401050'::text,
  reason text,
  notes text,
  credit_used_at timestamp with time zone,
  credit_used_note text,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.suppliers (
  id uuid default gen_random_uuid() not null,
  company text not null,
  contact text default ''::text,
  email text default ''::text,
  phone text default ''::text,
  address text default ''::text,
  payment_terms text default ''::text,
  notes text default ''::text,
  created_at timestamp with time zone default now() not null,
  bank_name text default ''::text,
  bank_account_name text default ''::text,
  bank_account_number text default ''::text,
  default_payment_method text,
  default_payment_method_detail text,
  vat_enabled boolean default false,
  withholding_tax_enabled boolean default false,
  withholding_tax_rate numeric default 1.0,
  default_bank_id uuid,
  kind text default 'materials'::text not null
);

create table public.techpack_snapshots (
  id uuid default gen_random_uuid() not null,
  lead_id uuid,
  code text,
  label text,
  data jsonb,
  source text default 'manual'::text,
  saved_by uuid,
  saved_at timestamp with time zone default now()
);

create table public.toolbox_initiatives (
  id uuid default gen_random_uuid() not null,
  code text,
  title text not null,
  category text default 'General'::text not null,
  priority text default 'medium'::text not null,
  objective text,
  deliverables jsonb default '[]'::jsonb not null,
  status text default 'not_started'::text not null,
  assigned_to uuid,
  assigned_dept text,
  target_date date,
  updates jsonb default '[]'::jsonb not null,
  attachments jsonb default '[]'::jsonb not null,
  ceo_approved_by uuid,
  ceo_approved_at timestamp with time zone,
  sort_order numeric,
  created_by uuid,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.toolbox_meeting_activity (
  id uuid default gen_random_uuid() not null,
  meeting_id uuid,
  actor_id uuid,
  type text default 'comment'::text,
  text text,
  mentions jsonb default '[]'::jsonb,
  attachment jsonb,
  attachments jsonb default '[]'::jsonb,
  reactions jsonb default '{}'::jsonb,
  read_by jsonb default '[]'::jsonb,
  created_at timestamp with time zone default now()
);

create table public.toolbox_meetings (
  id uuid default gen_random_uuid() not null,
  number text,
  meeting_date date not null,
  department text,
  facilitator_id uuid,
  attendee_count integer,
  attendees text,
  topic text,
  minutes text,
  issues text,
  decisions text,
  action_items jsonb default '[]'::jsonb not null,
  attachments jsonb default '[]'::jsonb not null,
  status text default 'routine'::text not null,
  ceo_reviewed_by uuid,
  ceo_reviewed_at timestamp with time zone,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid
);

create table public.training_lessons (
  id uuid default gen_random_uuid() not null,
  module_id uuid,
  title text not null,
  body text,
  "position" integer default 0,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  content_type text default 'markdown'::text not null,
  html text,
  images jsonb default '{}'::jsonb not null
);

create table public.training_modules (
  id uuid default gen_random_uuid() not null,
  title text not null,
  description text,
  icon text default '🎓'::text,
  "position" integer default 0,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  track text
);

create table public.training_participants (
  user_id uuid not null,
  added_by uuid,
  created_at timestamp with time zone default now(),
  track text default '*'::text not null
);

create table public.training_progress (
  id uuid default gen_random_uuid() not null,
  lesson_id uuid,
  user_id uuid,
  completed_at timestamp with time zone default now()
);

create table public.transmittal_items (
  id uuid default gen_random_uuid() not null,
  transmittal_id uuid,
  description text,
  item_type text,
  quantity_sent numeric default 0,
  quantity_returned numeric default 0,
  returned_at date,
  written_off_qty numeric default 0,
  notes text,
  "position" integer default 0,
  created_at timestamp with time zone default now()
);

create table public.transmittals (
  id uuid default gen_random_uuid() not null,
  number text not null,
  date_sent date default CURRENT_DATE not null,
  client_id uuid,
  sales_order_id uuid,
  lead_id uuid,
  sampling_job_id uuid,
  purpose text,
  sent_by_name text,
  received_by_at_client text,
  expected_return_date date,
  notes text,
  status text default 'sent'::text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  signed_by uuid,
  signed_at timestamp with time zone,
  photos jsonb default '[]'::jsonb,
  sales_manager_id uuid,
  received_back_by_name text,
  last_received_back_at timestamp with time zone
);

create table public.trip_ticket_gas (
  id uuid default gen_random_uuid() not null,
  ticket_id uuid,
  liters numeric,
  amount numeric,
  odometer numeric,
  station text,
  filled_at timestamp with time zone default now(),
  created_at timestamp with time zone default now()
);

create table public.trip_ticket_stops (
  id uuid default gen_random_uuid() not null,
  ticket_id uuid,
  delivery_id uuid,
  label text,
  address text,
  arrived_at timestamp with time zone,
  lat double precision,
  lng double precision,
  gps_accuracy numeric,
  "position" integer default 0,
  created_at timestamp with time zone default now(),
  departed_at timestamp with time zone,
  completed_at timestamp with time zone
);

create table public.trip_tickets (
  id uuid default gen_random_uuid() not null,
  date date not null,
  driver_id uuid,
  vehicle_id uuid,
  start_odometer numeric,
  end_odometer numeric,
  status text default 'open'::text,
  notes text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  closed_at timestamp with time zone,
  breaks jsonb default '[]'::jsonb,
  ended_at timestamp with time zone
);

create table public.vehicles (
  id uuid default gen_random_uuid() not null,
  name text not null,
  type text,
  plate text,
  odometer numeric default 0,
  active boolean default true,
  created_at timestamp with time zone default now()
);

create table public.vouchers (
  id uuid default gen_random_uuid() not null,
  number text not null,
  type text not null,
  date date default ((now() AT TIME ZONE 'Asia/Manila'::text))::date not null,
  rfp_id uuid,
  po_id uuid,
  supplier_id uuid,
  payee text,
  amount numeric not null,
  particulars text,
  check_number text,
  check_date date,
  bank_id uuid,
  received_by text,
  bank_transaction_id uuid,
  prepared_by uuid,
  created_at timestamp with time zone default now(),
  released_at timestamp with time zone,
  void_at timestamp with time zone,
  void_reason text,
  notes text,
  expense_category text,
  approved_by uuid,
  approved_at timestamp with time zone,
  signed_at timestamp with time zone,
  deleted_at timestamp with time zone,
  deleted_by uuid,
  rfp_ids jsonb,
  approval_status text default 'approved'::text not null,
  submitted_by uuid,
  sup_approved_by uuid,
  sup_approved_at timestamp with time zone,
  admin_approved_by uuid,
  admin_approved_at timestamp with time zone,
  subcon_payroll_id uuid,
  document_only boolean default false,
  attachments jsonb default '[]'::jsonb,
  cost_center_id uuid,
  split_lines jsonb,
  gl_account_code text
);

create table public.work_schedules (
  id uuid default gen_random_uuid() not null,
  name text not null,
  time_in time without time zone,
  time_out time without time zone,
  break_minutes integer default 60,
  grace_minutes integer default 0,
  daily_hours numeric default 8,
  rest_days integer[] default '{0}'::integer[],
  note text,
  created_by uuid,
  created_at timestamp with time zone default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid,
  early_in_time time without time zone
);


-- ==========================================================================
-- Primary keys, unique and check constraints (244)
-- ==========================================================================

alter table only public.admin_contacts add constraint admin_contacts_pkey PRIMARY KEY (id);
alter table only public.admin_maintenance_log add constraint admin_maintenance_log_pkey PRIMARY KEY (id);
alter table only public.admin_permits add constraint admin_permits_pkey PRIMARY KEY (id);
alter table only public.admin_requests add constraint admin_requests_pkey PRIMARY KEY (id);
alter table only public.annual_sales_manual add constraint annual_sales_manual_pkey PRIMARY KEY (ym);
alter table only public.ap_vouchers add constraint ap_vouchers_pkey PRIMARY KEY (id);
alter table only public.app_settings add constraint app_settings_pkey PRIMARY KEY (key);
alter table only public.assets add constraint assets_pkey PRIMARY KEY (id);
alter table only public.attendance_filings add constraint attendance_filings_pkey PRIMARY KEY (id);
alter table only public.attendance_punches add constraint attendance_punches_pkey PRIMARY KEY (id);
alter table only public.audit_reports add constraint audit_reports_pkey PRIMARY KEY (id);
alter table only public.bank_accounts add constraint bank_accounts_pkey PRIMARY KEY (id);
alter table only public.bank_transactions add constraint bank_transactions_pkey PRIMARY KEY (id);
alter table only public.biometric_devices add constraint biometric_devices_pkey PRIMARY KEY (id);
alter table only public.block_sizes add constraint block_sizes_pkey PRIMARY KEY (id);
alter table only public.budget_requests add constraint budget_requests_pkey PRIMARY KEY (id);
alter table only public.calendar_events add constraint calendar_events_pkey PRIMARY KEY (id);
alter table only public.cash_advance_activity add constraint cash_advance_activity_pkey PRIMARY KEY (id);
alter table only public.cash_advances add constraint cash_advances_pkey PRIMARY KEY (id);
alter table only public.chart_accounts add constraint chart_accounts_pkey PRIMARY KEY (id);
alter table only public.chat_channel_members add constraint chat_channel_members_pkey PRIMARY KEY (channel_id, profile_id);
alter table only public.chat_channels add constraint chat_channels_pkey PRIMARY KEY (id);
alter table only public.chat_message_reactions add constraint chat_message_reactions_pkey PRIMARY KEY (message_id, profile_id, emoji);
alter table only public.chat_messages add constraint chat_messages_pkey PRIMARY KEY (id);
alter table only public.chat_reads add constraint chat_reads_pkey PRIMARY KEY (channel_id, profile_id);
alter table only public.check_booklets add constraint check_booklets_pkey PRIMARY KEY (id);
alter table only public.checks add constraint checks_pkey PRIMARY KEY (id);
alter table only public.client_designs add constraint client_designs_pkey PRIMARY KEY (id);
alter table only public.client_orders add constraint client_orders_pkey PRIMARY KEY (id);
alter table only public.client_users add constraint client_users_pkey PRIMARY KEY (id);
alter table only public.clients add constraint clients_pkey PRIMARY KEY (id);
alter table only public.commission_adjustments add constraint commission_adjustments_pkey PRIMARY KEY (id);
alter table only public.company_goals add constraint company_goals_pkey PRIMARY KEY (id);
alter table only public.cost_centers add constraint cost_centers_pkey PRIMARY KEY (id);
alter table only public.costings add constraint costings_pkey PRIMARY KEY (id);
alter table only public.cutting_people add constraint cutting_people_pkey PRIMARY KEY (id);
alter table only public.cutting_worklist add constraint cutting_worklist_pkey PRIMARY KEY (id);
alter table only public.daily_checkins add constraint daily_checkins_pkey PRIMARY KEY (id);
alter table only public.delivery_receipts add constraint delivery_receipts_pkey PRIMARY KEY (id);
alter table only public.departments add constraint departments_pkey PRIMARY KEY (id);
alter table only public.dept_job_activity add constraint dept_job_activity_pkey PRIMARY KEY (id);
alter table only public.design_resource_boards add constraint design_resource_boards_pkey PRIMARY KEY (id);
alter table only public.design_resources add constraint design_resources_pkey PRIMARY KEY (id);
alter table only public.device_builds add constraint device_builds_pkey PRIMARY KEY (profile_id);
alter table only public.dr_items add constraint dr_items_pkey PRIMARY KEY (id);
alter table only public.dtr_days add constraint dtr_days_pkey PRIMARY KEY (id);
alter table only public.embroidery_jobs add constraint embroidery_jobs_pkey PRIMARY KEY (id);
alter table only public.employee_documents add constraint employee_documents_pkey PRIMARY KEY (id);
alter table only public.employee_loan_installments add constraint employee_loan_installments_pkey PRIMARY KEY (id);
alter table only public.employee_loan_payments add constraint employee_loan_payments_pkey PRIMARY KEY (id);
alter table only public.employee_loans add constraint employee_loans_pkey PRIMARY KEY (id);
alter table only public.employee_memos add constraint employee_memos_pkey PRIMARY KEY (id);
alter table only public.employee_notes add constraint employee_notes_pkey PRIMARY KEY (id);
alter table only public.employees add constraint employees_pkey PRIMARY KEY (id);
alter table only public.estimates add constraint estimates_pkey PRIMARY KEY (id);
alter table only public.eval_reviews add constraint eval_reviews_pkey PRIMARY KEY (id);
alter table only public.eval_templates add constraint eval_templates_pkey PRIMARY KEY (id);
alter table only public.expense_categories add constraint expense_categories_pkey PRIMARY KEY (id);
alter table only public.expenses add constraint expenses_pkey PRIMARY KEY (id);
alter table only public.fabric_specs add constraint fabric_specs_pkey PRIMARY KEY (id);
alter table only public.garment_mockups add constraint garment_mockups_pkey PRIMARY KEY (id);
alter table only public.gov_loan_installments add constraint gov_loan_installments_pkey PRIMARY KEY (id);
alter table only public.gov_loans add constraint gov_loans_pkey PRIMARY KEY (id);
alter table only public.graphic_design_jobs add constraint graphic_design_jobs_pkey PRIMARY KEY (id);
alter table only public.hr_applicants add constraint hr_applicants_pkey PRIMARY KEY (id);
alter table only public.hr_cases add constraint hr_cases_pkey PRIMARY KEY (id);
alter table only public.hr_checklist_templates add constraint hr_checklist_templates_pkey PRIMARY KEY (id);
alter table only public.hr_checklists add constraint hr_checklists_pkey PRIMARY KEY (id);
alter table only public.hr_engagements add constraint hr_engagements_pkey PRIMARY KEY (id);
alter table only public.hr_escalations add constraint hr_escalations_pkey PRIMARY KEY (id);
alter table only public.hr_job_postings add constraint hr_job_postings_pkey PRIMARY KEY (id);
alter table only public.hr_leaves add constraint hr_leaves_pkey PRIMARY KEY (id);
alter table only public.hr_memos add constraint hr_memos_pkey PRIMARY KEY (id);
alter table only public.hr_movements add constraint hr_movements_pkey PRIMARY KEY (id);
alter table only public.hr_requests add constraint hr_requests_pkey PRIMARY KEY (id);
alter table only public.hr_review_criteria add constraint hr_review_criteria_pkey PRIMARY KEY (id);
alter table only public.hr_review_cycles add constraint hr_review_cycles_pkey PRIMARY KEY (id);
alter table only public.hr_reviews add constraint hr_reviews_pkey PRIMARY KEY (id);
alter table only public.hr_trainings add constraint hr_trainings_pkey PRIMARY KEY (id);
alter table only public.inbox_stars add constraint inbox_stars_pkey PRIMARY KEY (id);
alter table only public.inhouse_sew_batches add constraint inhouse_sew_batches_pkey PRIMARY KEY (id);
alter table only public.inhouse_sew_logs add constraint inhouse_sew_logs_pkey PRIMARY KEY (id);
alter table only public.inhouse_sew_ops add constraint inhouse_sew_ops_pkey PRIMARY KEY (id);
alter table only public.invoices add constraint invoices_pkey PRIMARY KEY (id);
alter table only public.items add constraint items_pkey PRIMARY KEY (id);
alter table only public.je_templates add constraint je_templates_pkey PRIMARY KEY (id);
alter table only public.journal_entries add constraint journal_entries_pkey PRIMARY KEY (id);
alter table only public.knitting_jobs add constraint knitting_jobs_pkey PRIMARY KEY (id);
alter table only public.kpi_targets add constraint kpi_targets_pkey PRIMARY KEY (kpi_key, period);
alter table only public.lead_activity add constraint lead_activity_pkey PRIMARY KEY (id);
alter table only public.leads add constraint leads_pkey PRIMARY KEY (id);
alter table only public.leave_balances add constraint leave_balances_pkey PRIMARY KEY (id);
alter table only public.leave_cashouts add constraint leave_cashouts_pkey PRIMARY KEY (id);
alter table only public.logistics_day_assignments add constraint logistics_day_assignments_pkey PRIMARY KEY (date, driver_id);
alter table only public.logistics_deliveries add constraint logistics_deliveries_pkey PRIMARY KEY (id);
alter table only public.logistics_drivers add constraint logistics_drivers_pkey PRIMARY KEY (id);
alter table only public.marketing_campaigns add constraint marketing_campaigns_pkey PRIMARY KEY (id);
alter table only public.marketing_content add constraint marketing_content_pkey PRIMARY KEY (id);
alter table only public.marketing_content_activity add constraint marketing_content_activity_pkey PRIMARY KEY (id);
alter table only public.marketing_metrics add constraint marketing_metrics_pkey PRIMARY KEY (id);
alter table only public.marketing_resources add constraint marketing_resources_pkey PRIMARY KEY (id);
alter table only public.materials_library add constraint materials_library_pkey PRIMARY KEY (id);
alter table only public.month_end_close add constraint month_end_close_pkey PRIMARY KEY (id);
alter table only public.notifications add constraint notifications_pkey PRIMARY KEY (id);
alter table only public.office_item_log add constraint office_item_log_pkey PRIMARY KEY (id);
alter table only public.office_items add constraint office_items_pkey PRIMARY KEY (id);
alter table only public.other_collections add constraint other_collections_pkey PRIMARY KEY (id);
alter table only public.packing_jobs add constraint packing_jobs_pkey PRIMARY KEY (id);
alter table only public.packing_replacements add constraint packing_replacements_pkey PRIMARY KEY (id);
alter table only public.pattern_app_roles add constraint pattern_app_roles_pkey PRIMARY KEY (role);
alter table only public.pattern_grade_tables add constraint pattern_grade_tables_pkey PRIMARY KEY (id);
alter table only public.pattern_markers add constraint pattern_markers_pkey PRIMARY KEY (id);
alter table only public.pattern_pieces add constraint pattern_pieces_pkey PRIMARY KEY (id);
alter table only public.pattern_tasks add constraint pattern_tasks_pkey PRIMARY KEY (id);
alter table only public.pattern_worklist add constraint pattern_worklist_pkey PRIMARY KEY (id);
alter table only public.patterns add constraint patterns_pkey PRIMARY KEY (id);
alter table only public.payment_channels add constraint payment_channels_pkey PRIMARY KEY (id);
alter table only public.payroll_config add constraint payroll_config_pkey PRIMARY KEY (key);
alter table only public.payroll_entries add constraint payroll_entries_pkey PRIMARY KEY (id);
alter table only public.payroll_garments add constraint payroll_garments_pkey PRIMARY KEY (id);
alter table only public.payroll_items add constraint payroll_items_pkey PRIMARY KEY (id);
alter table only public.payroll_payouts add constraint payroll_payouts_pkey PRIMARY KEY (id);
alter table only public.payroll_runs add constraint payroll_runs_pkey PRIMARY KEY (id);
alter table only public.payroll_settings add constraint payroll_settings_pkey PRIMARY KEY (id);
alter table only public.payroll_sewers add constraint payroll_sewers_pkey PRIMARY KEY (id);
alter table only public.payroll_tax_tables add constraint payroll_tax_tables_pkey PRIMARY KEY (id);
alter table only public.pending_client_invites add constraint pending_client_invites_pkey PRIMARY KEY (email);
alter table only public.pending_invites add constraint pending_invites_pkey PRIMARY KEY (email);
alter table only public.personal_notes add constraint personal_notes_pkey PRIMARY KEY (user_id);
alter table only public.personal_tasks add constraint personal_tasks_pkey PRIMARY KEY (id);
alter table only public.petty_cash_replenishments add constraint petty_cash_replenishments_pkey PRIMARY KEY (id);
alter table only public.ph_holidays add constraint ph_holidays_pkey PRIMARY KEY (id);
alter table only public.pr_activity add constraint pr_activity_pkey PRIMARY KEY (id);
alter table only public.pricing_items add constraint pricing_items_pkey PRIMARY KEY (id);
alter table only public.printing_jobs add constraint printing_jobs_pkey PRIMARY KEY (id);
alter table only public.process_output_logs add constraint process_output_logs_pkey PRIMARY KEY (id);
alter table only public.process_worklist add constraint process_worklist_pkey PRIMARY KEY (id);
alter table only public.production_jobs add constraint production_jobs_pkey PRIMARY KEY (id);
alter table only public.production_plan_entries add constraint production_plan_entries_pkey PRIMARY KEY (id);
alter table only public.production_reports add constraint production_reports_pkey PRIMARY KEY (id);
alter table only public.profiles add constraint profiles_pkey PRIMARY KEY (id);
alter table only public.purchase_orders add constraint purchase_orders_pkey PRIMARY KEY (id);
alter table only public.purchase_requests add constraint purchase_requests_pkey PRIMARY KEY (id);
alter table only public.purchasing_reports add constraint purchasing_reports_pkey PRIMARY KEY (id);
alter table only public.purchasing_resources add constraint purchasing_resources_pkey PRIMARY KEY (id);
alter table only public.qc_batches add constraint qc_batches_pkey PRIMARY KEY (id);
alter table only public.qc_reports add constraint qc_reports_pkey PRIMARY KEY (id);
alter table only public.replacement_requests add constraint replacement_requests_pkey PRIMARY KEY (id);
alter table only public.rfps add constraint rfps_pkey PRIMARY KEY (id);
alter table only public.sales_commissions add constraint sales_commissions_pkey PRIMARY KEY (id);
alter table only public.sales_manager_monthly add constraint sales_manager_monthly_pkey PRIMARY KEY (id);
alter table only public.sales_order_activity add constraint sales_order_activity_pkey PRIMARY KEY (id);
alter table only public.sales_order_payments add constraint sales_order_payments_pkey PRIMARY KEY (id);
alter table only public.sales_orders add constraint sales_orders_pkey PRIMARY KEY (id);
alter table only public.sales_reports add constraint sales_reports_pkey PRIMARY KEY (id);
alter table only public.sales_resources add constraint sales_resources_pkey PRIMARY KEY (id);
alter table only public.sales_targets add constraint sales_targets_pkey PRIMARY KEY (id);
alter table only public.sales_tickets add constraint sales_tickets_pkey PRIMARY KEY (id);
alter table only public.sampling_jobs add constraint sampling_jobs_pkey PRIMARY KEY (id);
alter table only public.scanner_stations add constraint scanner_stations_pkey PRIMARY KEY (id);
alter table only public.sewing_jobs add constraint sewing_jobs_pkey PRIMARY KEY (id);
alter table only public.sewing_replacements add constraint sewing_replacements_pkey PRIMARY KEY (id);
alter table only public.size_charts add constraint size_charts_pkey PRIMARY KEY (id);
alter table only public.sorting_batches add constraint sorting_batches_pkey PRIMARY KEY (id);
alter table only public.sourcing_checklist add constraint sourcing_checklist_pkey PRIMARY KEY (id);
alter table only public.sourcing_itinerary add constraint sourcing_itinerary_pkey PRIMARY KEY (id);
alter table only public.sourcing_leads add constraint sourcing_leads_pkey PRIMARY KEY (id);
alter table only public.stock_movements add constraint stock_movements_pkey PRIMARY KEY (id);
alter table only public.styles add constraint styles_pkey PRIMARY KEY (id);
alter table only public.subcon_assignments add constraint subcon_assignments_pkey PRIMARY KEY (id);
alter table only public.subcon_cut_payroll_batches add constraint subcon_cut_payroll_batches_pkey PRIMARY KEY (id);
alter table only public.subcon_cut_payroll_queue add constraint subcon_cut_payroll_queue_pkey PRIMARY KEY (id);
alter table only public.subcon_edit_log add constraint subcon_edit_log_pkey PRIMARY KEY (id);
alter table only public.subcon_legacy_paid add constraint subcon_legacy_paid_pkey PRIMARY KEY (id);
alter table only public.subcon_payroll_batches add constraint subcon_payroll_batches_pkey PRIMARY KEY (id);
alter table only public.subcon_payroll_items add constraint subcon_payroll_items_pkey PRIMARY KEY (id);
alter table only public.subcon_payroll_queue add constraint subcon_payroll_queue_pkey PRIMARY KEY (id);
alter table only public.subcon_payrolls add constraint subcon_payrolls_pkey PRIMARY KEY (id);
alter table only public.subcon_projects add constraint subcon_projects_pkey PRIMARY KEY (id);
alter table only public.subcon_returns add constraint subcon_returns_pkey PRIMARY KEY (id);
alter table only public.subcon_sends add constraint subcon_sends_pkey PRIMARY KEY (id);
alter table only public.subcon_tasks add constraint subcon_tasks_pkey PRIMARY KEY (id);
alter table only public.subcons add constraint subcons_pkey PRIMARY KEY (id);
alter table only public.subli_cut_assignments add constraint subli_cut_assignments_pkey PRIMARY KEY (id);
alter table only public.subli_cut_payroll_batches add constraint subli_cut_payroll_batches_pkey PRIMARY KEY (id);
alter table only public.subli_cut_payroll_queue add constraint subli_cut_payroll_queue_pkey PRIMARY KEY (id);
alter table only public.supplier_returns add constraint supplier_returns_pkey PRIMARY KEY (id);
alter table only public.suppliers add constraint suppliers_pkey PRIMARY KEY (id);
alter table only public.techpack_snapshots add constraint techpack_snapshots_pkey PRIMARY KEY (id);
alter table only public.toolbox_initiatives add constraint toolbox_initiatives_pkey PRIMARY KEY (id);
alter table only public.toolbox_meeting_activity add constraint toolbox_meeting_activity_pkey PRIMARY KEY (id);
alter table only public.toolbox_meetings add constraint toolbox_meetings_pkey PRIMARY KEY (id);
alter table only public.training_lessons add constraint training_lessons_pkey PRIMARY KEY (id);
alter table only public.training_modules add constraint training_modules_pkey PRIMARY KEY (id);
alter table only public.training_participants add constraint training_participants_pkey PRIMARY KEY (user_id, track);
alter table only public.training_progress add constraint training_progress_pkey PRIMARY KEY (id);
alter table only public.transmittal_items add constraint transmittal_items_pkey PRIMARY KEY (id);
alter table only public.transmittals add constraint transmittals_pkey PRIMARY KEY (id);
alter table only public.trip_ticket_gas add constraint trip_ticket_gas_pkey PRIMARY KEY (id);
alter table only public.trip_ticket_stops add constraint trip_ticket_stops_pkey PRIMARY KEY (id);
alter table only public.trip_tickets add constraint trip_tickets_pkey PRIMARY KEY (id);
alter table only public.vehicles add constraint vehicles_pkey PRIMARY KEY (id);
alter table only public.vouchers add constraint vouchers_pkey PRIMARY KEY (id);
alter table only public.work_schedules add constraint work_schedules_pkey PRIMARY KEY (id);
alter table only public.ap_vouchers add constraint ap_vouchers_number_key UNIQUE (number);
alter table only public.bank_accounts add constraint bank_accounts_code_key UNIQUE (code);
alter table only public.chart_accounts add constraint chart_accounts_code_key UNIQUE (code);
alter table only public.chat_channels add constraint chat_channels_slug_key UNIQUE (slug);
alter table only public.client_orders add constraint client_orders_number_key UNIQUE (number);
alter table only public.cost_centers add constraint cost_centers_name_key UNIQUE (name);
alter table only public.delivery_receipts add constraint delivery_receipts_number_key UNIQUE (number);
alter table only public.employees add constraint employees_employee_number_key UNIQUE (employee_number);
alter table only public.estimates add constraint estimates_number_key UNIQUE (number);
alter table only public.expense_categories add constraint expense_categories_name_key UNIQUE (name);
alter table only public.invoices add constraint invoices_number_key UNIQUE (number);
alter table only public.journal_entries add constraint journal_entries_number_key UNIQUE (number);
alter table only public.month_end_close add constraint month_end_close_month_key UNIQUE (month);
alter table only public.pattern_grade_tables add constraint pattern_grade_tables_style_key UNIQUE (style);
alter table only public.rfps add constraint rfps_number_key UNIQUE (number);
alter table only public.sales_manager_monthly add constraint sales_manager_monthly_manager_id_ym_key UNIQUE (manager_id, ym);
alter table only public.sales_orders add constraint sales_orders_number_key UNIQUE (number);
alter table only public.sales_targets add constraint sales_targets_profile_id_ym_key UNIQUE (profile_id, ym);
alter table only public.scanner_stations add constraint scanner_stations_name_key UNIQUE (name);
alter table only public.subcon_payrolls add constraint subcon_payrolls_number_key UNIQUE (number);
alter table only public.subcon_projects add constraint subcon_projects_number_key UNIQUE (number);
alter table only public.subcon_sends add constraint subcon_sends_number_key UNIQUE (number);
alter table only public.training_progress add constraint training_progress_lesson_id_user_id_key UNIQUE (lesson_id, user_id);
alter table only public.transmittals add constraint transmittals_number_key UNIQUE (number);
alter table only public.vouchers add constraint vouchers_number_key UNIQUE (number);
alter table only public.estimates add constraint estimates_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'sent'::text, 'approved'::text, 'rejected'::text])));
alter table only public.invoices add constraint invoices_invoice_type_check CHECK ((invoice_type = ANY (ARRAY['full'::text, 'downpayment'::text, 'balance'::text])));
alter table only public.invoices add constraint invoices_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'issued'::text, 'partially_paid'::text, 'paid'::text, 'cancelled'::text])));
alter table only public.logistics_deliveries add constraint logistics_deliveries_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'in_transit'::text, 'delivered'::text, 'failed'::text])));
alter table only public.pattern_pieces add constraint pattern_pieces_qty_check CHECK ((qty >= 1));
alter table only public.payroll_entries add constraint payroll_entries_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'done'::text])));
alter table only public.payroll_entries add constraint payroll_entries_time_slot_check CHECK ((time_slot = ANY (ARRAY['regular'::text, 'overtime'::text])));
alter table only public.payroll_payouts add constraint payroll_payouts_kind_check CHECK ((kind = ANY (ARRAY['sewing'::text, 'subcon'::text])));
alter table only public.payroll_settings add constraint payroll_settings_id_check CHECK ((id = 1));
alter table only public.production_plan_entries add constraint production_plan_entries_entry_type_check CHECK ((entry_type = ANY (ARRAY['plan'::text, 'actual'::text])));
alter table only public.production_plan_entries add constraint production_plan_entries_sewing_mode_check CHECK ((sewing_mode = ANY (ARRAY['inhouse'::text, 'subcon'::text])));
alter table only public.production_plan_entries add constraint production_plan_entries_stage_check CHECK ((stage = ANY (ARRAY['printing'::text, 'pressing'::text, 'sewing'::text])));
alter table only public.sales_commissions add constraint sales_commissions_kind_check CHECK ((kind = ANY (ARRAY['booking'::text, 'collection'::text])));
alter table only public.sales_order_payments add constraint sales_order_payments_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'verified'::text, 'voided'::text])));
alter table only public.sales_resources add constraint sales_resources_category_check CHECK ((category = ANY (ARRAY['pricelist'::text, 'size_charts'::text, 'sizers'::text, 'designs'::text, 'payment_channels'::text])));


-- ==========================================================================
-- Foreign keys (271)
-- ==========================================================================

alter table only public.ap_vouchers add constraint ap_vouchers_rfp_id_fkey FOREIGN KEY (rfp_id) REFERENCES rfps(id) ON DELETE SET NULL;
alter table only public.attendance_filings add constraint attendance_filings_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES profiles(id);
alter table only public.attendance_filings add constraint attendance_filings_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.attendance_filings add constraint attendance_filings_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id);
alter table only public.audit_reports add constraint audit_reports_generated_by_fkey FOREIGN KEY (generated_by) REFERENCES auth.users(id);
alter table only public.bank_transactions add constraint bank_transactions_bank_id_fkey FOREIGN KEY (bank_id) REFERENCES bank_accounts(id) ON DELETE RESTRICT;
alter table only public.bank_transactions add constraint bank_transactions_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.bank_transactions add constraint bank_transactions_reconciled_by_fkey FOREIGN KEY (reconciled_by) REFERENCES profiles(id);
alter table only public.block_sizes add constraint block_sizes_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.budget_requests add constraint budget_requests_agm_by_fkey FOREIGN KEY (agm_by) REFERENCES auth.users(id);
alter table only public.budget_requests add constraint budget_requests_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES profiles(id);
alter table only public.budget_requests add constraint budget_requests_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.budget_requests add constraint budget_requests_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES profiles(id);
alter table only public.calendar_events add constraint calendar_events_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.cash_advances add constraint cash_advances_bank_id_fkey FOREIGN KEY (bank_id) REFERENCES bank_accounts(id);
alter table only public.cash_advances add constraint cash_advances_bank_transaction_id_fkey FOREIGN KEY (bank_transaction_id) REFERENCES bank_transactions(id);
alter table only public.cash_advances add constraint cash_advances_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.cash_advances add constraint cash_advances_custodian_id_fkey FOREIGN KEY (custodian_id) REFERENCES profiles(id);
alter table only public.cash_advances add constraint cash_advances_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.cash_advances add constraint cash_advances_return_bank_id_fkey FOREIGN KEY (return_bank_id) REFERENCES bank_accounts(id);
alter table only public.chat_channel_members add constraint chat_channel_members_channel_id_fkey FOREIGN KEY (channel_id) REFERENCES chat_channels(id) ON DELETE CASCADE;
alter table only public.chat_message_reactions add constraint chat_message_reactions_message_id_fkey FOREIGN KEY (message_id) REFERENCES chat_messages(id) ON DELETE CASCADE;
alter table only public.chat_messages add constraint chat_messages_channel_id_fkey FOREIGN KEY (channel_id) REFERENCES chat_channels(id) ON DELETE CASCADE;
alter table only public.chat_reads add constraint chat_reads_channel_id_fkey FOREIGN KEY (channel_id) REFERENCES chat_channels(id) ON DELETE CASCADE;
alter table only public.check_booklets add constraint check_booklets_bank_id_fkey FOREIGN KEY (bank_id) REFERENCES bank_accounts(id);
alter table only public.checks add constraint checks_bank_id_fkey FOREIGN KEY (bank_id) REFERENCES bank_accounts(id);
alter table only public.checks add constraint checks_booklet_id_fkey FOREIGN KEY (booklet_id) REFERENCES check_booklets(id);
alter table only public.client_designs add constraint client_designs_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE;
alter table only public.client_orders add constraint client_orders_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE;
alter table only public.client_orders add constraint client_orders_design_id_fkey FOREIGN KEY (design_id) REFERENCES client_designs(id);
alter table only public.client_orders add constraint client_orders_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id);
alter table only public.client_orders add constraint client_orders_submitted_by_fkey FOREIGN KEY (submitted_by) REFERENCES auth.users(id);
alter table only public.client_users add constraint client_users_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE;
alter table only public.client_users add constraint client_users_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table only public.clients add constraint clients_manager_id_fkey FOREIGN KEY (manager_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.company_goals add constraint company_goals_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES company_goals(id) ON DELETE CASCADE;
alter table only public.daily_checkins add constraint daily_checkins_submitted_by_fkey FOREIGN KEY (submitted_by) REFERENCES profiles(id);
alter table only public.delivery_receipts add constraint delivery_receipts_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL;
alter table only public.delivery_receipts add constraint delivery_receipts_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.delivery_receipts add constraint delivery_receipts_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.delivery_receipts add constraint delivery_receipts_prepared_by_fkey FOREIGN KEY (prepared_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.delivery_receipts add constraint delivery_receipts_production_job_id_fkey FOREIGN KEY (production_job_id) REFERENCES production_jobs(id) ON DELETE SET NULL;
alter table only public.delivery_receipts add constraint delivery_receipts_sales_order_id_fkey FOREIGN KEY (sales_order_id) REFERENCES sales_orders(id) ON DELETE SET NULL;
alter table only public.delivery_receipts add constraint delivery_receipts_sampling_job_id_fkey FOREIGN KEY (sampling_job_id) REFERENCES sampling_jobs(id) ON DELETE SET NULL;
alter table only public.dept_job_activity add constraint dept_job_activity_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.design_resources add constraint design_resources_board_id_fkey FOREIGN KEY (board_id) REFERENCES design_resource_boards(id) ON DELETE SET NULL;
alter table only public.device_builds add constraint device_builds_profile_id_fkey FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE CASCADE;
alter table only public.dr_items add constraint dr_items_dr_id_fkey FOREIGN KEY (dr_id) REFERENCES delivery_receipts(id) ON DELETE CASCADE;
alter table only public.embroidery_jobs add constraint embroidery_jobs_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.embroidery_jobs add constraint embroidery_jobs_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.employee_documents add constraint employee_documents_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;
alter table only public.employee_documents add constraint employee_documents_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES profiles(id);
alter table only public.employee_loan_installments add constraint employee_loan_installments_loan_id_fkey FOREIGN KEY (loan_id) REFERENCES employee_loans(id) ON DELETE CASCADE;
alter table only public.employee_loan_payments add constraint employee_loan_payments_loan_id_fkey FOREIGN KEY (loan_id) REFERENCES employee_loans(id) ON DELETE CASCADE;
alter table only public.employee_memos add constraint employee_memos_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;
alter table only public.employee_memos add constraint employee_memos_issued_by_fkey FOREIGN KEY (issued_by) REFERENCES profiles(id);
alter table only public.employee_notes add constraint employee_notes_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.employee_notes add constraint employee_notes_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;
alter table only public.employees add constraint employees_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.employees add constraint employees_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.employees add constraint employees_manager_id_fkey FOREIGN KEY (manager_id) REFERENCES employees(id) ON DELETE SET NULL;
alter table only public.employees add constraint employees_profile_id_fkey FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.estimates add constraint estimates_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL;
alter table only public.estimates add constraint estimates_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.estimates add constraint estimates_prepared_by_fkey FOREIGN KEY (prepared_by) REFERENCES profiles(id);
alter table only public.estimates add constraint estimates_sales_order_id_fkey FOREIGN KEY (sales_order_id) REFERENCES sales_orders(id) ON DELETE SET NULL;
alter table only public.expenses add constraint expenses_bank_id_fkey FOREIGN KEY (bank_id) REFERENCES bank_accounts(id);
alter table only public.expenses add constraint expenses_bank_transaction_id_fkey FOREIGN KEY (bank_transaction_id) REFERENCES bank_transactions(id);
alter table only public.expenses add constraint expenses_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.expenses add constraint expenses_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.expenses add constraint expenses_petty_cash_id_fkey FOREIGN KEY (petty_cash_id) REFERENCES cash_advances(id) ON DELETE SET NULL;
alter table only public.expenses add constraint expenses_voucher_id_fkey FOREIGN KEY (voucher_id) REFERENCES vouchers(id);
alter table only public.fabric_specs add constraint fabric_specs_fabric_item_id_fkey FOREIGN KEY (fabric_item_id) REFERENCES items(id) ON DELETE SET NULL;
alter table only public.garment_mockups add constraint garment_mockups_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.gov_loan_installments add constraint gov_loan_installments_gov_loan_id_fkey FOREIGN KEY (gov_loan_id) REFERENCES gov_loans(id) ON DELETE CASCADE;
alter table only public.gov_loans add constraint gov_loans_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE SET NULL;
alter table only public.graphic_design_jobs add constraint graphic_design_jobs_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.graphic_design_jobs add constraint graphic_design_jobs_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.graphic_design_jobs add constraint graphic_design_jobs_source_lead_id_fkey FOREIGN KEY (source_lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.hr_applicants add constraint hr_applicants_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.hr_applicants add constraint hr_applicants_hired_employee_id_fkey FOREIGN KEY (hired_employee_id) REFERENCES employees(id) ON DELETE SET NULL;
alter table only public.hr_applicants add constraint hr_applicants_job_id_fkey FOREIGN KEY (job_id) REFERENCES hr_job_postings(id) ON DELETE SET NULL;
alter table only public.hr_cases add constraint hr_cases_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;
alter table only public.hr_checklist_templates add constraint hr_checklist_templates_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.hr_checklists add constraint hr_checklists_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.hr_checklists add constraint hr_checklists_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;
alter table only public.hr_checklists add constraint hr_checklists_template_id_fkey FOREIGN KEY (template_id) REFERENCES hr_checklist_templates(id) ON DELETE SET NULL;
alter table only public.hr_job_postings add constraint hr_job_postings_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.hr_job_postings add constraint hr_job_postings_hiring_manager_id_fkey FOREIGN KEY (hiring_manager_id) REFERENCES employees(id) ON DELETE SET NULL;
alter table only public.hr_leaves add constraint hr_leaves_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES profiles(id);
alter table only public.hr_leaves add constraint hr_leaves_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;
alter table only public.hr_review_cycles add constraint hr_review_cycles_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.hr_reviews add constraint hr_reviews_cycle_id_fkey FOREIGN KEY (cycle_id) REFERENCES hr_review_cycles(id) ON DELETE CASCADE;
alter table only public.hr_reviews add constraint hr_reviews_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;
alter table only public.hr_reviews add constraint hr_reviews_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES profiles(id);
alter table only public.hr_trainings add constraint hr_trainings_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.hr_trainings add constraint hr_trainings_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;
alter table only public.invoices add constraint invoices_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL;
alter table only public.invoices add constraint invoices_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.invoices add constraint invoices_prepared_by_fkey FOREIGN KEY (prepared_by) REFERENCES profiles(id);
alter table only public.invoices add constraint invoices_sales_order_id_fkey FOREIGN KEY (sales_order_id) REFERENCES sales_orders(id) ON DELETE SET NULL;
alter table only public.items add constraint items_dept_id_fkey FOREIGN KEY (dept_id) REFERENCES departments(id) ON DELETE SET NULL;
alter table only public.items add constraint items_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL;
alter table only public.knitting_jobs add constraint knitting_jobs_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.knitting_jobs add constraint knitting_jobs_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.kpi_targets add constraint kpi_targets_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES profiles(id);
alter table only public.lead_activity add constraint lead_activity_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.lead_activity add constraint lead_activity_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE CASCADE;
alter table only public.leads add constraint leads_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE;
alter table only public.leads add constraint leads_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.leads add constraint leads_manager_id_fkey FOREIGN KEY (manager_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.leads add constraint leads_sales_order_id_fkey FOREIGN KEY (sales_order_id) REFERENCES sales_orders(id);
alter table only public.leave_balances add constraint leave_balances_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;
alter table only public.leave_cashouts add constraint leave_cashouts_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;
alter table only public.logistics_day_assignments add constraint logistics_day_assignments_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES logistics_drivers(id) ON DELETE CASCADE;
alter table only public.logistics_deliveries add constraint logistics_deliveries_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL;
alter table only public.logistics_deliveries add constraint logistics_deliveries_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES logistics_drivers(id) ON DELETE SET NULL;
alter table only public.logistics_deliveries add constraint logistics_deliveries_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.logistics_deliveries add constraint logistics_deliveries_prod_job_id_fkey FOREIGN KEY (prod_job_id) REFERENCES production_jobs(id) ON DELETE SET NULL;
alter table only public.marketing_content add constraint marketing_content_campaign_id_fkey FOREIGN KEY (campaign_id) REFERENCES marketing_campaigns(id) ON DELETE SET NULL;
alter table only public.marketing_content_activity add constraint marketing_content_activity_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES profiles(id);
alter table only public.marketing_content_activity add constraint marketing_content_activity_content_id_fkey FOREIGN KEY (content_id) REFERENCES marketing_content(id) ON DELETE CASCADE;
alter table only public.marketing_resources add constraint marketing_resources_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.materials_library add constraint materials_library_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL;
alter table only public.month_end_close add constraint month_end_close_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES profiles(id);
alter table only public.month_end_close add constraint month_end_close_prepared_by_fkey FOREIGN KEY (prepared_by) REFERENCES profiles(id);
alter table only public.month_end_close add constraint month_end_close_reopened_by_fkey FOREIGN KEY (reopened_by) REFERENCES profiles(id);
alter table only public.month_end_close add constraint month_end_close_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES profiles(id);
alter table only public.month_end_close add constraint month_end_close_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES profiles(id);
alter table only public.office_item_log add constraint office_item_log_item_id_fkey FOREIGN KEY (item_id) REFERENCES office_items(id) ON DELETE CASCADE;
alter table only public.packing_replacements add constraint packing_replacements_packing_job_id_fkey FOREIGN KEY (packing_job_id) REFERENCES packing_jobs(id) ON DELETE CASCADE;
alter table only public.pattern_grade_tables add constraint pattern_grade_tables_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.pattern_markers add constraint pattern_markers_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.pattern_pieces add constraint pattern_pieces_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.pattern_pieces add constraint pattern_pieces_pattern_id_fkey FOREIGN KEY (pattern_id) REFERENCES patterns(id) ON DELETE SET NULL;
alter table only public.pattern_pieces add constraint pattern_pieces_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.payroll_entries add constraint payroll_entries_garment_id_fkey FOREIGN KEY (garment_id) REFERENCES payroll_garments(id) ON DELETE CASCADE;
alter table only public.payroll_entries add constraint payroll_entries_sewer_id_fkey FOREIGN KEY (sewer_id) REFERENCES payroll_sewers(id) ON DELETE CASCADE;
alter table only public.pending_client_invites add constraint pending_client_invites_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE;
alter table only public.pending_invites add constraint pending_invites_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.printing_jobs add constraint printing_jobs_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.printing_jobs add constraint printing_jobs_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.production_jobs add constraint production_jobs_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL;
alter table only public.production_jobs add constraint production_jobs_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.production_jobs add constraint production_jobs_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.production_jobs add constraint production_jobs_materials_complete_by_fkey FOREIGN KEY (materials_complete_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.production_jobs add constraint production_jobs_sales_owner_id_fkey FOREIGN KEY (sales_owner_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.production_plan_entries add constraint production_plan_entries_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.production_plan_entries add constraint production_plan_entries_subcon_id_fkey FOREIGN KEY (subcon_id) REFERENCES subcons(id) ON DELETE SET NULL;
alter table only public.production_reports add constraint production_reports_generated_by_fkey FOREIGN KEY (generated_by) REFERENCES profiles(id);
alter table only public.profiles add constraint profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table only public.purchase_orders add constraint purchase_orders_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.purchase_orders add constraint purchase_orders_finalized_by_fkey FOREIGN KEY (finalized_by) REFERENCES profiles(id);
alter table only public.purchase_orders add constraint purchase_orders_paid_by_fkey FOREIGN KEY (paid_by) REFERENCES profiles(id);
alter table only public.purchase_orders add constraint purchase_orders_pr_id_fkey FOREIGN KEY (pr_id) REFERENCES purchase_requests(id) ON DELETE SET NULL;
alter table only public.purchase_orders add constraint purchase_orders_rfp_id_fkey FOREIGN KEY (rfp_id) REFERENCES rfps(id);
alter table only public.purchase_orders add constraint purchase_orders_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL;
alter table only public.purchase_requests add constraint purchase_requests_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.purchase_requests add constraint purchase_requests_dept_id_fkey FOREIGN KEY (dept_id) REFERENCES departments(id) ON DELETE SET NULL;
alter table only public.purchase_requests add constraint purchase_requests_linked_lead_id_fkey FOREIGN KEY (linked_lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.purchase_requests add constraint purchase_requests_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.purchasing_reports add constraint purchasing_reports_generated_by_fkey FOREIGN KEY (generated_by) REFERENCES auth.users(id);
alter table only public.qc_reports add constraint qc_reports_subcon_id_fkey FOREIGN KEY (subcon_id) REFERENCES subcons(id) ON DELETE SET NULL;
alter table only public.rfps add constraint rfps_admin_approved_by_fkey FOREIGN KEY (admin_approved_by) REFERENCES profiles(id);
alter table only public.rfps add constraint rfps_bank_cancelled_by_fkey FOREIGN KEY (bank_cancelled_by) REFERENCES profiles(id);
alter table only public.rfps add constraint rfps_bank_paid_bank_id_fkey FOREIGN KEY (bank_paid_bank_id) REFERENCES bank_accounts(id);
alter table only public.rfps add constraint rfps_bank_paid_by_fkey FOREIGN KEY (bank_paid_by) REFERENCES profiles(id);
alter table only public.rfps add constraint rfps_closed_by_fkey FOREIGN KEY (closed_by) REFERENCES profiles(id);
alter table only public.rfps add constraint rfps_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.rfps add constraint rfps_finance_approved_by_fkey FOREIGN KEY (finance_approved_by) REFERENCES profiles(id);
alter table only public.rfps add constraint rfps_po_id_fkey FOREIGN KEY (po_id) REFERENCES purchase_orders(id) ON DELETE SET NULL;
alter table only public.rfps add constraint rfps_rejected_by_fkey FOREIGN KEY (rejected_by) REFERENCES profiles(id);
alter table only public.rfps add constraint rfps_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES profiles(id);
alter table only public.rfps add constraint rfps_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL;
alter table only public.sales_commissions add constraint sales_commissions_manager_id_fkey FOREIGN KEY (manager_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.sales_commissions add constraint sales_commissions_sales_order_id_fkey FOREIGN KEY (sales_order_id) REFERENCES sales_orders(id) ON DELETE CASCADE;
alter table only public.sales_commissions add constraint sales_commissions_voucher_id_fkey FOREIGN KEY (voucher_id) REFERENCES vouchers(id) ON DELETE SET NULL;
alter table only public.sales_manager_monthly add constraint sales_manager_monthly_manager_id_fkey FOREIGN KEY (manager_id) REFERENCES profiles(id);
alter table only public.sales_manager_monthly add constraint sales_manager_monthly_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES profiles(id);
alter table only public.sales_order_activity add constraint sales_order_activity_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.sales_order_activity add constraint sales_order_activity_sales_order_id_fkey FOREIGN KEY (sales_order_id) REFERENCES sales_orders(id) ON DELETE CASCADE;
alter table only public.sales_order_payments add constraint sales_order_payments_bank_id_fkey FOREIGN KEY (bank_id) REFERENCES bank_accounts(id);
alter table only public.sales_order_payments add constraint sales_order_payments_bank_transaction_id_fkey FOREIGN KEY (bank_transaction_id) REFERENCES bank_transactions(id);
alter table only public.sales_order_payments add constraint sales_order_payments_received_by_fkey FOREIGN KEY (received_by) REFERENCES profiles(id);
alter table only public.sales_order_payments add constraint sales_order_payments_sales_order_id_fkey FOREIGN KEY (sales_order_id) REFERENCES sales_orders(id) ON DELETE CASCADE;
alter table only public.sales_order_payments add constraint sales_order_payments_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.sales_order_payments add constraint sales_order_payments_voided_by_fkey FOREIGN KEY (voided_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.sales_orders add constraint sales_orders_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL;
alter table only public.sales_orders add constraint sales_orders_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.sales_orders add constraint sales_orders_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.sales_orders add constraint sales_orders_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.sales_reports add constraint sales_reports_generated_by_fkey FOREIGN KEY (generated_by) REFERENCES auth.users(id);
alter table only public.sales_tickets add constraint sales_tickets_assignee_id_fkey FOREIGN KEY (assignee_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.sales_tickets add constraint sales_tickets_board_job_id_fkey FOREIGN KEY (board_job_id) REFERENCES graphic_design_jobs(id) ON DELETE SET NULL;
alter table only public.sales_tickets add constraint sales_tickets_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL;
alter table only public.sales_tickets add constraint sales_tickets_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.sales_tickets add constraint sales_tickets_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.sales_tickets add constraint sales_tickets_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.sampling_jobs add constraint sampling_jobs_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL;
alter table only public.sampling_jobs add constraint sampling_jobs_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id);
alter table only public.sampling_jobs add constraint sampling_jobs_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.scanner_stations add constraint scanner_stations_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.sewing_replacements add constraint sewing_replacements_sewing_job_id_fkey FOREIGN KEY (sewing_job_id) REFERENCES sewing_jobs(id) ON DELETE CASCADE;
alter table only public.size_charts add constraint size_charts_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.stock_movements add constraint stock_movements_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.stock_movements add constraint stock_movements_item_id_fkey FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE SET NULL;
alter table only public.styles add constraint styles_techpack_lead_id_fkey FOREIGN KEY (techpack_lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.subcon_assignments add constraint subcon_assignments_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE CASCADE;
alter table only public.subcon_assignments add constraint subcon_assignments_subcon_id_fkey FOREIGN KEY (subcon_id) REFERENCES subcons(id) ON DELETE CASCADE;
alter table only public.subcon_payroll_items add constraint subcon_payroll_items_payroll_id_fkey FOREIGN KEY (payroll_id) REFERENCES subcon_payrolls(id) ON DELETE CASCADE;
alter table only public.subcon_payroll_items add constraint subcon_payroll_items_send_id_fkey FOREIGN KEY (send_id) REFERENCES subcon_sends(id) ON DELETE SET NULL;
alter table only public.subcon_payroll_queue add constraint subcon_payroll_queue_subcon_id_fkey FOREIGN KEY (subcon_id) REFERENCES subcons(id);
alter table only public.subcon_payrolls add constraint subcon_payrolls_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.subcon_payrolls add constraint subcon_payrolls_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.subcon_payrolls add constraint subcon_payrolls_subcon_id_fkey FOREIGN KEY (subcon_id) REFERENCES subcons(id) ON DELETE SET NULL;
alter table only public.subcon_payrolls add constraint subcon_payrolls_voucher_id_fkey FOREIGN KEY (voucher_id) REFERENCES vouchers(id) ON DELETE SET NULL;
alter table only public.subcon_projects add constraint subcon_projects_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL;
alter table only public.subcon_projects add constraint subcon_projects_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.subcon_projects add constraint subcon_projects_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.subcon_projects add constraint subcon_projects_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.subcon_projects add constraint subcon_projects_production_job_id_fkey FOREIGN KEY (production_job_id) REFERENCES production_jobs(id) ON DELETE SET NULL;
alter table only public.subcon_returns add constraint subcon_returns_received_by_user_fkey FOREIGN KEY (received_by_user) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.subcon_returns add constraint subcon_returns_send_id_fkey FOREIGN KEY (send_id) REFERENCES subcon_sends(id) ON DELETE CASCADE;
alter table only public.subcon_sends add constraint subcon_sends_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.subcon_sends add constraint subcon_sends_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.subcon_sends add constraint subcon_sends_prepared_by_fkey FOREIGN KEY (prepared_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.subcon_sends add constraint subcon_sends_production_job_id_fkey FOREIGN KEY (production_job_id) REFERENCES production_jobs(id) ON DELETE SET NULL;
alter table only public.subcon_sends add constraint subcon_sends_project_id_fkey FOREIGN KEY (project_id) REFERENCES subcon_projects(id) ON DELETE SET NULL;
alter table only public.subcon_sends add constraint subcon_sends_subcon_id_fkey FOREIGN KEY (subcon_id) REFERENCES subcons(id) ON DELETE SET NULL;
alter table only public.subcons add constraint subcons_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.subcons add constraint subcons_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.subli_cut_payroll_batches add constraint subli_cut_payroll_batches_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES profiles(id);
alter table only public.subli_cut_payroll_batches add constraint subli_cut_payroll_batches_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES profiles(id);
alter table only public.supplier_returns add constraint supplier_returns_bank_id_fkey FOREIGN KEY (bank_id) REFERENCES bank_accounts(id);
alter table only public.supplier_returns add constraint supplier_returns_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
alter table only public.supplier_returns add constraint supplier_returns_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES auth.users(id);
alter table only public.supplier_returns add constraint supplier_returns_po_id_fkey FOREIGN KEY (po_id) REFERENCES purchase_orders(id);
alter table only public.supplier_returns add constraint supplier_returns_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES suppliers(id);
alter table only public.suppliers add constraint suppliers_default_bank_id_fkey FOREIGN KEY (default_bank_id) REFERENCES bank_accounts(id);
alter table only public.toolbox_meeting_activity add constraint toolbox_meeting_activity_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES profiles(id);
alter table only public.toolbox_meeting_activity add constraint toolbox_meeting_activity_meeting_id_fkey FOREIGN KEY (meeting_id) REFERENCES toolbox_meetings(id) ON DELETE CASCADE;
alter table only public.toolbox_meetings add constraint toolbox_meetings_ceo_reviewed_by_fkey FOREIGN KEY (ceo_reviewed_by) REFERENCES profiles(id);
alter table only public.toolbox_meetings add constraint toolbox_meetings_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.toolbox_meetings add constraint toolbox_meetings_facilitator_id_fkey FOREIGN KEY (facilitator_id) REFERENCES profiles(id);
alter table only public.training_lessons add constraint training_lessons_module_id_fkey FOREIGN KEY (module_id) REFERENCES training_modules(id) ON DELETE CASCADE;
alter table only public.training_modules add constraint training_modules_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id);
alter table only public.training_participants add constraint training_participants_added_by_fkey FOREIGN KEY (added_by) REFERENCES profiles(id);
alter table only public.training_participants add constraint training_participants_user_id_fkey FOREIGN KEY (user_id) REFERENCES profiles(id);
alter table only public.training_progress add constraint training_progress_lesson_id_fkey FOREIGN KEY (lesson_id) REFERENCES training_lessons(id) ON DELETE CASCADE;
alter table only public.training_progress add constraint training_progress_user_id_fkey FOREIGN KEY (user_id) REFERENCES profiles(id);
alter table only public.transmittal_items add constraint transmittal_items_transmittal_id_fkey FOREIGN KEY (transmittal_id) REFERENCES transmittals(id) ON DELETE CASCADE;
alter table only public.transmittals add constraint transmittals_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL;
alter table only public.transmittals add constraint transmittals_created_by_fkey FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.transmittals add constraint transmittals_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.transmittals add constraint transmittals_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL;
alter table only public.transmittals add constraint transmittals_sales_manager_id_fkey FOREIGN KEY (sales_manager_id) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.transmittals add constraint transmittals_sales_order_id_fkey FOREIGN KEY (sales_order_id) REFERENCES sales_orders(id) ON DELETE SET NULL;
alter table only public.transmittals add constraint transmittals_sampling_job_id_fkey FOREIGN KEY (sampling_job_id) REFERENCES sampling_jobs(id) ON DELETE SET NULL;
alter table only public.transmittals add constraint transmittals_signed_by_fkey FOREIGN KEY (signed_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.trip_ticket_gas add constraint trip_ticket_gas_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES trip_tickets(id) ON DELETE CASCADE;
alter table only public.trip_ticket_stops add constraint trip_ticket_stops_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES trip_tickets(id) ON DELETE CASCADE;
alter table only public.trip_tickets add constraint trip_tickets_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES logistics_drivers(id) ON DELETE SET NULL;
alter table only public.trip_tickets add constraint trip_tickets_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE SET NULL;
alter table only public.vouchers add constraint vouchers_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.vouchers add constraint vouchers_bank_id_fkey FOREIGN KEY (bank_id) REFERENCES bank_accounts(id);
alter table only public.vouchers add constraint vouchers_bank_transaction_id_fkey FOREIGN KEY (bank_transaction_id) REFERENCES bank_transactions(id);
alter table only public.vouchers add constraint vouchers_deleted_by_fkey FOREIGN KEY (deleted_by) REFERENCES profiles(id) ON DELETE SET NULL;
alter table only public.vouchers add constraint vouchers_po_id_fkey FOREIGN KEY (po_id) REFERENCES purchase_orders(id) ON DELETE SET NULL;
alter table only public.vouchers add constraint vouchers_prepared_by_fkey FOREIGN KEY (prepared_by) REFERENCES profiles(id);
alter table only public.vouchers add constraint vouchers_rfp_id_fkey FOREIGN KEY (rfp_id) REFERENCES rfps(id) ON DELETE SET NULL;
alter table only public.vouchers add constraint vouchers_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL;


-- ==========================================================================
-- Indexes (not counting those created by constraints above) (258)
-- ==========================================================================

CREATE INDEX attendance_filings_emp_date ON public.attendance_filings USING btree (employee_id, filing_date);
CREATE UNIQUE INDEX attendance_punches_dedupe ON public.attendance_punches USING btree (device_id, enroll_id, punch_ts, source) NULLS NOT DISTINCT;
CREATE INDEX audit_reports_period_idx ON public.audit_reports USING btree (period_start DESC) WHERE (deleted_at IS NULL);
CREATE INDEX bank_transactions_date_dir_idx ON public.bank_transactions USING btree (date, direction);
CREATE INDEX bank_tx_bank_idx ON public.bank_transactions USING btree (bank_id);
CREATE INDEX bank_tx_date_idx ON public.bank_transactions USING btree (date);
CREATE INDEX bank_tx_reconciled_idx ON public.bank_transactions USING btree (reconciled);
CREATE INDEX bank_tx_ref_idx ON public.bank_transactions USING btree (ref_type, ref_id);
CREATE INDEX br_dept_idx ON public.budget_requests USING btree (department);
CREATE UNIQUE INDEX budget_requests_number_key ON public.budget_requests USING btree (number);
CREATE INDEX br_status_idx ON public.budget_requests USING btree (status);
CREATE INDEX budget_requests_active_idx ON public.budget_requests USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX budget_requests_date_idx ON public.budget_requests USING btree (date);
CREATE INDEX calendar_events_date_idx ON public.calendar_events USING btree (date);
CREATE INDEX cash_advance_activity_ca_idx ON public.cash_advance_activity USING btree (cash_advance_id);
CREATE INDEX cash_advance_activity_mentions_idx ON public.cash_advance_activity USING gin (mentions);
CREATE INDEX ca_custodian_idx ON public.cash_advances USING btree (custodian_id);
CREATE INDEX ca_status_idx ON public.cash_advances USING btree (status);
CREATE INDEX cash_advances_active_idx ON public.cash_advances USING btree (date DESC) WHERE (deleted_at IS NULL);
CREATE INDEX cash_advances_bank_idx ON public.cash_advances USING btree (bank_id);
CREATE INDEX cash_advances_kind_idx ON public.cash_advances USING btree (kind);
CREATE INDEX chat_messages_channel_created_idx ON public.chat_messages USING btree (channel_id, created_at);
CREATE INDEX checks_bank_idx ON public.checks USING btree (bank_id);
CREATE INDEX checks_no_idx ON public.checks USING btree (check_no);
CREATE INDEX client_designs_client_idx ON public.client_designs USING btree (client_id);
CREATE INDEX client_orders_client_idx ON public.client_orders USING btree (client_id);
CREATE INDEX idx_comadj_mgr_pending ON public.commission_adjustments USING btree (manager_id) WHERE ((status = 'pending'::text) AND (deleted_at IS NULL));
CREATE INDEX company_goals_parent_idx ON public.company_goals USING btree (parent_id);
CREATE UNIQUE INDEX cutting_worklist_job_uidx ON public.cutting_worklist USING btree (source_job_id) WHERE (source_job_id IS NOT NULL);
CREATE INDEX daily_checkins_date_idx ON public.daily_checkins USING btree (checkin_date DESC);
CREATE UNIQUE INDEX daily_checkins_uniq ON public.daily_checkins USING btree (submitted_by, department, checkin_date);
CREATE INDEX delivery_receipts_active_idx ON public.delivery_receipts USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX delivery_receipts_client_idx ON public.delivery_receipts USING btree (client_id);
CREATE INDEX delivery_receipts_date_idx ON public.delivery_receipts USING btree (date DESC);
CREATE INDEX delivery_receipts_so_idx ON public.delivery_receipts USING btree (sales_order_id);
CREATE INDEX dept_activity_job_idx ON public.dept_job_activity USING btree (job_id);
CREATE INDEX dept_job_activity_archived_by_idx ON public.dept_job_activity USING gin (archived_by);
CREATE INDEX dept_job_activity_comment_idx ON public.dept_job_activity USING btree (job_id) WHERE (type = 'comment'::text);
CREATE INDEX dept_job_activity_created_idx ON public.dept_job_activity USING btree (created_at DESC);
CREATE INDEX dept_job_activity_mentions_gin ON public.dept_job_activity USING gin (mentions);
CREATE INDEX dept_job_activity_type_job_idx ON public.dept_job_activity USING btree (type, job_id, job_type);
CREATE INDEX idx_design_resources_board ON public.design_resources USING btree (board_id);
CREATE INDEX dr_items_dr_idx ON public.dr_items USING btree (dr_id, "position");
CREATE UNIQUE INDEX dtr_days_emp_date ON public.dtr_days USING btree (employee_id, work_date);
CREATE INDEX embroidery_jobs_active_created_idx ON public.embroidery_jobs USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX embroidery_jobs_deleted_at_idx ON public.embroidery_jobs USING btree (deleted_at);
CREATE INDEX embroidery_jobs_lead_idx ON public.embroidery_jobs USING btree (lead_id);
CREATE INDEX embroidery_jobs_status_idx ON public.embroidery_jobs USING btree (status);
CREATE INDEX employee_docs_emp_idx ON public.employee_documents USING btree (employee_id);
CREATE INDEX employee_docs_type_idx ON public.employee_documents USING btree (doc_type);
CREATE INDEX idx_emp_loan_inst_loan ON public.employee_loan_installments USING btree (loan_id);
CREATE INDEX idx_emp_loan_pay_loan ON public.employee_loan_payments USING btree (loan_id);
CREATE INDEX idx_emp_loans_employee ON public.employee_loans USING btree (employee_id) WHERE (deleted_at IS NULL);
CREATE INDEX employee_memos_date_idx ON public.employee_memos USING btree (date);
CREATE INDEX employee_memos_emp_idx ON public.employee_memos USING btree (employee_id);
CREATE INDEX employee_memos_type_idx ON public.employee_memos USING btree (type);
CREATE INDEX employee_notes_date_idx ON public.employee_notes USING btree (date);
CREATE INDEX employee_notes_emp_idx ON public.employee_notes USING btree (employee_id);
CREATE INDEX employees_deleted_idx ON public.employees USING btree (deleted_at);
CREATE INDEX employees_department_idx ON public.employees USING btree (department);
CREATE INDEX employees_manager_idx ON public.employees USING btree (manager_id);
CREATE INDEX employees_profile_idx ON public.employees USING btree (profile_id);
CREATE INDEX employees_status_idx ON public.employees USING btree (status);
CREATE INDEX estimates_client_id_idx ON public.estimates USING btree (client_id);
CREATE INDEX estimates_created_at_idx ON public.estimates USING btree (created_at DESC);
CREATE INDEX estimates_lead_id_idx ON public.estimates USING btree (lead_id);
CREATE INDEX estimates_status_idx ON public.estimates USING btree (status);
CREATE INDEX eval_reviews_employee_idx ON public.eval_reviews USING btree (employee_id);
CREATE INDEX expenses_bank_idx ON public.expenses USING btree (bank_id);
CREATE INDEX expenses_category_idx ON public.expenses USING btree (category);
CREATE INDEX expenses_date_idx ON public.expenses USING btree (date);
CREATE INDEX expenses_deleted_idx ON public.expenses USING btree (deleted_at);
CREATE INDEX expenses_paid_via_idx ON public.expenses USING btree (paid_via);
CREATE INDEX expenses_petty_cash_idx ON public.expenses USING btree (petty_cash_id) WHERE (petty_cash_id IS NOT NULL);
CREATE INDEX idx_expenses_approval_status ON public.expenses USING btree (approval_status) WHERE (approval_status <> 'approved'::text);
CREATE INDEX fabric_specs_active_idx ON public.fabric_specs USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX idx_gov_loan_inst_loan ON public.gov_loan_installments USING btree (gov_loan_id);
CREATE INDEX gov_loans_active_idx ON public.gov_loans USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE UNIQUE INDEX graphic_design_jobs_clickup_id_unique ON public.graphic_design_jobs USING btree (clickup_id) WHERE ((clickup_id IS NOT NULL) AND (clickup_id <> ''::text));
CREATE INDEX graphic_design_jobs_deleted_at_idx ON public.graphic_design_jobs USING btree (deleted_at);
CREATE INDEX graphic_jobs_active_created_idx ON public.graphic_design_jobs USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX hr_appl_job_idx ON public.hr_applicants USING btree (job_id);
CREATE INDEX hr_appl_stage_idx ON public.hr_applicants USING btree (current_stage);
CREATE INDEX hr_cases_emp_idx ON public.hr_cases USING btree (employee_id, status);
CREATE INDEX hr_chk_tpl_type_idx ON public.hr_checklist_templates USING btree (type);
CREATE INDEX hr_chk_emp_idx ON public.hr_checklists USING btree (employee_id);
CREATE INDEX hr_chk_status_idx ON public.hr_checklists USING btree (status);
CREATE INDEX hr_engagements_date_idx ON public.hr_engagements USING btree (event_date);
CREATE INDEX hr_jobs_dept_idx ON public.hr_job_postings USING btree (department);
CREATE INDEX hr_jobs_status_idx ON public.hr_job_postings USING btree (status);
CREATE INDEX hr_leaves_dates_idx ON public.hr_leaves USING btree (start_date, end_date);
CREATE INDEX hr_cycles_status_idx ON public.hr_review_cycles USING btree (status);
CREATE INDEX hr_reviews_cycle_idx ON public.hr_reviews USING btree (cycle_id);
CREATE INDEX hr_reviews_emp_idx ON public.hr_reviews USING btree (employee_id);
CREATE INDEX hr_reviews_status_idx ON public.hr_reviews USING btree (status);
CREATE INDEX hr_train_emp_idx ON public.hr_trainings USING btree (employee_id);
CREATE INDEX hr_train_expiry_idx ON public.hr_trainings USING btree (expiry_date);
CREATE UNIQUE INDEX inbox_stars_uniq ON public.inbox_stars USING btree (profile_id, thread_key);
CREATE INDEX inhouse_sew_logs_batch ON public.inhouse_sew_logs USING btree (batch_id) WHERE (deleted_at IS NULL);
CREATE INDEX inhouse_sew_logs_op ON public.inhouse_sew_logs USING btree (op_id) WHERE (deleted_at IS NULL);
CREATE INDEX inhouse_sew_ops_job ON public.inhouse_sew_ops USING btree (job_id) WHERE (deleted_at IS NULL);
CREATE INDEX invoices_client_idx ON public.invoices USING btree (client_id);
CREATE INDEX invoices_lead_idx ON public.invoices USING btree (lead_id);
CREATE INDEX invoices_so_idx ON public.invoices USING btree (sales_order_id);
CREATE INDEX invoices_status_idx ON public.invoices USING btree (status);
CREATE INDEX items_bucket_idx ON public.items USING btree (bucket);
CREATE INDEX items_name_idx ON public.items USING btree (name);
CREATE INDEX items_supplier_idx ON public.items USING btree (supplier_id);
CREATE INDEX knitting_jobs_active_created_idx ON public.knitting_jobs USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX knitting_jobs_deleted_at_idx ON public.knitting_jobs USING btree (deleted_at);
CREATE INDEX knitting_jobs_lead_idx ON public.knitting_jobs USING btree (lead_id);
CREATE INDEX knitting_jobs_status_idx ON public.knitting_jobs USING btree (status);
CREATE INDEX lead_activity_archived_by_idx ON public.lead_activity USING gin (archived_by);
CREATE INDEX lead_activity_comment_idx ON public.lead_activity USING btree (lead_id) WHERE (type = 'comment'::text);
CREATE INDEX lead_activity_created_idx ON public.lead_activity USING btree (created_at DESC);
CREATE INDEX lead_activity_lead_idx ON public.lead_activity USING btree (lead_id);
CREATE INDEX lead_activity_mentions_gin ON public.lead_activity USING gin (mentions);
CREATE INDEX lead_activity_type_lead_idx ON public.lead_activity USING btree (type, lead_id);
CREATE INDEX leads_active_created_idx ON public.leads USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX leads_clickup_id_idx ON public.leads USING btree (clickup_id);
CREATE INDEX leads_client_idx ON public.leads USING btree (client_id);
CREATE INDEX leads_deleted_at_idx ON public.leads USING btree (deleted_at);
CREATE INDEX leads_manager_idx ON public.leads USING btree (manager_id);
CREATE INDEX leads_stage_changed_at_desc ON public.leads USING btree (stage_changed_at DESC);
CREATE UNIQUE INDEX uq_leave_balances_emp ON public.leave_balances USING btree (employee_id);
CREATE INDEX idx_leave_cashouts_emp ON public.leave_cashouts USING btree (employee_id);
CREATE INDEX logistics_day_assignments_date_idx ON public.logistics_day_assignments USING btree (date);
CREATE INDEX logistics_deliveries_date_idx ON public.logistics_deliveries USING btree (date);
CREATE INDEX logistics_deliveries_driver_idx ON public.logistics_deliveries USING btree (driver_id);
CREATE INDEX logistics_deliveries_source_idx ON public.logistics_deliveries USING btree (source_type, source_id) WHERE (source_id IS NOT NULL);
CREATE UNIQUE INDEX logistics_deliveries_source_unique ON public.logistics_deliveries USING btree (source_type, source_id) WHERE (source_id IS NOT NULL);
CREATE INDEX logistics_deliveries_status_idx ON public.logistics_deliveries USING btree (status);
CREATE INDEX idx_marketing_content_campaign ON public.marketing_content USING btree (campaign_id);
CREATE INDEX marketing_content_activity_mentions_gin ON public.marketing_content_activity USING gin (mentions);
CREATE INDEX mca_content_idx ON public.marketing_content_activity USING btree (content_id);
CREATE INDEX idx_marketing_metrics_period ON public.marketing_metrics USING btree (period, channel);
CREATE INDEX materials_library_kind_idx ON public.materials_library USING btree (kind) WHERE (deleted_at IS NULL);
CREATE INDEX notifications_recipient_idx ON public.notifications USING btree (recipient_id);
CREATE INDEX idx_other_collections_live ON public.other_collections USING btree (date) WHERE (deleted_at IS NULL);
CREATE INDEX packing_jobs_source_job_idx ON public.packing_jobs USING btree (source_job_id);
CREATE INDEX packing_repl_job_idx ON public.packing_replacements USING btree (packing_job_id);
CREATE INDEX pattern_markers_style_idx ON public.pattern_markers USING btree (style, created_at DESC);
CREATE INDEX pattern_pieces_pattern_idx ON public.pattern_pieces USING btree (pattern_id);
CREATE INDEX pattern_pieces_style_idx ON public.pattern_pieces USING btree (style, size);
CREATE UNIQUE INDEX pattern_worklist_job_uidx ON public.pattern_worklist USING btree (source_job_id) WHERE (source_job_id IS NOT NULL);
CREATE INDEX patterns_code_idx ON public.patterns USING btree (pattern_code);
CREATE INDEX patterns_job_idx ON public.patterns USING btree (source_job_id);
CREATE INDEX payroll_entries_date_idx ON public.payroll_entries USING btree (date);
CREATE INDEX payroll_entries_sewer_idx ON public.payroll_entries USING btree (sewer_id);
CREATE INDEX payroll_entries_status_idx ON public.payroll_entries USING btree (status);
CREATE UNIQUE INDEX payroll_items_run_emp ON public.payroll_items USING btree (run_id, employee_id);
CREATE INDEX idx_payroll_payouts_kind ON public.payroll_payouts USING btree (kind, period_end);
CREATE INDEX personal_tasks_user_idx ON public.personal_tasks USING btree (user_id, done, bucket, "position");
CREATE INDEX idx_pr_activity_created ON public.pr_activity USING btree (created_at DESC);
CREATE INDEX printing_jobs_active_created_idx ON public.printing_jobs USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX printing_jobs_deleted_at_idx ON public.printing_jobs USING btree (deleted_at);
CREATE INDEX pol_date_idx ON public.process_output_logs USING btree (log_date);
CREATE INDEX pol_process_idx ON public.process_output_logs USING btree (process);
CREATE INDEX pol_worklist_idx ON public.process_output_logs USING btree (worklist_id);
CREATE INDEX process_worklist_process_idx ON public.process_worklist USING btree (process);
CREATE UNIQUE INDEX process_worklist_source_uidx ON public.process_worklist USING btree (process, source_job_id) WHERE (source_job_id IS NOT NULL);
CREATE INDEX prod_jobs_clickup_id_idx ON public.production_jobs USING btree (clickup_id);
CREATE INDEX prod_jobs_sales_owner_idx ON public.production_jobs USING btree (sales_owner_id);
CREATE INDEX production_jobs_active_created_idx ON public.production_jobs USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX production_jobs_deleted_at_idx ON public.production_jobs USING btree (deleted_at);
CREATE INDEX production_jobs_materials_pending_idx ON public.production_jobs USING btree (created_at DESC) WHERE ((materials_complete_at IS NULL) AND (deleted_at IS NULL));
CREATE INDEX ppe_job_idx ON public.production_plan_entries USING btree (production_job_id);
CREATE INDEX ppe_job_stage_idx ON public.production_plan_entries USING btree (production_job_id, stage);
CREATE INDEX production_reports_period_idx ON public.production_reports USING btree (period_start DESC);
CREATE INDEX po_status_idx ON public.purchase_orders USING btree (status);
CREATE INDEX purchase_orders_active_idx ON public.purchase_orders USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX purchase_orders_date_idx ON public.purchase_orders USING btree (date);
CREATE INDEX purchase_orders_payment_status_idx ON public.purchase_orders USING btree (payment_status);
CREATE INDEX idx_pr_linked_sample ON public.purchase_requests USING btree (linked_sample_id) WHERE (linked_sample_id IS NOT NULL);
CREATE INDEX pr_status_idx ON public.purchase_requests USING btree (status);
CREATE INDEX purchase_requests_deleted_at_idx ON public.purchase_requests USING btree (deleted_at);
CREATE INDEX purchasing_reports_period_idx ON public.purchasing_reports USING btree (period_start DESC) WHERE (deleted_at IS NULL);
CREATE INDEX idx_pur_res_category ON public.purchasing_resources USING btree (category) WHERE (deleted_at IS NULL);
CREATE INDEX qc_batches_lead_idx ON public.qc_batches USING btree (lead_id);
CREATE INDEX qc_batches_report_idx ON public.qc_batches USING btree (qc_report_id);
CREATE UNIQUE INDEX qc_reports_source_job_uidx ON public.qc_reports USING btree (source_job_id) WHERE (source_job_id IS NOT NULL);
CREATE INDEX replacement_requests_worklist_idx ON public.replacement_requests USING btree (worklist_id);
CREATE INDEX rfps_active_idx ON public.rfps USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX rfps_date_idx ON public.rfps USING btree (date);
CREATE INDEX rfps_po_idx ON public.rfps USING btree (po_id);
CREATE INDEX rfps_status_idx ON public.rfps USING btree (status);
CREATE INDEX sales_commissions_manager_idx ON public.sales_commissions USING btree (manager_id, earned_at DESC);
CREATE UNIQUE INDEX sales_commissions_so_kind_uidx ON public.sales_commissions USING btree (sales_order_id, manager_id, kind);
CREATE INDEX sales_commissions_unpaid_idx ON public.sales_commissions USING btree (manager_id) WHERE (paid_at IS NULL);
CREATE INDEX sales_order_activity_comment_idx ON public.sales_order_activity USING btree (sales_order_id) WHERE (type = 'comment'::text);
CREATE INDEX sales_order_activity_mentions_gin ON public.sales_order_activity USING gin (mentions);
CREATE INDEX sales_order_activity_type_so_idx ON public.sales_order_activity USING btree (type, sales_order_id);
CREATE INDEX soa_actor_idx ON public.sales_order_activity USING btree (actor_id);
CREATE INDEX soa_so_idx ON public.sales_order_activity USING btree (sales_order_id, created_at);
CREATE INDEX so_payments_date_idx ON public.sales_order_payments USING btree (date);
CREATE INDEX so_payments_so_idx ON public.sales_order_payments USING btree (sales_order_id);
CREATE INDEX so_payments_status_idx ON public.sales_order_payments USING btree (status);
CREATE INDEX sales_orders_active_created_idx ON public.sales_orders USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX sales_orders_client_idx ON public.sales_orders USING btree (client_id);
CREATE INDEX sales_orders_deleted_idx ON public.sales_orders USING btree (deleted_at);
CREATE INDEX sales_orders_lead_idx ON public.sales_orders USING btree (lead_id);
CREATE UNIQUE INDEX sales_orders_lead_kind_unique ON public.sales_orders USING btree (lead_id, kind) WHERE ((deleted_at IS NULL) AND (lead_id IS NOT NULL));
CREATE INDEX sales_orders_status_idx ON public.sales_orders USING btree (status);
CREATE INDEX sales_reports_period_idx ON public.sales_reports USING btree (period_start DESC) WHERE (deleted_at IS NULL);
CREATE INDEX idx_sales_resources_cat ON public.sales_resources USING btree (category);
CREATE INDEX sales_tickets_assignee_idx ON public.sales_tickets USING btree (assignee_id) WHERE (deleted_at IS NULL);
CREATE UNIQUE INDEX sales_tickets_auto_key_uidx ON public.sales_tickets USING btree (auto_key) WHERE ((auto_key IS NOT NULL) AND (deleted_at IS NULL));
CREATE INDEX sales_tickets_board_job_idx ON public.sales_tickets USING btree (board_job_id) WHERE (board_job_id IS NOT NULL);
CREATE INDEX sales_tickets_department_idx ON public.sales_tickets USING btree (department) WHERE (deleted_at IS NULL);
CREATE INDEX sales_tickets_lead_idx ON public.sales_tickets USING btree (lead_id);
CREATE INDEX sales_tickets_status_idx ON public.sales_tickets USING btree (status) WHERE (deleted_at IS NULL);
CREATE INDEX sampling_jobs_active_created_idx ON public.sampling_jobs USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX sampling_jobs_deleted_at_idx ON public.sampling_jobs USING btree (deleted_at);
CREATE UNIQUE INDEX sampling_jobs_lead_unique ON public.sampling_jobs USING btree (lead_id) WHERE ((deleted_at IS NULL) AND (lead_id IS NOT NULL));
CREATE INDEX sewing_jobs_source_job_idx ON public.sewing_jobs USING btree (source_job_id);
CREATE INDEX sewing_repl_job_idx ON public.sewing_replacements USING btree (sewing_job_id);
CREATE INDEX sorting_batches_process_idx ON public.sorting_batches USING btree (process);
CREATE INDEX sorting_batches_worklist_idx ON public.sorting_batches USING btree (worklist_id);
CREATE INDEX mv_item_idx ON public.stock_movements USING btree (item_id);
CREATE INDEX stock_movements_created_idx ON public.stock_movements USING btree (created_at DESC);
CREATE INDEX idx_subcon_assign_lead ON public.subcon_assignments USING btree (lead_id);
CREATE INDEX idx_subcon_assign_subcon ON public.subcon_assignments USING btree (subcon_id);
CREATE INDEX subcon_cut_queue_batch ON public.subcon_cut_payroll_queue USING btree (batch_id) WHERE (deleted_at IS NULL);
CREATE INDEX idx_subcon_edit_log_entity ON public.subcon_edit_log USING btree (entity_type, entity_id);
CREATE UNIQUE INDEX subcon_legacy_paid_uniq ON public.subcon_legacy_paid USING btree (lead_id, subcon_id) WHERE (deleted_at IS NULL);
CREATE INDEX subcon_payroll_items_idx ON public.subcon_payroll_items USING btree (payroll_id, "position");
CREATE INDEX scpq_subcon_idx ON public.subcon_payroll_queue USING btree (subcon_id);
CREATE INDEX subcon_payrolls_active_idx ON public.subcon_payrolls USING btree (week_ending DESC) WHERE (deleted_at IS NULL);
CREATE INDEX subcon_payrolls_subcon_idx ON public.subcon_payrolls USING btree (subcon_id);
CREATE INDEX subcon_projects_active_idx ON public.subcon_projects USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX subcon_projects_status_idx ON public.subcon_projects USING btree (status);
CREATE INDEX subcon_returns_dr_idx ON public.subcon_returns USING btree (dr_number);
CREATE INDEX subcon_returns_send_idx ON public.subcon_returns USING btree (send_id, date_returned);
CREATE INDEX subcon_sends_active_idx ON public.subcon_sends USING btree (date_sent DESC) WHERE (deleted_at IS NULL);
CREATE INDEX subcon_sends_project_idx ON public.subcon_sends USING btree (project_id);
CREATE INDEX subcon_sends_status_idx ON public.subcon_sends USING btree (status);
CREATE INDEX subcon_sends_subcon_idx ON public.subcon_sends USING btree (subcon_id);
CREATE INDEX subcon_tasks_job_idx ON public.subcon_tasks USING btree (source_job_id);
CREATE INDEX subcon_tasks_stage_idx ON public.subcon_tasks USING btree (stage);
CREATE INDEX subcons_active_idx ON public.subcons USING btree (name) WHERE (deleted_at IS NULL);
CREATE INDEX subli_cut_assign_lead ON public.subli_cut_assignments USING btree (lead_id) WHERE (deleted_at IS NULL);
CREATE INDEX subli_cut_queue_batch ON public.subli_cut_payroll_queue USING btree (batch_id) WHERE (deleted_at IS NULL);
CREATE INDEX supplier_returns_date_idx ON public.supplier_returns USING btree (date DESC) WHERE (deleted_at IS NULL);
CREATE INDEX supplier_returns_po_idx ON public.supplier_returns USING btree (po_id) WHERE (deleted_at IS NULL);
CREATE INDEX supplier_returns_supplier_idx ON public.supplier_returns USING btree (supplier_id) WHERE (deleted_at IS NULL);
CREATE INDEX suppliers_default_bank_idx ON public.suppliers USING btree (default_bank_id);
CREATE INDEX techpack_snapshots_lead_idx ON public.techpack_snapshots USING btree (lead_id);
CREATE INDEX transmittal_items_trn_idx ON public.transmittal_items USING btree (transmittal_id, "position");
CREATE INDEX transmittals_active_idx ON public.transmittals USING btree (date_sent DESC) WHERE (deleted_at IS NULL);
CREATE INDEX transmittals_client_idx ON public.transmittals USING btree (client_id);
CREATE INDEX transmittals_outstanding_idx ON public.transmittals USING btree (expected_return_date) WHERE ((status = ANY (ARRAY['sent'::text, 'partially_returned'::text])) AND (deleted_at IS NULL));
CREATE INDEX transmittals_status_idx ON public.transmittals USING btree (status);
CREATE INDEX idx_vouchers_approval_status ON public.vouchers USING btree (approval_status) WHERE (approval_status <> 'approved'::text);
CREATE INDEX idx_vouchers_subcon_payroll ON public.vouchers USING btree (subcon_payroll_id) WHERE (subcon_payroll_id IS NOT NULL);
CREATE INDEX vouchers_active_idx ON public.vouchers USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE INDEX vouchers_bank_idx ON public.vouchers USING btree (bank_id);
CREATE INDEX vouchers_date_idx ON public.vouchers USING btree (date);
CREATE INDEX vouchers_po_idx ON public.vouchers USING btree (po_id);
CREATE INDEX vouchers_rfp_idx ON public.vouchers USING btree (rfp_id);


-- ==========================================================================
-- Functions (48)
-- ==========================================================================

CREATE OR REPLACE FUNCTION public.admin_remove_member(target uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$
begin
  -- Only an active admin may remove members.
  if not exists (select 1 from public.profiles where id = auth.uid() and role = 'admin' and deleted_at is null) then
    raise exception 'Only an admin can remove members.';
  end if;
  if target = auth.uid() then
    raise exception 'You cannot remove your own account.';
  end if;

  -- Soft-delete the profile (keeps all historical attribution intact for audit).
  update public.profiles set deleted_at = now() where id = target;

  -- Free up anything that should not stay tied to a removed person.
  update public.leads set manager_id = null where manager_id = target;
  delete from public.training_participants where user_id = target;

  -- Block them from signing back in.
  update auth.users set banned_until = 'infinity'::timestamptz where id = target;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.budget_requests_assign_number()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_month text;
  v_next  int;
begin
  v_month := to_char(coalesce(new.date, (now() at time zone 'Asia/Manila')::date), 'YYYY-MM');
  perform pg_advisory_xact_lock(hashtext('budget_requests_number'));
  select coalesce(max((regexp_match(number, '-(\d+)$'))[1]::int), 0) + 1
    into v_next
    from public.budget_requests
   where number like 'BR-' || v_month || '-%';
  new.number := 'BR-' || v_month || '-' || lpad(v_next::text, 3, '0');
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.budget_requests_keep_number()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
begin
  if old.number is not null then
    new.number := old.number;
  end if;
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.can_access_logistics()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists(
    select 1 from public.profiles
      where id = auth.uid()
        and role in ('admin','production')
  );
$function$
;

CREATE OR REPLACE FUNCTION public.can_access_payroll()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists(
    select 1 from public.profiles
      where id = auth.uid()
        and role in ('admin','accounting','accounting_officer','sewing_lead','hr')
  );
$function$
;

CREATE OR REPLACE FUNCTION public.can_use_patterns()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.profiles p
    join public.pattern_app_roles r on r.role = p.role
    where p.id = auth.uid() and p.deleted_at is null
  );
$function$
;

CREATE OR REPLACE FUNCTION public.cascade_order_change(p_lead uuid, p_items jsonb, p_qty numeric, p_subtotal numeric, p_vat numeric, p_total numeric)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  w jsonb := '[]'::jsonb;
  r record;
begin
  -- Authorization: admin, or the sales owner of this lead.
  if not exists (
    select 1 from leads l
    where l.id = p_lead
      and ( l.manager_id = auth.uid()
            or exists (select 1 from profiles p where p.id = auth.uid() and p.role = 'admin') )
  ) then
    raise exception 'not authorized to change this order';
  end if;

  -- Production + department boards (quantity + items). Each guarded so a schema
  -- difference on one table never aborts the rest.
  begin update production_jobs   set quantity=p_qty, items=p_items where lead_id=p_lead and deleted_at is null; exception when others then null; end;
  begin update graphic_design_jobs set quantity=p_qty, items=p_items where (lead_id=p_lead or source_lead_id=p_lead) and deleted_at is null; exception when others then null; end;
  begin update sewing_jobs       set quantity=p_qty, items=p_items where lead_id=p_lead and deleted_at is null; exception when others then null; end;
  begin update packing_jobs      set quantity=p_qty, items=p_items where lead_id=p_lead and deleted_at is null; exception when others then null; end;
  begin update printing_jobs     set quantity=p_qty, items=p_items where lead_id=p_lead and deleted_at is null; exception when others then null; end;
  begin update embroidery_jobs   set quantity=p_qty, items=p_items where lead_id=p_lead and deleted_at is null; exception when others then null; end;
  begin update knitting_jobs     set quantity=p_qty, items=p_items where lead_id=p_lead and deleted_at is null; exception when others then null; end;
  begin update sampling_jobs     set quantity=p_qty, items=p_items where lead_id=p_lead and deleted_at is null; exception when others then null; end;
  begin update subcon_tasks      set qty=p_qty               where lead_id=p_lead and deleted_at is null; exception when others then null; end;

  -- Over-produced warnings (a production job delivered more than the new target).
  begin
    for r in
      select item, coalesce((select sum((d->>'qty')::numeric)
                             from jsonb_array_elements(coalesce(deliveries,'[]'::jsonb)) d),0) del
      from production_jobs where lead_id=p_lead and deleted_at is null
    loop
      if p_qty>0 and r.del>p_qty then
        w := w || to_jsonb(format('"%s" already has %s pc(s) delivered — more than the new target of %s. Logged work was kept; please reconcile.',
                                  coalesce(r.item,'A production job'), r.del::text, p_qty::text));
      end if;
    end loop;
  exception when others then null;
  end;

  -- Sales Orders — items + money; balance due = new total − amount already paid.
  begin
    for r in select id, number, coalesce(amount_paid,0) paid
             from sales_orders
             where lead_id=p_lead and deleted_at is null and coalesce(status,'') <> 'cancelled'
    loop
      update sales_orders
        set items=p_items, subtotal=p_subtotal, vat_amount=p_vat, total=p_total,
            balance_due=greatest(0, p_total - r.paid), updated_at=now()
        where id=r.id;
      if r.paid > p_total + 0.01 then
        w := w || to_jsonb(format('Sales Order %s is already paid PHP %s, which now exceeds the new total PHP %s. Finance should review for a refund or credit.',
                                  coalesce(r.number,''), to_char(r.paid,'FM999,999,990.00'), to_char(p_total,'FM999,999,990.00')));
      end if;
    end loop;
  exception when others then null;
  end;

  return jsonb_build_object('qty', p_qty, 'warnings', w);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.chat_can_access(cid uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists(
    select 1 from chat_channels c
    where c.id = cid and (
      coalesce(c.visibility,'open') = 'open'
      or exists(select 1 from chat_channel_members m where m.channel_id = c.id and m.profile_id = auth.uid())
      or exists(select 1 from profiles p where p.id = auth.uid() and p.role = 'admin' and p.deleted_at is null)
    )
  )
$function$
;

CREATE OR REPLACE FUNCTION public.chat_sees_all()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists(select 1 from profiles where id = auth.uid() and role = 'admin' and deleted_at is null)
$function$
;

CREATE OR REPLACE FUNCTION public.chat_is_manager()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists(select 1 from profiles where id = auth.uid() and role in ('admin','agm') and deleted_at is null)
$function$
;

CREATE OR REPLACE FUNCTION public.chat_is_member(cid uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists(select 1 from chat_channel_members m where m.channel_id = cid and m.profile_id = auth.uid())
$function$
;

CREATE OR REPLACE FUNCTION public.chat_unread_by_channel()
 RETURNS TABLE(channel_id uuid, cnt bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select m.channel_id, count(*)::bigint
  from chat_messages m
  join chat_channels c on c.id = m.channel_id and c.archived_at is null
  left join chat_reads r on r.channel_id = m.channel_id and r.profile_id = auth.uid()
  where m.deleted_at is null
    and m.author_id <> auth.uid()
    and chat_can_access(m.channel_id)
    and m.created_at > coalesce(r.last_read_at, 'epoch'::timestamptz)
  group by m.channel_id
$function$
;

CREATE OR REPLACE FUNCTION public.decide_sample_estimate(p_estimate_id uuid, p_decision text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_lead_id uuid;
  v_purpose text;
  v_manager uuid;
BEGIN
  IF p_decision NOT IN ('approved','rejected') THEN
    RAISE EXCEPTION 'Invalid decision';
  END IF;
  SELECT e.lead_id, e.purpose INTO v_lead_id, v_purpose FROM estimates e WHERE e.id = p_estimate_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Estimate not found';
  END IF;
  SELECT l.manager_id INTO v_manager FROM leads l WHERE l.id = v_lead_id;
  -- Admin / Accounting can decide any estimate. Sales managers (own lead) +
  -- assistants can decide only SAMPLE estimates. They cannot edit content —
  -- this function only flips the status.
  IF is_admin() OR is_accounting() THEN
    NULL;
  ELSIF v_purpose = 'sample' AND (is_assistant() OR v_manager = auth.uid()) THEN
    NULL;
  ELSE
    RAISE EXCEPTION 'Not authorized to decide this estimate';
  END IF;
  UPDATE estimates SET status = p_decision WHERE id = p_estimate_id;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.dept_comment_counts()
 RETURNS TABLE(job_id uuid, n bigint)
 LANGUAGE sql
 STABLE
AS $function$ select job_id, count(*)::bigint from public.dept_job_activity where type='comment' and job_id is not null group by job_id $function$
;

CREATE OR REPLACE FUNCTION public.estimates_set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
begin new.updated_at = now(); return new; end;
$function$
;

CREATE OR REPLACE FUNCTION public.guard_activity_edit()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if auth.uid() is distinct from old.actor_id then
    if (new.text        is distinct from old.text)
    or (new.attachment  is distinct from old.attachment)
    or (new.attachments is distinct from old.attachments)
    or (new.mentions    is distinct from old.mentions)
    or (new.actor_id    is distinct from old.actor_id)
    or (new.type        is distinct from old.type) then
      raise exception 'You can only edit your own comments.';
    end if;
  end if;
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_role text;
  v_client uuid;
  v_cname  text;
begin
  -- 1) Client invite takes priority: create a client_users link, NOT a staff profile.
  select client_id, name into v_client, v_cname
    from public.pending_client_invites
    where lower(email) = lower(new.email)
    limit 1;

  if v_client is not null then
    insert into public.client_users (id, client_id, name, email)
    values (new.id, v_client,
            coalesce(new.raw_user_meta_data->>'name', v_cname, split_part(new.email,'@',1)),
            new.email)
    on conflict (id) do nothing;
    delete from public.pending_client_invites where lower(email) = lower(new.email);
    return new;
  end if;

  -- 2) Staff signup: only with an invite. No invite -> refuse the account.
  select role into v_role from public.pending_invites where lower(email) = lower(new.email) limit 1;
  if v_role is null then
    raise exception 'Steeze OS is invite-only: % has no invite.', new.email
      using errcode = '42501';
  end if;
  insert into public.profiles (id, email, name, role)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'name', split_part(new.email,'@',1)), v_role)
  on conflict (id) do nothing;
  delete from public.pending_invites where lower(email) = lower(new.email);
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.invoices_set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$ begin new.updated_at = now(); return new; end; $function$
;

CREATE OR REPLACE FUNCTION public.is_accounting()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'accounting')
$function$
;

CREATE OR REPLACE FUNCTION public.is_accounting_officer()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ select exists (select 1 from public.profiles where id = auth.uid() and role = 'accounting_officer') $function$
;

CREATE OR REPLACE FUNCTION public.is_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
$function$
;

CREATE OR REPLACE FUNCTION public.is_agm()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ select exists (select 1 from public.profiles where id = auth.uid() and role = 'agm' and deleted_at is null) $function$
;

CREATE OR REPLACE FUNCTION public.is_assistant()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role in ('assistant','sales_representative')
  )
$function$
;

CREATE OR REPLACE FUNCTION public.is_client()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select public.my_client_id() is not null
$function$
;

CREATE OR REPLACE FUNCTION public.is_client_invited(p_email text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.pending_client_invites where lower(email) = lower(p_email))
$function$
;

CREATE OR REPLACE FUNCTION public.is_email_invited(p_email text)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists(
    select 1
      from public.pending_invites
      where lower(trim(email)) = lower(trim(p_email))
  );
$function$
;

CREATE OR REPLACE FUNCTION public.is_finance_staff()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.profiles where id = auth.uid() and deleted_at is null
                 and role in ('admin','agm','accounting','accounting_officer'))
$function$
;

CREATE OR REPLACE FUNCTION public.is_manager()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.profiles where id = auth.uid() and role in ('admin','manager','sales_representative'))
$function$
;

CREATE OR REPLACE FUNCTION public.is_my_lead(p_lead uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.leads where id = p_lead and manager_id = auth.uid())
$function$
;

CREATE OR REPLACE FUNCTION public.is_payroll_staff()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.profiles where id = auth.uid() and deleted_at is null
                 and role in ('admin','agm','accounting','accounting_officer','hr','hr_admin'))
$function$
;

CREATE OR REPLACE FUNCTION public.is_sales_user()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid()
      and p.role in ('admin','manager','sales_representative','assistant')
  );
$function$
;

CREATE OR REPLACE FUNCTION public.is_staff()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.profiles where id = auth.uid() and deleted_at is null)
$function$
;

CREATE OR REPLACE FUNCTION public.item_type_catalog()
 RETURNS TABLE(name text)
 LANGUAGE sql
 STABLE
AS $function$
  select distinct coalesce(nullif(trim(x->>'itemType'),''), nullif(trim(x->>'item_type'),'')) as name
  from (
    select jsonb_array_elements(items) x from public.leads
      where items is not null and jsonb_typeof(items)='array'
    union all
    select jsonb_array_elements(items) x from public.estimates
      where items is not null and jsonb_typeof(items)='array'
  ) s
  where coalesce(nullif(trim(x->>'itemType'),''), nullif(trim(x->>'item_type'),'')) is not null
$function$
;

CREATE OR REPLACE FUNCTION public.lead_comment_counts()
 RETURNS TABLE(lead_id uuid, n bigint)
 LANGUAGE sql
 STABLE
AS $function$ select lead_id, count(*)::bigint from public.lead_activity where type='comment' and lead_id is not null group by lead_id $function$
;

CREATE OR REPLACE FUNCTION public.my_client_id()
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select client_id from public.client_users
  where id = auth.uid() and active is not false
  limit 1
$function$
;

CREATE OR REPLACE FUNCTION public.my_client_invoices()
 RETURNS TABLE(number text, issue_date date, due_date date, invoice_type text, total numeric, paid numeric, balance numeric, status text, payment_terms text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select i.number, i.issue_date, i.due_date, i.invoice_type,
         coalesce(i.total,0), coalesce(i.payments_received,0), coalesce(i.balance_due,0),
         i.status, i.payment_terms
  from public.invoices i
  where i.client_id = public.my_client_id()
  order by i.issue_date desc nulls last, i.created_at desc
$function$
;

CREATE OR REPLACE FUNCTION public.my_client_name()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select c.company from public.clients c
  where c.id = public.my_client_id()
  limit 1
$function$
;

CREATE OR REPLACE FUNCTION public.my_employee_ids()
 RETURNS SETOF uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select id from public.employees where profile_id = auth.uid()
$function$
;

CREATE OR REPLACE FUNCTION public.notify_admin_on_won()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  sold text[] := array['won','delivered_pending','delivered_paid'];
  admin_ids uuid[];
  closer_name text;
  amt_val numeric;
  amt text;
begin
  -- Fire ONCE, on the deal's first-ever close (won_at not yet set), so later
  -- edits that bounce the stage back into "won" don't re-notify.
  if (NEW.stage = any(sold))
     and (OLD.stage is null or not (OLD.stage = any(sold)))
     and (OLD.won_at is null) then
    select array_agg(id) into admin_ids from profiles where role = 'admin';
    if admin_ids is not null and array_length(admin_ids, 1) > 0 then
      -- Credit the deal OWNER (sales rep), not whoever's session ran the update.
      select coalesce(nullif(name,''), email) into closer_name
        from profiles where id = coalesce(NEW.manager_id, auth.uid());
      -- Amount: the lead value, or the estimate total if the value isn't set yet.
      amt_val := nullif(NEW.value, 0);
      if amt_val is null then
        select max(total) into amt_val from estimates where lead_id = NEW.id;
      end if;
      amt := to_char(coalesce(amt_val, 0), 'FM999,999,990.00');
      insert into lead_activity(lead_id, actor_id, type, text, mentions)
      values (
        NEW.id, auth.uid(), 'system',
        '🎉 Closed Won: ' || coalesce(nullif(NEW.title,''), '(untitled deal)') || ' — ₱' || amt
          || case when closer_name is not null then ' (closed by ' || closer_name || ')' else '' end,
        admin_ids
      );
    end if;
  end if;
  return NEW;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.on_prodjob_delivered()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if NEW.status = 'delivered'
     and (OLD.status is distinct from NEW.status)
     and NEW.lead_id is not null then
    -- Advance the lead to "Delivered - For Payment" (only from Closed Won; never
    -- downgrade a Delivered & Paid or Lost lead).
    update leads
      set stage = 'delivered_pending', stage_changed_at = now()
      where id = NEW.lead_id and stage = 'won';
    -- Stamp delivery date on the production SO(s) for this lead.
    update sales_orders
      set delivered_at = coalesce(delivered_at, current_date)
      where lead_id = NEW.lead_id and kind = 'production' and deleted_at is null;
    -- Audit note on the lead.
    insert into lead_activity(lead_id, actor_id, type, text)
      values (NEW.lead_id, auth.uid(), 'system',
        '📦 Production delivered — lead moved to "Delivered - For Payment" and Sales Order marked delivered.');
  end if;
  return NEW;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.create_delivery_invoice(p_so uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  so      record;
  owner   uuid;
  mk      text := to_char(now() at time zone 'utc', 'YYYY-MM');
  seq     int;
  num     text;
  lines   jsonb;
  paid    numeric;
  bal     numeric;
  days    int := 0;
  m       text[];
  inv_id  uuid;
begin
  select * into so from sales_orders where id = p_so;
  if not found
     or so.deleted_at is not null or so.voided_at is not null
     or coalesce(so.status,'') = 'cancelled'
     or coalesce(so.kind,'production') <> 'production'
     or coalesce(so.total,0) <= 0 then
    return null;
  end if;

  -- An invoice already exists for this SO or its lead → keep it, do nothing.
  if exists (select 1 from invoices i
             where coalesce(i.status,'') <> 'cancelled'
               and (i.sales_order_id = so.id
                    or (so.lead_id is not null and i.lead_id = so.lead_id))) then
    return null;
  end if;

  -- Next INV-YYYY-MM-NNN (same scheme as the app: highest sequence + 1).
  perform pg_advisory_xact_lock(hashtext('invoice-number-' || mk));
  select coalesce(max((regexp_match(number, '-(\d+)$'))[1]::int), 0) + 1 into seq
    from invoices where number like 'INV-' || mk || '-%';
  num := 'INV-' || mk || '-' || lpad(seq::text, 3, '0');

  -- Copy SO lines in the invoice line shape.
  -- Text like "50 pcs" never breaks it: anything that isn't a plain number counts as 0.
  select coalesce(jsonb_agg(jsonb_build_object(
           'itemType',    coalesce(e->>'itemType', e->>'name', ''),
           'description', coalesce(nullif(e->>'description',''), e->>'category', ''),
           'quantity',    x.q,
           'pricePerItem',x.p,
           'withVat',     x.v,
           'lineTotal',   x.q * x.p * case when x.v then 1.12 else 1 end
         )), '[]'::jsonb)
    into lines
    from jsonb_array_elements(case when jsonb_typeof(so.items) = 'array' then so.items else '[]'::jsonb end) e
    cross join lateral (select
        case when coalesce(e->>'quantity', e->>'qty') ~ '^\s*-?\d+(\.\d+)?\s*$'
             then coalesce(e->>'quantity', e->>'qty')::numeric else 0 end as q,
        case when coalesce(e->>'pricePerItem', e->>'price') ~ '^\s*-?\d+(\.\d+)?\s*$'
             then coalesce(e->>'pricePerItem', e->>'price')::numeric else 0 end as p,
        lower(coalesce(e->>'withVat','')) in ('true','1','yes') as v) x
    where jsonb_typeof(e) = 'object';

  paid := coalesce(so.amount_paid, 0);
  bal  := greatest(0, coalesce(so.total,0) - paid);

  -- Due date = delivered date + payment terms ("Net 30", "30 days" …).
  m := regexp_match(lower(coalesce(so.payment_terms,'')), 'net\s*(\d+)');
  if m is null then m := regexp_match(lower(coalesce(so.payment_terms,'')), '(\d+)\s*days?'); end if;
  if m is not null then days := m[1]::int; end if;

  insert into invoices(number, sales_order_id, lead_id, client_id, client_name,
                       invoice_type, items, subtotal, discount, vat_amount, total,
                       amount_due, payments_received, balance_due, status,
                       issue_date, due_date, payment_terms, notes,
                       qb_invoice_number, qb_invoice_url, prepared_by)
  values (num, so.id, so.lead_id, so.client_id, so.client_name,
          'full', lines, coalesce(so.subtotal,0), coalesce(so.discount,0),
          coalesce(so.vat_amount,0), coalesce(so.total,0),
          bal, paid, bal, case when bal <= 0.01 then 'paid' else 'issued' end,
          (now() at time zone 'Asia/Manila')::date,
          coalesce(so.delivered_at, (now() at time zone 'Asia/Manila')::date) + days,
          so.payment_terms,
          'Auto-created when the project was delivered (from ' || so.number || ').',
          so.qb_invoice_number, so.qb_invoice_url, auth.uid())
  returning id into inv_id;

  -- Tell the sales owner (inbox + push via the existing mention trigger).
  if so.lead_id is not null then
    select coalesce(l.manager_id, so.manager_id) into owner from leads l where l.id = so.lead_id;
    insert into lead_activity(lead_id, actor_id, type, text, mentions)
    values (so.lead_id, auth.uid(), 'system',
            '📦🧾 Project delivered — invoice ' || num || ' is ready for viewing (balance due ₱'
              || to_char(bal, 'FM999,999,990.00') || ').',
            case when owner is not null then array[owner] else '{}'::uuid[] end);
  end if;

  return inv_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.on_lead_delivered_invoice()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare s uuid;
begin
  if NEW.stage in ('delivered_pending','delivered_paid')
     and coalesce(OLD.stage,'') not in ('delivered_pending','delivered_paid') then
    for s in select id from sales_orders
             where lead_id = NEW.id and kind = 'production'
               and deleted_at is null and voided_at is null
             order by created_at limit 1
    loop
      begin
        perform create_delivery_invoice(s);
      exception when others then
        raise warning 'auto invoice for SO % skipped: %', s, sqlerrm;
      end;
    end loop;
  end if;
  return NEW;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.on_so_delivered_invoice()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if NEW.delivered_at is not null and OLD.delivered_at is null then
    -- Never let an invoice problem block marking the project delivered.
    begin
      perform create_delivery_invoice(NEW.id);
    exception when others then
      raise warning 'auto invoice for SO % skipped: %', NEW.id, sqlerrm;
    end;
  end if;
  return NEW;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.pattern_touch_updated()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
begin new.updated_at := now(); new.updated_by := auth.uid(); return new; end $function$
;

CREATE OR REPLACE FUNCTION public.sales_orders_assign_number()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_month text;
  v_next  int;
begin
  -- Month comes from the number the app proposed, else the SO date, else today (Manila).
  v_month := substring(new.number from '^SO-(\d{4}-\d{2})-');
  if v_month is null then
    v_month := to_char(coalesce(new.date, (now() at time zone 'Asia/Manila')::date), 'YYYY-MM');
  end if;
  -- One numbering at a time (released automatically when the save finishes).
  perform pg_advisory_xact_lock(hashtext('sales_orders_number'));
  select coalesce(max((regexp_match(number, '-(\d+)$'))[1]::int), 0) + 1
    into v_next
    from public.sales_orders
   where number like 'SO-' || v_month || '-%';
  new.number := 'SO-' || v_month || '-' || lpad(v_next::text, 3, '0');
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.sc_on_so_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_mgr uuid; v_rate numeric; v_base numeric;
begin
  select manager_id, rate into v_mgr, v_rate
    from public.sc_resolve_manager(new.id) limit 1;
  if v_mgr is null then return new; end if;
  v_base := coalesce(new.commission_base, new.subtotal, new.total, 0);
  if v_base <= 0 then return new; end if;
  insert into public.sales_commissions
    (sales_order_id, manager_id, kind, rate, base_amount, amount, earned_at)
  values
    (new.id, v_mgr, 'booking', v_rate, v_base, v_base * v_rate * 0.5, now())
  on conflict (sales_order_id, manager_id, kind) do nothing;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.sc_on_so_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_mgr uuid; v_rate numeric; v_base numeric;
begin
  if new.status = 'paid' and (old.status is distinct from 'paid') then
    select manager_id, rate into v_mgr, v_rate
      from public.sc_resolve_manager(new.id) limit 1;
    if v_mgr is not null then
      v_base := coalesce(new.commission_base, new.subtotal, new.total, 0);
      if v_base > 0 then
        insert into public.sales_commissions
          (sales_order_id, manager_id, kind, rate, base_amount, amount, earned_at)
        values
          (new.id, v_mgr, 'collection', v_rate, v_base, v_base * v_rate * 0.5, now())
        on conflict (sales_order_id, manager_id, kind) do nothing;
      end if;
    end if;
  end if;

  if new.total is distinct from old.total
     or new.subtotal is distinct from old.subtotal
     or new.commission_base is distinct from old.commission_base then
    update public.sales_commissions
      set base_amount = coalesce(new.commission_base, new.subtotal, new.total, 0),
          amount      = coalesce(new.commission_base, new.subtotal, new.total, 0) * rate * 0.5
    where sales_order_id = new.id
      and paid_at is null
      and voucher_id is null;
  end if;

  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.sc_resolve_manager(p_so_id uuid)
 RETURNS TABLE(manager_id uuid, rate numeric)
 LANGUAGE sql
 STABLE
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select l.manager_id, coalesce(pf.commission_rate, 0)
    from public.sales_orders so
    join public.leads l on l.id = so.lead_id
    join public.profiles pf on pf.id = l.manager_id
   where so.id = p_so_id
     and l.manager_id is not null
     and coalesce(pf.commission_rate, 0) > 0;
$function$
;

CREATE OR REPLACE FUNCTION public.set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin new.updated_at = now(); return new; end;
$function$
;

CREATE OR REPLACE FUNCTION public.sm_apply_to_item()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if TG_OP = 'INSERT' then
    if NEW.item_id is not null then
      update items set qty = coalesce(qty,0)
        + (case when NEW.type='in' then NEW.qty else -NEW.qty end)
        where id = NEW.item_id;
    end if;
    return NEW;
  elsif TG_OP = 'DELETE' then
    if OLD.item_id is not null then
      update items set qty = coalesce(qty,0)
        - (case when OLD.type='in' then OLD.qty else -OLD.qty end)
        where id = OLD.item_id;
    end if;
    return OLD;
  elsif TG_OP = 'UPDATE' then
    if OLD.item_id is not null then
      update items set qty = coalesce(qty,0)
        - (case when OLD.type='in' then OLD.qty else -OLD.qty end)
        where id = OLD.item_id;
    end if;
    if NEW.item_id is not null then
      update items set qty = coalesce(qty,0)
        + (case when NEW.type='in' then NEW.qty else -NEW.qty end)
        where id = NEW.item_id;
    end if;
    return NEW;
  end if;
  return null;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.so_comment_counts()
 RETURNS TABLE(sales_order_id uuid, n bigint)
 LANGUAGE sql
 STABLE
AS $function$ select sales_order_id, count(*)::bigint from public.sales_order_activity where type='comment' and sales_order_id is not null group by sales_order_id $function$
;

CREATE OR REPLACE FUNCTION public.sync_invoices_with_so_paid()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare rec numeric;
begin
  -- Never let this block a payment being saved.
  begin
    if NEW.status = 'paid' and OLD.status is distinct from 'paid' then
      update invoices
         set status = 'paid', payments_received = total, balance_due = 0, amount_due = 0
       where sales_order_id = NEW.id and status in ('issued','partially_paid');
    elsif OLD.status = 'paid' and NEW.status is distinct from 'paid' then
      rec := greatest(0, coalesce(NEW.amount_paid, 0));
      update invoices
         set status = case when least(total, rec) > 0.01 then 'partially_paid' else 'issued' end,
             payments_received = least(total, rec),
             balance_due = greatest(0, total - rec),
             amount_due  = greatest(0, total - rec)
       where sales_order_id = NEW.id and status = 'paid';
    end if;
  exception when others then
    raise warning 'invoice paid-sync for SO % skipped: %', NEW.id, sqlerrm;
  end;
  return NEW;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.touch_delivery_receipts_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  new.updated_at = now();
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.touch_subcon_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin new.updated_at = now(); return new; end $function$
;

CREATE OR REPLACE FUNCTION public.touch_transmittals_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  new.updated_at = now();
  return new;
end $function$
;


-- ==========================================================================
-- Views (3)
-- ==========================================================================

create or replace view public.employees_directory as
 SELECT id,
    employee_number,
    first_name,
    middle_name,
    last_name,
    nickname,
    photo_url,
    "position",
    department,
    status,
    is_active,
    rank,
    hire_date,
    profile_id,
    manager_id,
    approver_1_id,
    approver_2_id,
    schedule_id,
    created_at,
    deleted_at
   FROM employees
  WHERE ( SELECT is_staff() AS is_staff);
-- Runs as its owner (not security_invoker) so non-HR staff can read this
-- names-only list; select is granted to authenticated only.

create or replace view public.sales_order_collection_summary with (security_invoker=true) as
 SELECT so.id AS sales_order_id,
    so.total AS total_amount,
    COALESCE(sum(
        CASE
            WHEN p.status = 'verified'::text THEN p.amount
            ELSE 0::numeric
        END), 0::numeric) AS amount_verified,
    COALESCE(sum(
        CASE
            WHEN p.status = 'pending'::text THEN p.amount
            ELSE 0::numeric
        END), 0::numeric) AS amount_pending,
    so.total - COALESCE(sum(
        CASE
            WHEN p.status = 'verified'::text THEN p.amount
            ELSE 0::numeric
        END), 0::numeric) AS balance_due_verified
   FROM sales_orders so
     LEFT JOIN sales_order_payments p ON p.sales_order_id = so.id
  GROUP BY so.id, so.total;

create or replace view public.supplier_spend with (security_invoker=true) as
 SELECT s.id AS supplier_id,
    s.company AS supplier_name,
    COALESCE(sum(po.total), 0::numeric) AS total_spend,
    count(po.id) AS order_count
   FROM suppliers s
     LEFT JOIN purchase_orders po ON po.supplier_id = s.id
  GROUP BY s.id, s.company;


-- ==========================================================================
-- Triggers (29)
-- ==========================================================================

CREATE TRIGGER bank_accounts_updated_at BEFORE UPDATE ON public.bank_accounts FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_budget_requests_assign_number BEFORE INSERT ON public.budget_requests FOR EACH ROW EXECUTE FUNCTION budget_requests_assign_number();
CREATE TRIGGER trg_budget_requests_keep_number BEFORE UPDATE OF number ON public.budget_requests FOR EACH ROW EXECUTE FUNCTION budget_requests_keep_number();
CREATE TRIGGER guard_cash_advance_activity_edit BEFORE DELETE OR UPDATE ON public.cash_advance_activity FOR EACH ROW EXECUTE FUNCTION guard_activity_edit();
CREATE TRIGGER trg_dr_touch BEFORE UPDATE ON public.delivery_receipts FOR EACH ROW EXECUTE FUNCTION touch_delivery_receipts_updated_at();
CREATE TRIGGER guard_dept_job_activity_edit BEFORE UPDATE ON public.dept_job_activity FOR EACH ROW EXECUTE FUNCTION guard_activity_edit();
CREATE TRIGGER "push-on-dept-mention" AFTER INSERT ON public.dept_job_activity FOR EACH ROW EXECUTE FUNCTION supabase_functions.http_request('https://hibcadppdeeizlzlttjg.supabase.co/functions/v1/mention-push', 'POST', '{"Content-type":"application/json","Authorization":"Bearer <SUPABASE_PUBLISHABLE_KEY>"}', '{}', '5000');
CREATE TRIGGER employees_updated_at BEFORE UPDATE ON public.employees FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER estimates_updated_at BEFORE UPDATE ON public.estimates FOR EACH ROW EXECUTE FUNCTION estimates_set_updated_at();
CREATE TRIGGER hr_appl_updated_at BEFORE UPDATE ON public.hr_applicants FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER hr_chk_tpl_updated_at BEFORE UPDATE ON public.hr_checklist_templates FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER hr_jobs_updated_at BEFORE UPDATE ON public.hr_job_postings FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER hr_reviews_updated_at BEFORE UPDATE ON public.hr_reviews FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER invoices_updated_at BEFORE UPDATE ON public.invoices FOR EACH ROW EXECUTE FUNCTION invoices_set_updated_at();
CREATE TRIGGER guard_lead_activity_edit BEFORE UPDATE ON public.lead_activity FOR EACH ROW EXECUTE FUNCTION guard_activity_edit();
CREATE TRIGGER "push-on-lead-mention" AFTER INSERT ON public.lead_activity FOR EACH ROW EXECUTE FUNCTION supabase_functions.http_request('https://hibcadppdeeizlzlttjg.supabase.co/functions/v1/mention-push', 'POST', '{"Content-type":"application/json","Authorization":"Bearer <SUPABASE_PUBLISHABLE_KEY>"}', '{}', '5000');
CREATE TRIGGER trg_notify_admin_on_won AFTER UPDATE ON public.leads FOR EACH ROW EXECUTE FUNCTION notify_admin_on_won();
CREATE TRIGGER pattern_grade_tables_touch BEFORE UPDATE ON public.pattern_grade_tables FOR EACH ROW EXECUTE FUNCTION pattern_touch_updated();
CREATE TRIGGER pattern_pieces_touch BEFORE UPDATE ON public.pattern_pieces FOR EACH ROW EXECUTE FUNCTION pattern_touch_updated();
CREATE TRIGGER trg_prodjob_delivered AFTER UPDATE ON public.production_jobs FOR EACH ROW EXECUTE FUNCTION on_prodjob_delivered();
CREATE TRIGGER trg_lead_delivered_invoice AFTER UPDATE OF stage ON public.leads FOR EACH ROW EXECUTE FUNCTION on_lead_delivered_invoice();
CREATE TRIGGER trg_so_delivered_invoice AFTER UPDATE OF delivered_at ON public.sales_orders FOR EACH ROW EXECUTE FUNCTION on_so_delivered_invoice();
CREATE TRIGGER trg_so_paid_sync_invoices AFTER UPDATE OF status ON public.sales_orders FOR EACH ROW EXECUTE FUNCTION sync_invoices_with_so_paid();
CREATE TRIGGER trg_sales_orders_assign_number BEFORE INSERT ON public.sales_orders FOR EACH ROW EXECUTE FUNCTION sales_orders_assign_number();
CREATE TRIGGER sales_orders_updated_at BEFORE UPDATE ON public.sales_orders FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_sc_on_so_insert AFTER INSERT ON public.sales_orders FOR EACH ROW EXECUTE FUNCTION sc_on_so_insert();
CREATE TRIGGER trg_sc_on_so_update AFTER UPDATE ON public.sales_orders FOR EACH ROW EXECUTE FUNCTION sc_on_so_update();
CREATE TRIGGER scanner_stations_touch BEFORE UPDATE ON public.scanner_stations FOR EACH ROW EXECUTE FUNCTION pattern_touch_updated();
CREATE TRIGGER trg_sm_apply AFTER INSERT OR DELETE OR UPDATE ON public.stock_movements FOR EACH ROW EXECUTE FUNCTION sm_apply_to_item();
CREATE TRIGGER trg_subcon_payrolls_touch BEFORE UPDATE ON public.subcon_payrolls FOR EACH ROW EXECUTE FUNCTION touch_subcon_updated_at();
CREATE TRIGGER trg_subcon_projects_touch BEFORE UPDATE ON public.subcon_projects FOR EACH ROW EXECUTE FUNCTION touch_subcon_updated_at();
CREATE TRIGGER trg_subcon_sends_touch BEFORE UPDATE ON public.subcon_sends FOR EACH ROW EXECUTE FUNCTION touch_subcon_updated_at();
CREATE TRIGGER trg_trn_touch BEFORE UPDATE ON public.transmittals FOR EACH ROW EXECUTE FUNCTION touch_transmittals_updated_at();
CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION handle_new_user();


-- ==========================================================================
-- Row level security: enabled on these tables (205)
-- ==========================================================================

alter table public._pr_unassigned_cleanup_backup enable row level security;
alter table public.admin_contacts enable row level security;
alter table public.admin_maintenance_log enable row level security;
alter table public.admin_permits enable row level security;
alter table public.admin_requests enable row level security;
alter table public.annual_sales_manual enable row level security;
alter table public.ap_vouchers enable row level security;
alter table public.app_settings enable row level security;
alter table public.assets enable row level security;
alter table public.attendance_filings enable row level security;
alter table public.attendance_punches enable row level security;
alter table public.audit_reports enable row level security;
alter table public.bank_accounts enable row level security;
alter table public.bank_transactions enable row level security;
alter table public.biometric_devices enable row level security;
alter table public.block_sizes enable row level security;
alter table public.budget_requests enable row level security;
alter table public.calendar_events enable row level security;
alter table public.cash_advance_activity enable row level security;
alter table public.cash_advances enable row level security;
alter table public.chart_accounts enable row level security;
alter table public.chat_channel_members enable row level security;
alter table public.chat_channels enable row level security;
alter table public.chat_message_reactions enable row level security;
alter table public.chat_messages enable row level security;
alter table public.chat_reads enable row level security;
alter table public.check_booklets enable row level security;
alter table public.checks enable row level security;
alter table public.client_designs enable row level security;
alter table public.client_orders enable row level security;
alter table public.client_users enable row level security;
alter table public.clients enable row level security;
alter table public.commission_adjustments enable row level security;
alter table public.company_goals enable row level security;
alter table public.cost_centers enable row level security;
alter table public.costings enable row level security;
alter table public.cutting_people enable row level security;
alter table public.cutting_worklist enable row level security;
alter table public.daily_checkins enable row level security;
alter table public.delivery_receipts enable row level security;
alter table public.departments enable row level security;
alter table public.dept_job_activity enable row level security;
alter table public.design_resource_boards enable row level security;
alter table public.design_resources enable row level security;
alter table public.device_builds enable row level security;
alter table public.dr_items enable row level security;
alter table public.dtr_days enable row level security;
alter table public.embroidery_jobs enable row level security;
alter table public.employee_documents enable row level security;
alter table public.employee_loan_installments enable row level security;
alter table public.employee_loan_payments enable row level security;
alter table public.employee_loans enable row level security;
alter table public.employee_memos enable row level security;
alter table public.employee_notes enable row level security;
alter table public.employees enable row level security;
alter table public.estimates enable row level security;
alter table public.eval_reviews enable row level security;
alter table public.eval_templates enable row level security;
alter table public.expense_categories enable row level security;
alter table public.expenses enable row level security;
alter table public.fabric_specs enable row level security;
alter table public.garment_mockups enable row level security;
alter table public.gov_loan_installments enable row level security;
alter table public.gov_loans enable row level security;
alter table public.graphic_design_jobs enable row level security;
alter table public.hr_applicants enable row level security;
alter table public.hr_cases enable row level security;
alter table public.hr_checklist_templates enable row level security;
alter table public.hr_checklists enable row level security;
alter table public.hr_engagements enable row level security;
alter table public.hr_escalations enable row level security;
alter table public.hr_job_postings enable row level security;
alter table public.hr_leaves enable row level security;
alter table public.hr_memos enable row level security;
alter table public.hr_movements enable row level security;
alter table public.hr_requests enable row level security;
alter table public.hr_review_criteria enable row level security;
alter table public.hr_review_cycles enable row level security;
alter table public.hr_reviews enable row level security;
alter table public.hr_trainings enable row level security;
alter table public.inbox_stars enable row level security;
alter table public.inhouse_sew_batches enable row level security;
alter table public.inhouse_sew_logs enable row level security;
alter table public.inhouse_sew_ops enable row level security;
alter table public.invoices enable row level security;
alter table public.items enable row level security;
alter table public.je_templates enable row level security;
alter table public.journal_entries enable row level security;
alter table public.knitting_jobs enable row level security;
alter table public.kpi_targets enable row level security;
alter table public.lead_activity enable row level security;
alter table public.leads enable row level security;
alter table public.leave_balances enable row level security;
alter table public.leave_cashouts enable row level security;
alter table public.logistics_day_assignments enable row level security;
alter table public.logistics_deliveries enable row level security;
alter table public.logistics_drivers enable row level security;
alter table public.marketing_campaigns enable row level security;
alter table public.marketing_content enable row level security;
alter table public.marketing_content_activity enable row level security;
alter table public.marketing_metrics enable row level security;
alter table public.marketing_resources enable row level security;
alter table public.materials_library enable row level security;
alter table public.month_end_close enable row level security;
alter table public.notifications enable row level security;
alter table public.office_item_log enable row level security;
alter table public.office_items enable row level security;
alter table public.other_collections enable row level security;
alter table public.packing_jobs enable row level security;
alter table public.packing_replacements enable row level security;
alter table public.pattern_app_roles enable row level security;
alter table public.pattern_grade_tables enable row level security;
alter table public.pattern_markers enable row level security;
alter table public.pattern_pieces enable row level security;
alter table public.pattern_tasks enable row level security;
alter table public.pattern_worklist enable row level security;
alter table public.patterns enable row level security;
alter table public.payment_channels enable row level security;
alter table public.payroll_config enable row level security;
alter table public.payroll_entries enable row level security;
alter table public.payroll_garments enable row level security;
alter table public.payroll_items enable row level security;
alter table public.payroll_payouts enable row level security;
alter table public.payroll_runs enable row level security;
alter table public.payroll_settings enable row level security;
alter table public.payroll_sewers enable row level security;
alter table public.payroll_tax_tables enable row level security;
alter table public.pending_client_invites enable row level security;
alter table public.pending_invites enable row level security;
alter table public.personal_notes enable row level security;
alter table public.personal_tasks enable row level security;
alter table public.petty_cash_replenishments enable row level security;
alter table public.ph_holidays enable row level security;
alter table public.pr_activity enable row level security;
alter table public.pricing_items enable row level security;
alter table public.printing_jobs enable row level security;
alter table public.process_output_logs enable row level security;
alter table public.process_worklist enable row level security;
alter table public.production_jobs enable row level security;
alter table public.production_plan_entries enable row level security;
alter table public.production_reports enable row level security;
alter table public.profiles enable row level security;
alter table public.purchase_orders enable row level security;
alter table public.purchase_requests enable row level security;
alter table public.purchasing_reports enable row level security;
alter table public.purchasing_resources enable row level security;
alter table public.qc_batches enable row level security;
alter table public.qc_reports enable row level security;
alter table public.replacement_requests enable row level security;
alter table public.rfps enable row level security;
alter table public.sales_commissions enable row level security;
alter table public.sales_manager_monthly enable row level security;
alter table public.sales_order_activity enable row level security;
alter table public.sales_order_payments enable row level security;
alter table public.sales_orders enable row level security;
alter table public.sales_reports enable row level security;
alter table public.sales_resources enable row level security;
alter table public.sales_targets enable row level security;
alter table public.sales_tickets enable row level security;
alter table public.sampling_jobs enable row level security;
alter table public.scanner_stations enable row level security;
alter table public.sewing_jobs enable row level security;
alter table public.sewing_replacements enable row level security;
alter table public.size_charts enable row level security;
alter table public.sorting_batches enable row level security;
alter table public.sourcing_checklist enable row level security;
alter table public.sourcing_itinerary enable row level security;
alter table public.sourcing_leads enable row level security;
alter table public.stock_movements enable row level security;
alter table public.styles enable row level security;
alter table public.subcon_assignments enable row level security;
alter table public.subcon_cut_payroll_batches enable row level security;
alter table public.subcon_cut_payroll_queue enable row level security;
alter table public.subcon_edit_log enable row level security;
alter table public.subcon_legacy_paid enable row level security;
alter table public.subcon_payroll_batches enable row level security;
alter table public.subcon_payroll_items enable row level security;
alter table public.subcon_payroll_queue enable row level security;
alter table public.subcon_payrolls enable row level security;
alter table public.subcon_projects enable row level security;
alter table public.subcon_returns enable row level security;
alter table public.subcon_sends enable row level security;
alter table public.subcon_tasks enable row level security;
alter table public.subcons enable row level security;
alter table public.subli_cut_assignments enable row level security;
alter table public.subli_cut_payroll_batches enable row level security;
alter table public.subli_cut_payroll_queue enable row level security;
alter table public.supplier_returns enable row level security;
alter table public.suppliers enable row level security;
alter table public.techpack_snapshots enable row level security;
alter table public.toolbox_initiatives enable row level security;
alter table public.toolbox_meeting_activity enable row level security;
alter table public.toolbox_meetings enable row level security;
alter table public.training_lessons enable row level security;
alter table public.training_modules enable row level security;
alter table public.training_participants enable row level security;
alter table public.training_progress enable row level security;
alter table public.transmittal_items enable row level security;
alter table public.transmittals enable row level security;
alter table public.trip_ticket_gas enable row level security;
alter table public.trip_ticket_stops enable row level security;
alter table public.trip_tickets enable row level security;
alter table public.vehicles enable row level security;
alter table public.vouchers enable row level security;
alter table public.work_schedules enable row level security;


-- ==========================================================================
-- Row level security policies: public schema (443)
-- ==========================================================================

create policy staff_only_lockout on public.admin_contacts
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.admin_maintenance_log
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.admin_permits
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.admin_requests
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy asm_read on public.annual_sales_manual
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy asm_write on public.annual_sales_manual
  as permissive
  for all
  to authenticated
  using (is_admin())
  with check (is_admin());

create policy staff_only_lockout on public.annual_sales_manual
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy ap_vouchers_all on public.ap_vouchers
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.ap_vouchers
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy app_settings_read on public.app_settings
  as permissive
  for select
  to public
  using (is_staff());

create policy app_settings_write on public.app_settings
  as permissive
  for all
  to public
  using ((is_staff() AND (EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.deleted_at IS NULL) AND (p.role = 'admin'::text))))))
  with check ((is_staff() AND (EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.deleted_at IS NULL) AND (p.role = 'admin'::text))))));

create policy assets_all on public.assets
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.assets
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy audit_reports_rw on public.audit_reports
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'accounting_officer'::text, 'agm'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'accounting_officer'::text, 'agm'::text]))))));

create policy bank_accounts_all_authed on public.bank_accounts
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.bank_accounts
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy bank_transactions_all_authed on public.bank_transactions
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.bank_transactions
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy biometric_devices_staff_lockout on public.biometric_devices
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy block_sizes_read on public.block_sizes
  as permissive
  for select
  to public
  using (( SELECT is_staff() AS is_staff));

create policy block_sizes_write on public.block_sizes
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'purchasing'::text, 'purchasing_admin'::text, 'purchasing_personnel'::text, 'production_supervisor'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'purchasing'::text, 'purchasing_admin'::text, 'purchasing_personnel'::text, 'production_supervisor'::text]))))));

create policy br_all_authed on public.budget_requests
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy budget_requests_agm_read on public.budget_requests
  as permissive
  for select
  to public
  using (( SELECT is_agm() AS is_agm));

create policy budget_requests_insert_authed on public.budget_requests
  as permissive
  for insert
  to public
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy budget_requests_select_owner_or_finance on public.budget_requests
  as permissive
  for select
  to public
  using (((requested_by = ( SELECT auth.uid() AS uid)) OR (EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text])))))));

create policy budget_requests_update_finance_only on public.budget_requests
  as permissive
  for update
  to public
  using (((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text]))))) OR ((requested_by = ( SELECT auth.uid() AS uid)) AND (status = 'pending'::text))));

create policy staff_only_lockout on public.budget_requests
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy calendar_events_all_authed on public.calendar_events
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.calendar_events
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.cash_advance_activity
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy ca_all_authed on public.cash_advances
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.cash_advances
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy chart_accounts_all on public.chart_accounts
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.chart_accounts
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy chat_members_all on public.chat_channel_members
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy chat_members_write_mgr_del on public.chat_channel_members
  as restrictive
  for delete
  to public
  using (chat_is_manager());

create policy chat_members_write_mgr_ins on public.chat_channel_members
  as restrictive
  for insert
  to public
  with check (chat_is_manager());

create policy chat_members_write_mgr_upd on public.chat_channel_members
  as restrictive
  for update
  to public
  using (chat_is_manager())
  with check (chat_is_manager());

create policy staff_only_lockout on public.chat_channel_members
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy chat_chan_visible on public.chat_channels
  as restrictive
  for select
  to public
  using (((COALESCE(visibility, 'open'::text) = 'open'::text) OR chat_is_member(id) OR chat_sees_all()));

create policy chat_channels_all on public.chat_channels
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.chat_channels
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy chat_reactions_all on public.chat_message_reactions
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.chat_message_reactions
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy chat_messages_all on public.chat_messages
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy chat_msg_access on public.chat_messages
  as restrictive
  for all
  to public
  using (chat_can_access(channel_id))
  with check (chat_can_access(channel_id));

create policy staff_only_lockout on public.chat_messages
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy chat_reads_all on public.chat_reads
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.chat_reads
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy check_booklets_finance_all on public.check_booklets
  as permissive
  for all
  to authenticated
  using (( SELECT is_finance_staff() AS is_finance_staff))
  with check (( SELECT is_finance_staff() AS is_finance_staff));

create policy checks_finance_all on public.checks
  as permissive
  for all
  to authenticated
  using (( SELECT is_finance_staff() AS is_finance_staff))
  with check (( SELECT is_finance_staff() AS is_finance_staff));

create policy cd_client_insert on public.client_designs
  as permissive
  for insert
  to public
  with check ((client_id = my_client_id()));

create policy cd_client_read on public.client_designs
  as permissive
  for select
  to public
  using (((client_id = my_client_id()) OR is_staff()));

create policy cd_client_update on public.client_designs
  as permissive
  for update
  to public
  using ((client_id = my_client_id()))
  with check ((client_id = my_client_id()));

create policy cd_staff_all on public.client_designs
  as permissive
  for all
  to public
  using (is_staff())
  with check (is_staff());

create policy co_client_insert on public.client_orders
  as permissive
  for insert
  to public
  with check (((client_id = my_client_id()) AND (submitted_by = ( SELECT auth.uid() AS uid))));

create policy co_client_read on public.client_orders
  as permissive
  for select
  to public
  using (((client_id = my_client_id()) OR is_staff()));

create policy co_client_update on public.client_orders
  as permissive
  for update
  to public
  using (((client_id = my_client_id()) AND (status = ANY (ARRAY['draft'::text, 'submitted'::text]))))
  with check (((client_id = my_client_id()) AND (status = ANY (ARRAY['draft'::text, 'submitted'::text]))));

create policy co_staff_all on public.client_orders
  as permissive
  for all
  to public
  using (is_staff())
  with check (is_staff());

create policy client_users_self_read on public.client_users
  as permissive
  for select
  to public
  using (((id = ( SELECT auth.uid() AS uid)) OR is_staff()));

create policy client_users_staff_write on public.client_users
  as permissive
  for all
  to public
  using (is_staff())
  with check (is_staff());

create policy clients_delete_admin on public.clients
  as permissive
  for delete
  to authenticated
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'admin'::text)))));

create policy clients_insert_sales on public.clients
  as permissive
  for insert
  to authenticated
  with check (is_sales_user());

create policy clients_select_all on public.clients
  as permissive
  for select
  to authenticated
  using (true);

create policy clients_update_sales on public.clients
  as permissive
  for update
  to authenticated
  using (is_sales_user())
  with check (is_sales_user());

create policy staff_only_lockout on public.clients
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy comadj_select on public.commission_adjustments
  as permissive
  for select
  to authenticated
  using (is_staff());

create policy comadj_write on public.commission_adjustments
  as permissive
  for all
  to authenticated
  using ((is_admin() OR is_accounting()))
  with check ((is_admin() OR is_accounting()));

create policy company_goals_all on public.company_goals
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.company_goals
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy cost_centers_all on public.cost_centers
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.cost_centers
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy costings_admin_read on public.costings
  as permissive
  for select
  to authenticated
  using (is_admin());

create policy costings_admin_write on public.costings
  as permissive
  for all
  to authenticated
  using (is_admin())
  with check (is_admin());

create policy staff_only_lockout on public.costings
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy cutting_people_staff_lockout on public.cutting_people
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy cutting_worklist_all on public.cutting_worklist
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.cutting_worklist
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy daily_checkins_read on public.daily_checkins
  as permissive
  for select
  to public
  using (( SELECT is_staff() AS is_staff));

create policy daily_checkins_write on public.daily_checkins
  as permissive
  for all
  to public
  using ((submitted_by = ( SELECT auth.uid() AS uid)))
  with check ((submitted_by = ( SELECT auth.uid() AS uid)));

create policy dr_read_authed on public.delivery_receipts
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy dr_write_team on public.delivery_receipts
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'assistant'::text, 'sales_representative'::text, 'manager'::text, 'production_supervisor'::text, 'accounting'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'assistant'::text, 'sales_representative'::text, 'manager'::text, 'production_supervisor'::text, 'accounting'::text]))))));

create policy staff_only_lockout on public.delivery_receipts
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy departments_all on public.departments
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.departments
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy dept_job_activity_delete on public.dept_job_activity
  as permissive
  for delete
  to authenticated
  using ((actor_id = ( SELECT auth.uid() AS uid)));

create policy dept_job_activity_insert on public.dept_job_activity
  as permissive
  for insert
  to authenticated
  with check (((actor_id = ( SELECT auth.uid() AS uid)) OR is_admin()));

create policy dept_job_activity_select on public.dept_job_activity
  as permissive
  for select
  to authenticated
  using (true);

create policy dept_job_activity_update on public.dept_job_activity
  as permissive
  for update
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.dept_job_activity
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy dr_boards_read on public.design_resource_boards
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy dr_boards_write on public.design_resource_boards
  as permissive
  for all
  to authenticated
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'manager'::text, 'assistant'::text, 'sales_representative'::text, 'graphic'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'manager'::text, 'assistant'::text, 'sales_representative'::text, 'graphic'::text]))))));

create policy staff_only_lockout on public.design_resource_boards
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy dr_res_read on public.design_resources
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy dr_res_write on public.design_resources
  as permissive
  for all
  to authenticated
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'manager'::text, 'assistant'::text, 'sales_representative'::text, 'graphic'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'manager'::text, 'assistant'::text, 'sales_representative'::text, 'graphic'::text]))))));

create policy staff_only_lockout on public.design_resources
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy device_builds_own_insert on public.device_builds
  as permissive
  for insert
  to public
  with check ((profile_id = ( SELECT auth.uid() AS uid)));

create policy device_builds_own_update on public.device_builds
  as permissive
  for update
  to public
  using ((profile_id = ( SELECT auth.uid() AS uid)))
  with check ((profile_id = ( SELECT auth.uid() AS uid)));

create policy device_builds_staff_read on public.device_builds
  as permissive
  for select
  to public
  using (( SELECT is_staff() AS is_staff));

create policy dr_items_read_authed on public.dr_items
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy dr_items_write_team on public.dr_items
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'assistant'::text, 'sales_representative'::text, 'manager'::text, 'production_supervisor'::text, 'accounting'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'assistant'::text, 'sales_representative'::text, 'manager'::text, 'production_supervisor'::text, 'accounting'::text]))))));

create policy staff_only_lockout on public.dr_items
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy embroidery_jobs_all_authed on public.embroidery_jobs
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.embroidery_jobs
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy employee_documents_all_authed on public.employee_documents
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.employee_documents
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.employee_loan_installments
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy emp_loan_pay_all_authed on public.employee_loan_payments
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.employee_loan_payments
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.employee_loans
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy employee_memos_all_authed on public.employee_memos
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.employee_memos
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy employee_notes_all_authed on public.employee_notes
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.employee_notes
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy employees_hr_finance_all on public.employees
  as permissive
  for all
  to authenticated
  using (( SELECT is_payroll_staff() AS is_payroll_staff))
  with check (( SELECT is_payroll_staff() AS is_payroll_staff));

create policy employees_own_read on public.employees
  as permissive
  for select
  to authenticated
  using (((profile_id = ( SELECT auth.uid() AS uid)) OR (lower(COALESCE(work_email, ''::text)) = lower(COALESCE((( SELECT auth.jwt() AS jwt) ->> 'email'::text), '-'::text))) OR (lower(COALESCE(personal_email, ''::text)) = lower(COALESCE((( SELECT auth.jwt() AS jwt) ->> 'email'::text), '-'::text)))));

create policy staff_only_lockout on public.employees
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy estimates_delete on public.estimates
  as permissive
  for delete
  to public
  using ((is_admin() OR is_accounting() OR is_accounting_officer()));

create policy estimates_insert on public.estimates
  as permissive
  for insert
  to public
  with check ((is_admin() OR is_accounting() OR is_accounting_officer()));

create policy estimates_select on public.estimates
  as permissive
  for select
  to public
  using ((is_admin() OR is_accounting() OR is_accounting_officer() OR is_assistant() OR is_my_lead(lead_id)));

create policy estimates_update on public.estimates
  as permissive
  for update
  to public
  using ((is_admin() OR is_accounting() OR is_accounting_officer()))
  with check ((is_admin() OR is_accounting() OR is_accounting_officer()));

create policy staff_only_lockout on public.estimates
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy eval_reviews_all on public.eval_reviews
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.eval_reviews
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy eval_templates_all on public.eval_templates
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.eval_templates
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy expense_categories_all on public.expense_categories
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.expense_categories
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy expenses_all_authed on public.expenses
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.expenses
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy fabric_specs_staff_all on public.fabric_specs
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy garment_mockups_all on public.garment_mockups
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.garment_mockups
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy gov_loan_inst_hr_all on public.gov_loan_installments
  as permissive
  for all
  to public
  using ((( SELECT profiles.role
   FROM profiles
  WHERE (profiles.id = ( SELECT auth.uid() AS uid))) = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text, 'accounting'::text, 'accounting_officer'::text])))
  with check ((( SELECT profiles.role
   FROM profiles
  WHERE (profiles.id = ( SELECT auth.uid() AS uid))) = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text, 'accounting'::text, 'accounting_officer'::text])));

create policy gov_loan_installments_agm_all on public.gov_loan_installments
  as permissive
  for all
  to public
  using (( SELECT is_agm() AS is_agm))
  with check (( SELECT is_agm() AS is_agm));

create policy gov_loans_agm_all on public.gov_loans
  as permissive
  for all
  to public
  using (( SELECT is_agm() AS is_agm))
  with check (( SELECT is_agm() AS is_agm));

create policy gov_loans_hr_all on public.gov_loans
  as permissive
  for all
  to public
  using ((( SELECT profiles.role
   FROM profiles
  WHERE (profiles.id = ( SELECT auth.uid() AS uid))) = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text, 'accounting'::text, 'accounting_officer'::text])))
  with check ((( SELECT profiles.role
   FROM profiles
  WHERE (profiles.id = ( SELECT auth.uid() AS uid))) = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text, 'accounting'::text, 'accounting_officer'::text])));

create policy graphic_design_jobs_all on public.graphic_design_jobs
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.graphic_design_jobs
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_appl_all_authed on public.hr_applicants
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.hr_applicants
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_cases_agm_all on public.hr_cases
  as permissive
  for all
  to public
  using (( SELECT is_agm() AS is_agm))
  with check (( SELECT is_agm() AS is_agm));

create policy hr_cases_rw on public.hr_cases
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text]))))));

create policy staff_only_lockout on public.hr_cases
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_chk_tpl_all_authed on public.hr_checklist_templates
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.hr_checklist_templates
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_chk_all_authed on public.hr_checklists
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.hr_checklists
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_engagements_agm_all on public.hr_engagements
  as permissive
  for all
  to public
  using (( SELECT is_agm() AS is_agm))
  with check (( SELECT is_agm() AS is_agm));

create policy hr_engagements_rw on public.hr_engagements
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text]))))));

create policy staff_only_lockout on public.hr_engagements
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_escalations_all on public.hr_escalations
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.hr_escalations
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_jobs_all_authed on public.hr_job_postings
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.hr_job_postings
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_leaves_agm_all on public.hr_leaves
  as permissive
  for all
  to public
  using (( SELECT is_agm() AS is_agm))
  with check (( SELECT is_agm() AS is_agm));

create policy hr_leaves_approver_update on public.hr_leaves
  as permissive
  for update
  to authenticated
  using (is_approver_of(employee_id))
  with check (is_approver_of(employee_id));

create policy hr_leaves_own_insert on public.hr_leaves
  as permissive
  for insert
  to authenticated
  with check (((employee_id IN ( SELECT my_employee_ids() AS my_employee_ids)) AND (COALESCE(status, 'pending'::text) = 'pending'::text)));

create policy hr_leaves_own_pending on public.hr_leaves
  as permissive
  for update
  to authenticated
  using (((employee_id IN ( SELECT my_employee_ids() AS my_employee_ids)) AND (COALESCE(status, 'pending'::text) = 'pending'::text)))
  with check (((employee_id IN ( SELECT my_employee_ids() AS my_employee_ids)) AND (COALESCE(status, 'pending'::text) = 'pending'::text)));

create policy hr_leaves_read on public.hr_leaves
  as permissive
  for select
  to public
  using (true);

create policy hr_leaves_write on public.hr_leaves
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text]))))));

create policy staff_only_lockout on public.hr_leaves
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_memos_agm_all on public.hr_memos
  as permissive
  for all
  to public
  using (( SELECT is_agm() AS is_agm))
  with check (( SELECT is_agm() AS is_agm));

create policy hr_memos_read on public.hr_memos
  as permissive
  for select
  to public
  using (true);

create policy hr_memos_write on public.hr_memos
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text]))))));

create policy staff_only_lockout on public.hr_memos
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_movements_all on public.hr_movements
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.hr_movements
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_requests_staff_lockout on public.hr_requests
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff));

create policy hr_criteria_read on public.hr_review_criteria
  as permissive
  for select
  to public
  using (true);

create policy hr_criteria_write on public.hr_review_criteria
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text]))))));

create policy hr_review_criteria_agm_all on public.hr_review_criteria
  as permissive
  for all
  to public
  using (( SELECT is_agm() AS is_agm))
  with check (( SELECT is_agm() AS is_agm));

create policy staff_only_lockout on public.hr_review_criteria
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_cycles_all_authed on public.hr_review_cycles
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.hr_review_cycles
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_reviews_all_authed on public.hr_reviews
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.hr_reviews
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy hr_train_all_authed on public.hr_trainings
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.hr_trainings
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy inbox_stars_staff_lockout on public.inbox_stars
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy inhouse_sew_batches_staff_lockout on public.inhouse_sew_batches
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy inhouse_sew_logs_staff_lockout on public.inhouse_sew_logs
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy inhouse_sew_ops_staff_lockout on public.inhouse_sew_ops
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy invoices_delete on public.invoices
  as permissive
  for delete
  to public
  using ((is_admin() OR is_accounting() OR is_accounting_officer()));

create policy invoices_insert on public.invoices
  as permissive
  for insert
  to public
  with check ((is_admin() OR is_accounting() OR is_accounting_officer()));

create policy invoices_select on public.invoices
  as permissive
  for select
  to public
  using ((is_admin() OR is_accounting() OR is_accounting_officer() OR is_my_lead(lead_id)));

create policy invoices_update on public.invoices
  as permissive
  for update
  to public
  using ((is_admin() OR is_accounting() OR is_accounting_officer()))
  with check ((is_admin() OR is_accounting() OR is_accounting_officer()));

create policy staff_only_lockout on public.invoices
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy items_all on public.items
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.items
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy je_templates_all on public.je_templates
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.je_templates
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy journal_entries_all on public.journal_entries
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.journal_entries
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy knitting_jobs_all_authed on public.knitting_jobs
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.knitting_jobs
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy kpi_targets_read on public.kpi_targets
  as permissive
  for select
  to public
  using (( SELECT is_staff() AS is_staff));

create policy kpi_targets_write on public.kpi_targets
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'admin'::text)))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = 'admin'::text)))));

create policy lead_activity_delete on public.lead_activity
  as permissive
  for delete
  to authenticated
  using ((actor_id = ( SELECT auth.uid() AS uid)));

create policy lead_activity_insert on public.lead_activity
  as permissive
  for insert
  to authenticated
  with check (((actor_id = ( SELECT auth.uid() AS uid)) OR is_admin()));

create policy lead_activity_select on public.lead_activity
  as permissive
  for select
  to authenticated
  using (true);

create policy lead_activity_update on public.lead_activity
  as permissive
  for update
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.lead_activity
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy leads_delete on public.leads
  as permissive
  for delete
  to authenticated
  using (((manager_id = ( SELECT auth.uid() AS uid)) OR is_admin()));

create policy leads_insert on public.leads
  as permissive
  for insert
  to authenticated
  with check (((manager_id = ( SELECT auth.uid() AS uid)) OR is_admin() OR is_assistant()));

create policy leads_select on public.leads
  as permissive
  for select
  to authenticated
  using (true);

create policy leads_update on public.leads
  as permissive
  for update
  to authenticated
  using ((is_admin() OR (manager_id = ( SELECT auth.uid() AS uid)) OR is_assistant() OR is_accounting()))
  with check ((is_admin() OR (manager_id = ( SELECT auth.uid() AS uid)) OR is_assistant() OR is_accounting()));

create policy staff_only_lockout on public.leads
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy leave_balances_agm_all on public.leave_balances
  as permissive
  for all
  to public
  using (( SELECT is_agm() AS is_agm))
  with check (( SELECT is_agm() AS is_agm));

create policy leave_balances_hr_all on public.leave_balances
  as permissive
  for all
  to public
  using ((( SELECT profiles.role
   FROM profiles
  WHERE (profiles.id = ( SELECT auth.uid() AS uid))) = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text, 'accounting'::text, 'accounting_officer'::text])))
  with check ((( SELECT profiles.role
   FROM profiles
  WHERE (profiles.id = ( SELECT auth.uid() AS uid))) = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text, 'accounting'::text, 'accounting_officer'::text])));

create policy leave_cashouts_agm_all on public.leave_cashouts
  as permissive
  for all
  to public
  using (( SELECT is_agm() AS is_agm))
  with check (( SELECT is_agm() AS is_agm));

create policy leave_cashouts_hr_all on public.leave_cashouts
  as permissive
  for all
  to public
  using ((( SELECT profiles.role
   FROM profiles
  WHERE (profiles.id = ( SELECT auth.uid() AS uid))) = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text, 'accounting'::text, 'accounting_officer'::text])))
  with check ((( SELECT profiles.role
   FROM profiles
  WHERE (profiles.id = ( SELECT auth.uid() AS uid))) = ANY (ARRAY['admin'::text, 'hr'::text, 'hr_admin'::text, 'accounting'::text, 'accounting_officer'::text])));

create policy logistics_day_assignments_all_authed on public.logistics_day_assignments
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.logistics_day_assignments
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy logistics_deliveries_all_authed on public.logistics_deliveries
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.logistics_deliveries
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy logistics_drivers_all_authed on public.logistics_drivers
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.logistics_drivers
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy mkt_campaigns_read on public.marketing_campaigns
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy mkt_campaigns_write on public.marketing_campaigns
  as permissive
  for all
  to authenticated
  using ((is_admin() OR is_manager()))
  with check ((is_admin() OR is_manager()));

create policy staff_only_lockout on public.marketing_campaigns
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy mkt_content_read on public.marketing_content
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy mkt_content_write on public.marketing_content
  as permissive
  for all
  to authenticated
  using ((is_admin() OR is_manager()))
  with check ((is_admin() OR is_manager()));

create policy staff_only_lockout on public.marketing_content
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy mca_all on public.marketing_content_activity
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.marketing_content_activity
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy mkt_metrics_read on public.marketing_metrics
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy mkt_metrics_write on public.marketing_metrics
  as permissive
  for all
  to authenticated
  using ((is_admin() OR is_manager()))
  with check ((is_admin() OR is_manager()));

create policy staff_only_lockout on public.marketing_metrics
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy marketing_resources_all on public.marketing_resources
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.marketing_resources
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy materials_library_read on public.materials_library
  as permissive
  for select
  to public
  using (is_staff());

create policy materials_library_write on public.materials_library
  as permissive
  for all
  to public
  using ((is_staff() AND (EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.deleted_at IS NULL) AND (p.role = ANY (ARRAY['admin'::text, 'purchasing'::text, 'purchasing_admin'::text, 'purchasing_personnel'::text])))))))
  with check ((is_staff() AND (EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.deleted_at IS NULL) AND (p.role = ANY (ARRAY['admin'::text, 'purchasing'::text, 'purchasing_admin'::text, 'purchasing_personnel'::text])))))));

create policy staff_only_lockout on public.month_end_close
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy notifications_all on public.notifications
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.notifications
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.office_item_log
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.office_items
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy oc_select on public.other_collections
  as permissive
  for select
  to authenticated
  using (is_staff());

create policy oc_write on public.other_collections
  as permissive
  for all
  to authenticated
  using ((( SELECT is_admin() AS is_admin) OR ( SELECT is_accounting() AS is_accounting) OR ( SELECT is_accounting_officer() AS is_accounting_officer)))
  with check ((( SELECT is_admin() AS is_admin) OR ( SELECT is_accounting() AS is_accounting) OR ( SELECT is_accounting_officer() AS is_accounting_officer)));

create policy packing_jobs_all_authed on public.packing_jobs
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.packing_jobs
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy packing_repl_all_authed on public.packing_replacements
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.packing_replacements
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy "pattern users read roles" on public.pattern_app_roles
  as permissive
  for select
  to authenticated
  using (can_use_patterns());

create policy "pattern users add grades" on public.pattern_grade_tables
  as permissive
  for insert
  to authenticated
  with check (can_use_patterns());

create policy "pattern users delete grades" on public.pattern_grade_tables
  as permissive
  for delete
  to authenticated
  using (can_use_patterns());

create policy "pattern users edit grades" on public.pattern_grade_tables
  as permissive
  for update
  to authenticated
  using (can_use_patterns())
  with check (can_use_patterns());

create policy "pattern users read grades" on public.pattern_grade_tables
  as permissive
  for select
  to authenticated
  using (can_use_patterns());

create policy "pattern users add markers" on public.pattern_markers
  as permissive
  for insert
  to authenticated
  with check (can_use_patterns());

create policy "pattern users delete markers" on public.pattern_markers
  as permissive
  for delete
  to authenticated
  using (can_use_patterns());

create policy "pattern users edit markers" on public.pattern_markers
  as permissive
  for update
  to authenticated
  using (can_use_patterns())
  with check (can_use_patterns());

create policy "pattern users read markers" on public.pattern_markers
  as permissive
  for select
  to authenticated
  using (can_use_patterns());

create policy "pattern users add pieces" on public.pattern_pieces
  as permissive
  for insert
  to authenticated
  with check (can_use_patterns());

create policy "pattern users delete pieces" on public.pattern_pieces
  as permissive
  for delete
  to authenticated
  using (can_use_patterns());

create policy "pattern users edit pieces" on public.pattern_pieces
  as permissive
  for update
  to authenticated
  using (can_use_patterns())
  with check (can_use_patterns());

create policy "pattern users read pieces" on public.pattern_pieces
  as permissive
  for select
  to authenticated
  using (can_use_patterns());

create policy pattern_tasks_all on public.pattern_tasks
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.pattern_tasks
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy pattern_worklist_all on public.pattern_worklist
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.pattern_worklist
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy patterns_all on public.patterns
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.patterns
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy pc_read on public.payment_channels
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy pc_staff_write on public.payment_channels
  as permissive
  for all
  to public
  using (is_staff())
  with check (is_staff());

create policy payroll_config_payroll_write on public.payroll_config
  as permissive
  for all
  to authenticated
  using (( SELECT is_payroll_staff() AS is_payroll_staff))
  with check (( SELECT is_payroll_staff() AS is_payroll_staff));

create policy payroll_config_staff_read on public.payroll_config
  as permissive
  for select
  to authenticated
  using (( SELECT is_staff() AS is_staff));

create policy payroll_entries_all on public.payroll_entries
  as permissive
  for all
  to authenticated
  using (can_access_payroll())
  with check (can_access_payroll());

create policy staff_only_lockout on public.payroll_entries
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy payroll_garments_all on public.payroll_garments
  as permissive
  for all
  to authenticated
  using (can_access_payroll())
  with check (can_access_payroll());

create policy staff_only_lockout on public.payroll_garments
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy payroll_items_own_read on public.payroll_items
  as permissive
  for select
  to authenticated
  using ((employee_id IN ( SELECT my_employee_ids() AS my_employee_ids)));

create policy payroll_items_payroll_staff on public.payroll_items
  as permissive
  for all
  to authenticated
  using (( SELECT is_payroll_staff() AS is_payroll_staff))
  with check (( SELECT is_payroll_staff() AS is_payroll_staff));

create policy payroll_payouts_read on public.payroll_payouts
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy payroll_payouts_write on public.payroll_payouts
  as permissive
  for all
  to authenticated
  using ((EXISTS ( SELECT 1
   FROM profiles
  WHERE ((profiles.id = ( SELECT auth.uid() AS uid)) AND (profiles.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'accounting_officer'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles
  WHERE ((profiles.id = ( SELECT auth.uid() AS uid)) AND (profiles.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'accounting_officer'::text]))))));

create policy staff_only_lockout on public.payroll_payouts
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy payroll_runs_own_read on public.payroll_runs
  as permissive
  for select
  to authenticated
  using ((EXISTS ( SELECT 1
   FROM payroll_items i
  WHERE ((i.run_id = payroll_runs.id) AND (i.employee_id IN ( SELECT my_employee_ids() AS my_employee_ids))))));

create policy payroll_runs_payroll_staff on public.payroll_runs
  as permissive
  for all
  to authenticated
  using (( SELECT is_payroll_staff() AS is_payroll_staff))
  with check (( SELECT is_payroll_staff() AS is_payroll_staff));

create policy payroll_settings_all on public.payroll_settings
  as permissive
  for all
  to authenticated
  using (can_access_payroll())
  with check (can_access_payroll());

create policy staff_only_lockout on public.payroll_settings
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy payroll_sewers_all on public.payroll_sewers
  as permissive
  for all
  to authenticated
  using (can_access_payroll())
  with check (can_access_payroll());

create policy staff_only_lockout on public.payroll_sewers
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy payroll_tax_tables_payroll_write on public.payroll_tax_tables
  as permissive
  for all
  to authenticated
  using (( SELECT is_payroll_staff() AS is_payroll_staff))
  with check (( SELECT is_payroll_staff() AS is_payroll_staff));

create policy payroll_tax_tables_staff_read on public.payroll_tax_tables
  as permissive
  for select
  to authenticated
  using (( SELECT is_staff() AS is_staff));

create policy pci_staff_all on public.pending_client_invites
  as permissive
  for all
  to public
  using (is_staff())
  with check (is_staff());

create policy pending_invites_delete on public.pending_invites
  as permissive
  for delete
  to authenticated
  using (is_admin());

create policy pending_invites_insert on public.pending_invites
  as permissive
  for insert
  to authenticated
  with check (is_admin());

create policy pending_invites_select on public.pending_invites
  as permissive
  for select
  to authenticated
  using (is_admin());

create policy pending_invites_update on public.pending_invites
  as permissive
  for update
  to authenticated
  using (is_admin())
  with check (is_admin());

create policy staff_only_lockout on public.pending_invites
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy personal_notes_own on public.personal_notes
  as permissive
  for all
  to public
  using ((user_id = ( SELECT auth.uid() AS uid)))
  with check ((user_id = ( SELECT auth.uid() AS uid)));

create policy staff_only_lockout on public.personal_notes
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy personal_tasks_own on public.personal_tasks
  as permissive
  for all
  to public
  using ((user_id = ( SELECT auth.uid() AS uid)))
  with check ((user_id = ( SELECT auth.uid() AS uid)));

create policy staff_only_lockout on public.personal_tasks
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy pcr_all on public.petty_cash_replenishments
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.petty_cash_replenishments
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy ph_holidays_staff_lockout on public.ph_holidays
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy pr_activity_all_authed on public.pr_activity
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.pr_activity
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy pricing_items_all on public.pricing_items
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.pricing_items
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy printing_jobs_all on public.printing_jobs
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.printing_jobs
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy pol_all_authed on public.process_output_logs
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.process_output_logs
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy process_worklist_all on public.process_worklist
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.process_worklist
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy production_jobs_all on public.production_jobs
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.production_jobs
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy production_plan_entries_all on public.production_plan_entries
  as permissive
  for all
  to authenticated
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.production_plan_entries
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy production_reports_rw on public.production_reports
  as permissive
  for all
  to authenticated
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'agm'::text, 'production'::text, 'production_supervisor'::text, 'production_assistant'::text, 'sewing_lead'::text, 'cutting_dept'::text, 'pattern_maker'::text, 'manager'::text, 'assistant'::text, 'sales_representative'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'agm'::text, 'production'::text, 'production_supervisor'::text, 'production_assistant'::text, 'sewing_lead'::text, 'cutting_dept'::text, 'pattern_maker'::text, 'manager'::text, 'assistant'::text, 'sales_representative'::text]))))));

create policy profiles_select on public.profiles
  as permissive
  for select
  to authenticated
  using (true);

create policy profiles_update on public.profiles
  as permissive
  for update
  to authenticated
  using (((id = ( SELECT auth.uid() AS uid)) OR is_admin()))
  with check (((id = ( SELECT auth.uid() AS uid)) OR is_admin()));

create policy staff_only_lockout on public.profiles
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy purchase_orders_all on public.purchase_orders
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.purchase_orders
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy purchase_requests_all on public.purchase_requests
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.purchase_requests
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy purchasing_reports_rw on public.purchasing_reports
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'agm'::text, 'purchasing'::text, 'purchasing_admin'::text, 'purchasing_personnel'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'agm'::text, 'purchasing'::text, 'purchasing_admin'::text, 'purchasing_personnel'::text]))))));

create policy pur_res_all_authed on public.purchasing_resources
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.purchasing_resources
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy qc_batches_all_authed on public.qc_batches
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.qc_batches
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy qc_reports_all on public.qc_reports
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.qc_reports
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy replacement_requests_all on public.replacement_requests
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.replacement_requests
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy rfps_all_authed on public.rfps
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.rfps
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sc_read_authed on public.sales_commissions
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy sc_write_admin_acct on public.sales_commissions
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text]))))));

create policy staff_only_lockout on public.sales_commissions
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy smm_admin_read on public.sales_manager_monthly
  as permissive
  for select
  to authenticated
  using (( SELECT is_admin() AS is_admin));

create policy smm_admin_write on public.sales_manager_monthly
  as permissive
  for all
  to authenticated
  using (( SELECT is_admin() AS is_admin))
  with check (( SELECT is_admin() AS is_admin));

create policy soa_read_authed on public.sales_order_activity
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy soa_write_authed on public.sales_order_activity
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.sales_order_activity
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy so_payments_all_authed on public.sales_order_payments
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.sales_order_payments
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sales_orders_all_authed on public.sales_orders
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.sales_orders
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sales_reports_rw on public.sales_reports
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'agm'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'agm'::text]))))));

create policy sales_resources_delete on public.sales_resources
  as permissive
  for delete
  to authenticated
  using (
CASE
    WHEN (category = 'pricelist'::text) THEN is_admin()
    ELSE (is_admin() OR is_manager() OR is_assistant())
END);

create policy sales_resources_insert on public.sales_resources
  as permissive
  for insert
  to authenticated
  with check (
CASE
    WHEN (category = 'pricelist'::text) THEN is_admin()
    ELSE (is_admin() OR is_manager() OR is_assistant())
END);

create policy sales_resources_read on public.sales_resources
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy sales_resources_update on public.sales_resources
  as permissive
  for update
  to authenticated
  using (
CASE
    WHEN (category = 'pricelist'::text) THEN is_admin()
    ELSE (is_admin() OR is_manager() OR is_assistant())
END)
  with check (
CASE
    WHEN (category = 'pricelist'::text) THEN is_admin()
    ELSE (is_admin() OR is_manager() OR is_assistant())
END);

create policy staff_only_lockout on public.sales_resources
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sales_targets_read on public.sales_targets
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy sales_targets_write on public.sales_targets
  as permissive
  for all
  to public
  using (is_admin())
  with check (is_admin());

create policy staff_only_lockout on public.sales_targets
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sales_tickets_all on public.sales_tickets
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.sales_tickets
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sampling_jobs_all on public.sampling_jobs
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.sampling_jobs
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy "pattern users add stations" on public.scanner_stations
  as permissive
  for insert
  to authenticated
  with check (can_use_patterns());

create policy "pattern users edit stations" on public.scanner_stations
  as permissive
  for update
  to authenticated
  using (can_use_patterns())
  with check (can_use_patterns());

create policy "pattern users read stations" on public.scanner_stations
  as permissive
  for select
  to authenticated
  using (can_use_patterns());

create policy sewing_jobs_all_authed on public.sewing_jobs
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.sewing_jobs
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sewing_repl_all_authed on public.sewing_replacements
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.sewing_replacements
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy size_charts_all on public.size_charts
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.size_charts
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sorting_batches_all_authed on public.sorting_batches
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.sorting_batches
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sourcing_checklist_all on public.sourcing_checklist
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.sourcing_checklist
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sourcing_itinerary_all on public.sourcing_itinerary
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.sourcing_itinerary
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy sourcing_leads_all on public.sourcing_leads
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.sourcing_leads
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.stock_movements
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy stock_movements_all on public.stock_movements
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.styles
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy styles_all on public.styles
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy subcon_assign_staff_all on public.subcon_assignments
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subcon_cut_payroll_batches_staff_lockout on public.subcon_cut_payroll_batches
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subcon_cut_payroll_queue_staff_lockout on public.subcon_cut_payroll_queue
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.subcon_edit_log
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subcon_edit_log_all on public.subcon_edit_log
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy subcon_legacy_paid_staff_lockout on public.subcon_legacy_paid
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.subcon_payroll_batches
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.subcon_payroll_items
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subcon_read_authed_subcon_payroll_items on public.subcon_payroll_items
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy subcon_write_team_subcon_payroll_items on public.subcon_payroll_items
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))));

create policy staff_only_lockout on public.subcon_payroll_queue
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.subcon_payrolls
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subcon_read_authed_subcon_payrolls on public.subcon_payrolls
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy subcon_write_team_subcon_payrolls on public.subcon_payrolls
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))));

create policy staff_only_lockout on public.subcon_projects
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subcon_proj_read_authed on public.subcon_projects
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy subcon_proj_write_team on public.subcon_projects
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))));

create policy staff_only_lockout on public.subcon_returns
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subcon_read_authed_subcon_returns on public.subcon_returns
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy subcon_write_team_subcon_returns on public.subcon_returns
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))));

create policy staff_only_lockout on public.subcon_sends
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subcon_read_authed_subcon_sends on public.subcon_sends
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy subcon_write_team_subcon_sends on public.subcon_sends
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))));

create policy staff_only_lockout on public.subcon_tasks
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.subcons
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subcon_read_authed_subcons on public.subcons
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy subcon_write_team_subcons on public.subcons
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'accounting'::text, 'production_supervisor'::text, 'purchasing'::text, 'purchasing_admin'::text]))))));

create policy subli_cut_assignments_staff_lockout on public.subli_cut_assignments
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subli_cut_payroll_batches_staff_lockout on public.subli_cut_payroll_batches
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy subli_cut_payroll_queue_staff_lockout on public.subli_cut_payroll_queue
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy supplier_returns_insert on public.supplier_returns
  as permissive
  for insert
  to public
  with check (is_staff());

create policy supplier_returns_select on public.supplier_returns
  as permissive
  for select
  to public
  using (is_staff());

create policy supplier_returns_update on public.supplier_returns
  as permissive
  for update
  to public
  using (is_staff())
  with check (is_staff());

create policy staff_only_lockout on public.suppliers
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy suppliers_all on public.suppliers
  as permissive
  for all
  to authenticated
  using (true)
  with check (true);

create policy staff_only_lockout on public.techpack_snapshots
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy techpack_snapshots_all on public.techpack_snapshots
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.toolbox_initiatives
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.toolbox_meeting_activity
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.toolbox_meetings
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy staff_only_lockout on public.training_lessons
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy training_lessons_all on public.training_lessons
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.training_modules
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy training_modules_all on public.training_modules
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.training_participants
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy training_participants_all on public.training_participants
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.training_progress
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy training_progress_all on public.training_progress
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy staff_only_lockout on public.transmittal_items
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy trn_items_read_authed on public.transmittal_items
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy trn_items_write_team on public.transmittal_items
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'manager'::text, 'assistant'::text, 'sales_assistant'::text, 'sales_representative'::text, 'production_supervisor'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'manager'::text, 'assistant'::text, 'sales_assistant'::text, 'sales_representative'::text, 'production_supervisor'::text]))))));

create policy staff_only_lockout on public.transmittals
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy trn_read_authed on public.transmittals
  as permissive
  for select
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy trn_write_team on public.transmittals
  as permissive
  for all
  to public
  using ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'manager'::text, 'assistant'::text, 'sales_assistant'::text, 'sales_representative'::text, 'production_supervisor'::text]))))))
  with check ((EXISTS ( SELECT 1
   FROM profiles p
  WHERE ((p.id = ( SELECT auth.uid() AS uid)) AND (p.role = ANY (ARRAY['admin'::text, 'manager'::text, 'assistant'::text, 'sales_assistant'::text, 'sales_representative'::text, 'production_supervisor'::text]))))));

create policy staff_only_lockout on public.trip_ticket_gas
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy trip_ticket_gas_all on public.trip_ticket_gas
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.trip_ticket_stops
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy trip_ticket_stops_all on public.trip_ticket_stops
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.trip_tickets
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy trip_tickets_all on public.trip_tickets
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.vehicles
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy vehicles_all on public.vehicles
  as permissive
  for all
  to public
  using (true)
  with check (true);

create policy staff_only_lockout on public.vouchers
  as restrictive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));

create policy vouchers_all_authed on public.vouchers
  as permissive
  for all
  to public
  using ((( SELECT auth.uid() AS uid) IS NOT NULL))
  with check ((( SELECT auth.uid() AS uid) IS NOT NULL));

create policy work_schedules_staff_lockout on public.work_schedules
  as permissive
  for all
  to public
  using (( SELECT is_staff() AS is_staff))
  with check (( SELECT is_staff() AS is_staff));


-- ==========================================================================
-- Storage buckets (3)
-- ==========================================================================

insert into storage.buckets (id, name, public) values ('Attachments', 'Attachments', false) on conflict (id) do nothing;
insert into storage.buckets (id, name, public) values ('client-uploads', 'client-uploads', false) on conflict (id) do nothing;
insert into storage.buckets (id, name, public) values ('pattern-photos', 'pattern-photos', false) on conflict (id) do nothing;


-- ==========================================================================
-- Row level security policies: storage (file uploads) (12)
-- ==========================================================================

create policy client_uploads_delete on storage.objects
  as permissive
  for delete
  to authenticated
  using (((bucket_id = 'client-uploads'::text) AND (is_staff() OR ((storage.foldername(name))[1] = (my_client_id())::text))));

create policy client_uploads_insert on storage.objects
  as permissive
  for insert
  to authenticated
  with check (((bucket_id = 'client-uploads'::text) AND (is_staff() OR ((storage.foldername(name))[1] = (my_client_id())::text))));

create policy client_uploads_select on storage.objects
  as permissive
  for select
  to authenticated
  using (((bucket_id = 'client-uploads'::text) AND (is_staff() OR ((storage.foldername(name))[1] = (my_client_id())::text))));

create policy client_uploads_update on storage.objects
  as permissive
  for update
  to authenticated
  using (((bucket_id = 'client-uploads'::text) AND (is_staff() OR ((storage.foldername(name))[1] = (my_client_id())::text))));

create policy "pattern users add photos" on storage.objects
  as permissive
  for insert
  to authenticated
  with check (((bucket_id = 'pattern-photos'::text) AND can_use_patterns()));

create policy "pattern users delete photos" on storage.objects
  as permissive
  for delete
  to authenticated
  using (((bucket_id = 'pattern-photos'::text) AND can_use_patterns()));

create policy "pattern users read photos" on storage.objects
  as permissive
  for select
  to authenticated
  using (((bucket_id = 'pattern-photos'::text) AND can_use_patterns()));

create policy "pattern users replace photos" on storage.objects
  as permissive
  for update
  to authenticated
  using (((bucket_id = 'pattern-photos'::text) AND can_use_patterns()));

create policy "steeze delete attachments" on storage.objects
  as permissive
  for delete
  to authenticated
  using (((bucket_id = 'Attachments'::text) AND is_staff()));

create policy "steeze read attachments" on storage.objects
  as permissive
  for select
  to authenticated
  using (((bucket_id = 'Attachments'::text) AND is_staff()));

create policy "steeze update attachments" on storage.objects
  as permissive
  for update
  to authenticated
  using (((bucket_id = 'Attachments'::text) AND is_staff()))
  with check (((bucket_id = 'Attachments'::text) AND is_staff()));

create policy "steeze upload attachments" on storage.objects
  as permissive
  for insert
  to authenticated
  with check (((bucket_id = 'Attachments'::text) AND is_staff()));


-- ==========================================================================
-- Realtime: tables that broadcast live changes (10)
-- ==========================================================================

alter publication supabase_realtime add table public.chat_channel_members;
alter publication supabase_realtime add table public.chat_channels;
alter publication supabase_realtime add table public.chat_message_reactions;
alter publication supabase_realtime add table public.chat_messages;
alter publication supabase_realtime add table public.dept_job_activity;
alter publication supabase_realtime add table public.hr_memos;
alter publication supabase_realtime add table public.lead_activity;
alter publication supabase_realtime add table public.marketing_content_activity;
alter publication supabase_realtime add table public.notifications;
alter publication supabase_realtime add table public.sales_order_activity;

-- ===== Applied 2026-12-05: migrations/20261205_lock_attendance_loans_and_payroll_approval.sql =====
create or replace function public.is_attendance_staff()
 returns boolean language sql stable security definer set search_path to 'public' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and deleted_at is null
                 and role in ('admin','agm','accounting','accounting_officer','hr','hr_admin','production_supervisor'))
$$;
create or replace function public.is_approver_of(emp uuid)
 returns boolean language sql stable security definer set search_path to 'public' as $$
  select exists (select 1 from public.employees e where e.id = emp
                 and (e.approver_1_id = auth.uid() or e.approver_2_id = auth.uid()))
$$;
revoke execute on function public.is_attendance_staff() from public, anon;
revoke execute on function public.is_approver_of(uuid) from public, anon;
grant execute on function public.is_attendance_staff() to authenticated;
grant execute on function public.is_approver_of(uuid) to authenticated;

-- dtr_days
drop policy if exists dtr_days_staff_lockout on public.dtr_days;
create policy dtr_days_read on public.dtr_days for select to authenticated
  using ((select public.is_attendance_staff()) or employee_id in (select public.my_employee_ids()) or public.is_approver_of(employee_id));
create policy dtr_days_write on public.dtr_days for all to authenticated
  using ((select public.is_attendance_staff()) or public.is_approver_of(employee_id))
  with check ((select public.is_attendance_staff()) or public.is_approver_of(employee_id));

-- attendance_filings
drop policy if exists attendance_filings_staff_lockout on public.attendance_filings;
create policy attendance_filings_read on public.attendance_filings for select to authenticated
  using ((select public.is_attendance_staff()) or employee_id in (select public.my_employee_ids()) or public.is_approver_of(employee_id));
create policy attendance_filings_manage on public.attendance_filings for all to authenticated
  using ((select public.is_attendance_staff()) or public.is_approver_of(employee_id))
  with check ((select public.is_attendance_staff()) or public.is_approver_of(employee_id));
create policy attendance_filings_own_insert on public.attendance_filings for insert to authenticated
  with check (employee_id in (select public.my_employee_ids()) and coalesce(status,'pending') = 'pending');
create policy attendance_filings_own_pending on public.attendance_filings for update to authenticated
  using (employee_id in (select public.my_employee_ids()) and coalesce(status,'pending') = 'pending')
  with check (employee_id in (select public.my_employee_ids()) and coalesce(status,'pending') = 'pending');

-- attendance_punches
drop policy if exists attendance_punches_staff_lockout on public.attendance_punches;
create policy attendance_punches_attendance_staff on public.attendance_punches for all to authenticated
  using ((select public.is_attendance_staff())) with check ((select public.is_attendance_staff()));

-- employee_loans + installments
drop policy if exists emp_loans_all_authed on public.employee_loans;
create policy employee_loans_payroll_staff on public.employee_loans for all to authenticated
  using ((select public.is_payroll_staff())) with check ((select public.is_payroll_staff()));
create policy employee_loans_own_read on public.employee_loans for select to authenticated
  using (employee_id in (select public.my_employee_ids()));
drop policy if exists emp_loan_inst_all_authed on public.employee_loan_installments;
create policy employee_loan_inst_payroll_staff on public.employee_loan_installments for all to authenticated
  using ((select public.is_payroll_staff())) with check ((select public.is_payroll_staff()));
create policy employee_loan_inst_own_read on public.employee_loan_installments for select to authenticated
  using (exists (select 1 from public.employee_loans l where l.id = employee_loan_installments.loan_id
                 and l.employee_id in (select public.my_employee_ids())));

-- payroll_runs: who may review / approve
create or replace function public.payroll_run_status_guard()
 returns trigger language plpgsql security definer set search_path to 'public' as $$
declare r text;
begin
  select coalesce(role,'') into r from public.profiles where id = auth.uid() and deleted_at is null;
  r := coalesce(r,'');
  if auth.uid() is null then return new; end if; -- service key / SQL editor
  -- Accounting still stamps bank file / payslip release on approved runs; only the
  -- status and totals of an approved run are locked to admin / AGM.
  if old.status = 'approved' and r not in ('admin','agm')
     and (new.status is distinct from old.status or new.totals is distinct from old.totals) then
    raise exception 'Only admin or the AGM can change an approved payroll run';
  end if;
  if new.status is distinct from old.status then
    if new.status = 'approved' and r not in ('admin','agm') then
      raise exception 'Only admin or the AGM can approve a payroll run';
    end if;
    if new.status = 'reviewed' and r not in ('admin','accounting','accounting_officer') then
      raise exception 'Only Accounting can mark a payroll run reviewed';
    end if;
  end if;
  return new;
end $$;
drop trigger if exists trg_payroll_run_status_guard on public.payroll_runs;
create trigger trg_payroll_run_status_guard before update on public.payroll_runs
  for each row execute function public.payroll_run_status_guard();

-- ── 20261205_dashboard_time_in_out.sql (applied 2026-12-05) ──
create or replace function public.dash_clock_allowed(emp uuid)
 returns boolean language sql stable security definer set search_path to 'public' as $$
  select coalesce((select case value->>'mode'
                            when 'all' then true
                            when 'selected' then (value->'employee_ids') ? emp::text
                            else false end
                   from public.payroll_config where key = 'dashboard_clock'), false)
$$;
revoke execute on function public.dash_clock_allowed(uuid) from public, anon;
grant execute on function public.dash_clock_allowed(uuid) to authenticated;

create policy attendance_punches_own_dashboard_insert on public.attendance_punches for insert to authenticated
  with check (employee_id in (select public.my_employee_ids())
              and source = 'dashboard'
              and punch_ts between now() - interval '5 minutes' and now() + interval '5 minutes'
              and public.dash_clock_allowed(employee_id));
create policy attendance_punches_own_read on public.attendance_punches for select to authenticated
  using (employee_id in (select public.my_employee_ids()));


-- ── migrations/20261206_import_shipments.sql (applied 2026-12-06): China imports ──


alter table public.purchase_orders
  add column if not exists is_import boolean not null default false,
  add column if not exists card_holder_id uuid references public.profiles(id) on delete set null,
  add column if not exists reimburse_rfp_id uuid references public.rfps(id) on delete set null;

create table if not exists public.import_shipments (
  id uuid primary key default gen_random_uuid(),
  number text,
  forwarder_id uuid references public.suppliers(id) on delete set null,
  tracking_no text default ''::text,
  mode text default 'sea'::text,              -- sea | air | courier
  status text not null default 'ordered'::text, -- ordered | shipped | arrived | delivered | cancelled
  po_ids uuid[] not null default '{}'::uuid[],
  ship_date date,
  eta date,
  arrived_at date,
  delivered_at date,
  cartons integer,
  weight_kg numeric,
  cbm numeric,
  freight_cost numeric not null default 0,
  freight_paid_by uuid references public.profiles(id) on delete set null, -- owner card; null = company pays forwarder
  freight_rfp_id uuid references public.rfps(id) on delete set null,
  reimburse_rfp_id uuid references public.rfps(id) on delete set null,
  attachments jsonb not null default '[]'::jsonb,
  notes text default ''::text,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now(),
  deleted_at timestamp with time zone,
  deleted_by uuid references public.profiles(id) on delete set null
);

create unique index if not exists import_shipments_number_key on public.import_shipments (number);
create index if not exists import_shipments_po_ids_idx on public.import_shipments using gin (po_ids);

create or replace function public.import_shipments_assign_number()
 returns trigger language plpgsql security definer set search_path to 'public' as $f$
declare v_month text; v_next int;
begin
  v_month := to_char((now() at time zone 'Asia/Manila')::date, 'YYYY-MM');
  perform pg_advisory_xact_lock(hashtext('import_shipments_number'));
  select coalesce(max((regexp_match(number, '-(\d+)$'))[1]::int), 0) + 1 into v_next
    from public.import_shipments where number like 'SHP-' || v_month || '-%';
  new.number := 'SHP-' || v_month || '-' || lpad(v_next::text, 3, '0');
  return new;
end; $f$;
revoke execute on function public.import_shipments_assign_number() from public, anon, authenticated;

create or replace function public.import_shipments_touch()
 returns trigger language plpgsql set search_path to 'public' as $f$
begin
  new.number := old.number;   -- number never changes
  new.updated_at := now();
  return new;
end; $f$;
revoke execute on function public.import_shipments_touch() from public, anon, authenticated;

drop trigger if exists trg_import_shipments_assign_number on public.import_shipments;
create trigger trg_import_shipments_assign_number before insert on public.import_shipments
  for each row execute function public.import_shipments_assign_number();
drop trigger if exists trg_import_shipments_touch on public.import_shipments;
create trigger trg_import_shipments_touch before update on public.import_shipments
  for each row execute function public.import_shipments_touch();

alter table public.import_shipments enable row level security;
create policy import_shipments_all on public.import_shipments
  as permissive for all to authenticated using (true) with check (true);
create policy staff_only_lockout on public.import_shipments
  as restrictive for all to public
  using ((select public.is_staff())) with check ((select public.is_staff()));

revoke all on public.import_shipments from anon;
grant select, insert, update, delete on public.import_shipments to authenticated;


-- ===== migrations/20261209_marketing_studio_phase1.sql (applied 2026-12-09, approved by kaira) =====

alter table public.marketing_content
  add column if not exists format text,
  add column if not exists script text,
  add column if not exists drive_url text,
  add column if not exists editor_id uuid references public.profiles(id) on delete set null,
  add column if not exists approved_by uuid references public.profiles(id) on delete set null,
  add column if not exists approved_at timestamp with time zone;

alter table public.marketing_content
  drop constraint if exists marketing_content_format_check;
alter table public.marketing_content
  add constraint marketing_content_format_check
  check (format is null or format in ('reel','carousel','story','post'));

create index if not exists idx_marketing_content_editor on public.marketing_content (editor_id);

drop policy if exists mkt_content_write on public.marketing_content;
create policy mkt_content_write on public.marketing_content
  as permissive for all to authenticated
  using ((select public.is_admin()) or (select public.is_manager())
         or exists (select 1 from public.profiles where id = (select auth.uid()) and role = 'video_editor'))
  with check ((select public.is_admin()) or (select public.is_manager())
         or exists (select 1 from public.profiles where id = (select auth.uid()) and role = 'video_editor'));

create or replace function public.marketing_content_guard_approval()
returns trigger
language plpgsql
security definer
set search_path to 'public'
as $$
begin
  -- Giving an approval needs an admin. Clearing one is allowed for anyone who
  -- can edit the post (the app clears it when a new cut replaces the approved reel).
  if new.approved_by is not null and (
       tg_op = 'INSERT'
       or new.approved_by is distinct from old.approved_by
       or new.approved_at is distinct from old.approved_at) then
    if not public.is_admin() then
      raise exception 'Only an admin can approve marketing content';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists marketing_content_guard_approval on public.marketing_content;
create trigger marketing_content_guard_approval
  before insert or update on public.marketing_content
  for each row execute function public.marketing_content_guard_approval();

-- 2026-12-14 subcon bank change tracking (migrations/20261214_subcon_bank_change_tracking.sql)
alter table only public.subcons add constraint subcons_bank_changed_by_fkey FOREIGN KEY (bank_changed_by) REFERENCES profiles(id) ON DELETE SET NULL;

create or replace function public.subcons_track_bank_change()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if (coalesce(new.bank_name,'') is distinct from coalesce(old.bank_name,'')
      or coalesce(new.bank_account_name,'') is distinct from coalesce(old.bank_account_name,'')
      or coalesce(new.bank_account_number,'') is distinct from coalesce(old.bank_account_number,''))
     and (coalesce(old.bank_name,'') <> '' or coalesce(old.bank_account_name,'') <> '' or coalesce(old.bank_account_number,'') <> '')
  then
    new.bank_changed_at := now();
    new.bank_changed_by := auth.uid();
    new.bank_prev := jsonb_build_object(
      'bank_name', old.bank_name,
      'bank_account_name', old.bank_account_name,
      'bank_account_number', old.bank_account_number);
  else
    -- the app can't fake or clear the stamp
    new.bank_changed_at := old.bank_changed_at;
    new.bank_changed_by := old.bank_changed_by;
    new.bank_prev := old.bank_prev;
  end if;
  return new;
end $$;

drop trigger if exists trg_subcons_track_bank_change on public.subcons;
create trigger trg_subcons_track_bank_change
  before update on public.subcons
  for each row execute function public.subcons_track_bank_change();
