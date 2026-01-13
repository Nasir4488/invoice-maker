# Dashboard Statistics - How They Work

## Overview
The dashboard calculates statistics by looping through all invoices and categorizing them based on their status and payment dates.

## Statistics Breakdown

### 1. **Total Revenue** 💰
**What it shows:** Sum of ALL invoices (regardless of status)

**How it works:**
- Loops through every invoice in the database
- Adds up the `total` or `amount` field from each invoice
- Includes: Draft, Sent, Pending, Paid, and Overdue invoices

**Example:**
```
Invoice 1: $1,000 (Paid)
Invoice 2: $2,500 (Pending)
Invoice 3: $1,750 (Draft)
Total Revenue = $5,250
```

---

### 2. **Paid Invoices** ✅
**What it shows:** 
- **Count:** Number of invoices with status = "paid"
- **Subtitle:** Total amount from all paid invoices

**How it works:**
- Counts invoices where `status == 'paid'`
- Sums the total amount of all paid invoices
- Shows both the count and total paid revenue

**Example:**
```
Paid Invoice 1: $1,000
Paid Invoice 2: $2,500
Paid Invoice 3: $500
Result: 3 paid invoices, Total: $4,000
```

---

### 3. **Pending Invoices** ⏳
**What it shows:** 
- **Count:** Number of invoices waiting for payment
- **Subtitle:** Shows overdue count if any exist

**How it works:**
- Counts invoices with status: `'sent'`, `'pending'`, or `'overdue'`
- Draft invoices are NOT counted as pending
- If there are overdue invoices, shows count in subtitle

**Status Categories:**
- ✅ **Sent:** Invoice sent to client, awaiting payment
- ⏳ **Pending:** Payment is expected
- ❌ **Overdue:** Payment is past due date
- 📝 **Draft:** Not sent yet (excluded from pending)

**Example:**
```
Sent Invoice: 2 invoices
Pending Invoice: 1 invoice
Overdue Invoice: 1 invoice
Result: 4 pending invoices, "1 overdue"
```

---

### 4. **Paid This Month** 📅
**What it shows:** Total amount from invoices paid in the current month

**How it works:**
1. Checks if invoice status is `'paid'`
2. Looks for `datePaid` field (when invoice was marked as paid)
3. If `datePaid` exists:
   - Converts to DateTime
   - Checks if it falls within current month (1st to last day)
4. If no `datePaid` but status is paid:
   - Falls back to `createdAt` date
   - Uses that as payment date

**Month Calculation:**
- Current month: January 1, 2024 00:00:00 to January 31, 2024 23:59:59
- Only counts invoices paid within this date range

**Example:**
```
Current Month: January 2024

Invoice 1: Paid on Jan 15, 2024 → $1,000 ✅ Counted
Invoice 2: Paid on Dec 30, 2023 → $2,500 ❌ Not counted (last month)
Invoice 3: Paid on Jan 20, 2024 → $750 ✅ Counted
Invoice 4: Paid on Feb 1, 2024 → $500 ❌ Not counted (next month)

Result: $1,750 (only Jan 15 and Jan 20 invoices)
```

---

## Data Flow

```
1. User creates invoice → Status: "draft"
   ↓
2. Invoice saved to Firebase with:
   - total: calculated amount
   - status: "draft" (default)
   - createdAt: timestamp
   ↓
3. User marks invoice as "paid" → 
   - status: "paid"
   - datePaid: current timestamp
   ↓
4. Dashboard calculates stats:
   - Loops through all invoices
   - Categorizes by status
   - Calculates totals and counts
   ↓
5. Statistics displayed in real-time
```

---

## Status Flow

```
Draft → Sent → Pending → Paid
                ↓
            Overdue (if past due date)
```

---

## Key Points

1. **Total Revenue** = ALL invoices (any status)
2. **Paid Invoices** = Only invoices with status "paid"
3. **Pending Invoices** = Sent + Pending + Overdue (NOT drafts)
4. **Paid This Month** = Only paid invoices with datePaid in current month

---

## How to Mark Invoice as Paid

Use the `updateInvoiceStatus()` method:

```dart
await firebaseController.updateInvoiceStatus(
  invoiceId: 'invoice-123',
  status: 'paid',
  datePaid: DateTime.now(), // Optional, defaults to now
);
```

This will:
- Update status to "paid"
- Set datePaid to current date/time
- Automatically update dashboard statistics

