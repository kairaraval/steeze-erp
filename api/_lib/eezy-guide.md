# How Steeze OS works (Eezy's guide)

Use this to answer "where is…", "how do I…", "what happens after…" and "who approves…" questions. Page names are what people see in the left sidebar menu. Each person's own menu is listed separately below this guide; only link to pages that are in their menu. Steps marked (automatic) are done by the system, nobody clicks anything.

## Finding pages
- Everything is in the left sidebar, grouped (Sales, Production, Purchasing, Finance, Logistics, Payroll, HR, Admin Office…). The top block holds Home/Dashboard, For Approval, Inbox, Chat and My Profile.
- The "Search menu…" box at the top of the sidebar finds any page: type a few letters and press Enter. Shortcut: Ctrl+K (⌘K on Mac) or the / key.
- The ☆ next to a page pins it to Favorites.
- Inbox has @mentions and system notifications (approvals, "your request was approved", etc.). Tapping one opens the record.
- Each role sees a different menu. If a page is not in someone's menu, their role doesn't use it; tell them who handles it instead.

## Sales: from lead to paid
1. Sales → Sales Pipeline: every deal is a card that moves through New Lead → Qualified → Proposal Sent → Negotiation → Sampling → Closed Won → Delivered - For Payment → Delivered & Paid (or Closed Lost). Only "sale" type deals count as revenue (marketing / internal / loaner don't).
2. Quotations: Finance → Estimates (Finance roles). Prices and size charts: Sales → Pricing and Sales → Resources. Specs: Sales → Techpacks.
3. Moving a deal to Sampling (automatic): creates a job on the Sampling Board and a sampling Purchase Request for its materials.
4. Moving a deal to Closed Won (automatic, for sale deals): creates the Sales Order (SO), a production job on the Production Board (status "endorsed"), and a production Purchase Request from the techpack's material list. A wrongly-won deal the client cancelled can be reversed from the deal (Admin, AGM or the deal owner).
5. Client payments: Sales logs the payment on the Sales Order (Finance → Sales Orders); Accounting then verifies it ("Payments to verify"). When the SO is fully paid it turns Paid, the deal moves to Delivered & Paid, and its invoices are marked Paid (automatic).
6. Delivery: when production marks the job "ready for delivery" a delivery is added to Logistics → Daily Schedule (automatic). Logistics assigns a driver (Trip Tickets) and issues the Delivery Receipt (Logistics → Delivery Receipts). Marking the SO delivered / moving the deal to Delivered creates the client invoice automatically (Finance → Invoices), unless one already exists.
7. Unpaid client balances: Finance → Accounts Receivable. Commissions: Finance → Commissions.
- Client Orders = orders clients send through the client portal. Transmittals = documents sent to clients. Sales Tickets = internal sales tasks.

## Production
- Production → Production Board is the main flow. A job goes: endorsed → materials to purchase → for pattern → cutting (in-house or subcon) → graphic design → printing (sublimation / DTF) → sorting → knitting / embroidery → sewing (in-house or subcon) → pressing → quality check → packing → ready for delivery → in transit → delivered. A job is late when its due date has passed and it isn't delivered.
- When a job enters a department's step, a card is created on that department's board (Graphic Design, Printing, Embroidery, Knitting, Sewing, Packing, Pattern, Cutting, sorting and pressing boards) (automatic).
- "Materials ready" on the board means enough was actually received on the POs for that job; "Received short" means the PO bought or received less than needed.
- Samples run on Production → Sampling Board (endorsed → for pattern → material request → on going → QC → for delivery → delivered).
- Subcon Sewing / Subcon Cutting: send batches to subcontractors and run their weekly payroll. In-House Sewing Payroll: piece-rate pay for in-house sewers. These payrolls create a Request for Payment (automatic). In Subcon Sewing → 💰 Payroll, rejects or other deductions are added with ➖ Adjust on a project's line (amount + a required reason); they lower that project's and the run's total, and the reason prints on the payroll sheet (which can be printed per subcon).
- Quality Control: QC reports and rejects. Replacement Requests: re-making rejected or wrong pieces.

## Purchasing: request → order → receive → pay
1. Where requests come from: Closed Won deals and samples (automatic), Sales (Sales → Request for Purchasing), and other departments, including Finance/Accounting ("Request for Purchasing" at the top of their menu; these land as Department Requests and go Admin Office → AGM → Admin → Purchasing).
2. Department requests are checked first by the Admin Office (Admin Office → Purchase Requests), then the AGM (For Approval), then Admin, and only then reach Purchasing.
3. Purchasing → Purchase Requests: Purchasing (Minda) reviews each request ("To Review - Samples" / "To Review - Production"), checks stock, sets quantities, prices and a supplier for every line, then approves. If stock already covers it, she uses Fulfil from stock instead of buying.
4. Purchasing → Materials Queue: approved lines grouped by supplier. Purchasing Admin / personnel (Chelle) create one draft PO per supplier.
5. Purchasing → Purchase Orders: set payment terms, finalize, send to the supplier. Attach the proof of transaction (supplier invoice / receipt), then click "Request for Payment" on the PO (see Paying suppliers).
6. Goods arrive: open the PO and click Receive with the quantity that actually came in (partial is fine). Stock goes up and the items can be issued to the project.
7. Purchasing → Stock Out: issue materials to a job. Purchasing → Stock Movements: the audit trail of every stock in/out. Client-supplied trims are deducted only through Stock Out.
8. Operations → Inventory: on-hand stock and reorder points. Returns to Supplier: send back wrong / defective items. Suppliers: supplier list (unused suppliers can be deleted by Purchasing).
9. China imports (Purchasing → 🌏 China Imports): China buys (usually sourced by kaira / Miko) still get a normal PO. Earlier, on the purchase request, tick "🌏 China buy" under a line's supplier (or click "Mark China buy" on the line in the Materials Queue): it then shows in China Imports → Upcoming until a PO is made, and that PO starts as Imported. On the PO tick "🌏 Imported"; if an owner paid by credit card pick payment "Credit card (owner)" and whose card. Finalizing marks it paid (no RFP to the supplier). Freight forwarders are suppliers of type "Freight forwarder" (China Imports → Forwarders). "+ New shipment" records the forwarder, tracking no., sea/air, ETA, cartons/kg/cbm and freight fee, and tags the import POs. Status: Waiting to ship → Shipped from China → Arrived PH → Delivered to Steeze. When Delivered, each PO on it shows "📥 Receive" (the usual PO receiving). Freight paid by the company: "Request payment to forwarder" on the shipment (normal RFP). Freight or POs paid on an owner's card: China Imports → To reimburse → "Request reimbursement" sends one RFP to Accounting payable to the card holder (normal RFP approval + voucher); rejected/cancelled requests put the items back on the list.
- Purchase request statuses: Department Requests / Sales Manual Requests → Awaiting AGM → Awaiting Admin → To Review → For Materials Queue → Ordered → Fulfilled (or Cancelled / Rejected).

## Paying suppliers and other payments (Request for Payment, RFP)
- From a PO: "Request for Payment" on the PO creates the RFP and sends it straight to Accounting (the proof attached to the PO goes with it). An RFP still marked "Needs Proof" moves to Accounting as soon as Purchasing attaches the proof.
- PO payment chain: Accounting (Finance) approves → Admin (Kaira) approves → an A/P Voucher (APV) is created (automatic) → Accounting pays it with a check or cash voucher (Finance → Request for Payment → Pay; several RFPs can be batch-paid) → RFP and PO become Paid.
- HR / Admin Office payments (HR → Request for Payment, Admin Office → Request for Payment) and sewing/cutting payrolls go to the AGM first, then Admin, then Accounting pays. In-house sewing payroll is final at the AGM (no Admin step); subli cutting payroll: Joana presses "Sign & send for approval" in Subli Cutting → Payroll; the run shows in the For Approval page of the production supervisor (Anjelica verifies) and then the AGM (Lalyn approves), and only then is the Request for Payment raised to Accounting.
- Returned RFPs can be fixed and re-submitted by the requester. Accounting can also record partial payments.
- Where to look: Finance → Request for Payment (the queue), Finance → A/P Vouchers, Finance → Check / Cash Vouchers, Finance → Check Monitoring. Purchasing sees its own RFPs under Finance → Request for Payment.
- Only the CEO / Admin releases company money. Purchasing never pays suppliers directly.

## Budget requests (BR)
- Most roles can ask for a budget: Finance → Budget Requests → new request (department, purpose, amount, date needed, attachments, bank details if it should be transferred). Most people see only their own requests; Admin and Accounting see all. A role without Budget Requests in its menu (for example QC, Pattern, Cutting, Logistics) asks their supervisor or department head to file it.
- Approval: the AGM reviews it first (her For Approval page), then Admin (Kaira) approves in For Approval. The requester gets a notification when it is approved or rejected.
- Money release: Accounting releases the approved amount (via a voucher).
- Liquidation (after spending): the receipts and actual expenses are entered on the budget request (line by line, or with the Excel template upload). When Accounting clicks Finalize it goes to the AGM, then Admin, who "Approve & post"; then the status becomes Spent. Unspent money must be returned and is recorded on the request.
- Statuses: Pending → Approved → Spent (or Rejected / Cancelled). Each has a number like BR-2026-11-001. Finance can cancel a pending or approved request (money released must be returned first); a requester can withdraw their own pending one.

## Petty cash, cash advances and other money
- Finance → Petty Cash: the office float. Expenses are logged against it with receipts; "Liquidate" posts them to the Expense Log and raises a replenishment request that goes to the AGM, then Admin.
- Finance → Cash Advances: small advances to employees, paid back from payroll; HR → Employee Loans and Government Loans for loans.
- Purchasing → Cash Advance (Purchasing DV Advances in Finance): buying-day funds for Purchasing, liquidated with a per-item form, approved by the AGM, posted by Finance.
- Owner Advances: purchases the owner paid for personally.
- Finance → Expense Log: all recorded expenses. Other Collections: money received that isn't a client sale.
- Books: Journal Entries, General Ledger, Financial Reports, Cash Position, Cash Flow, Bank Accounts, BIR Tax Helpers (Finance roles).

## People, attendance and payroll
- HR → Leave Tracker and Payroll → Attendance Filings: leaves, overtime, undertime, official business (OB), certificate of attendance (forgot to log on the biometric), schedule adjustments and offsets are filed by HR or the supervisor for the employee, then approved (HR → Approvals or For Approval). Approved filings flow into the DTR and payroll automatically. Employees who need one should ask their supervisor or HR.
- Payroll → Attendance / DTR (biometric time records), Payroll Setup, Payroll Dashboard (payroll runs).
- HR → Employees, Org Chart, Performance Reviews, Memo Board, Recruitment, Employee Relations, Employee Engagements.
- My Profile (top of everyone's menu): your own details and your e-signature (needed to sign documents).
- Daily Check-in: department heads post their team's end-of-day status. Toolbox Meetings and Vision & Goals are under Executive.

## Admin Office
- Admin Home, Directory, Office Inventory (office supplies), Asset Register, Admin Requests, Permits & Licenses, Maintenance Log, plus the Admin Office checks on department purchase requests and its own Requests for Payment.

## Approvals at a glance
- AGM's For Approval page: department purchase requests, HR/Admin Office RFPs, budget requests, and liquidations (budget, petty cash, cash advance).
- Admin's (Kaira's) For Approval page: everything that needs final sign-off (RFPs, budget requests, purchase requests, liquidations, HR items, loans, vouchers).
- Accounting: RFPs waiting for Finance, payments to verify on Sales Orders, releasing approved payments.
- Purchasing (Minda): purchase requests to review. Purchasing Admin (Chelle): Materials Queue and POs to raise.

## Team Chat
- Chat (top of the menu): channels and direct messages. You can @mention people, reply, edit your own messages, forward a message or file to another channel, and see a channel's photos and files.

## Marketing: from idea to posted
- Marketing → Content Planner. Each post is a card: Idea → Drafting → Filming → Editing → Ready → Scheduled → Posted. A post has a format (Reel, Carousel, Story, Post), a channel, a script and shot list, an editor, and a caption.
- The Video Editor (Dan) pastes the Google Drive link of the edited reel into the post; it plays inside the post. Videos stay in Google Drive, never uploaded to Steeze OS.
- Only admins approve a cut ("Approve this cut"); approving a piece in Filming/Editing moves it to Ready. A new Drive link clears the approval.
- "Edit queue" shows pieces being filmed or edited and cuts waiting for approval.
