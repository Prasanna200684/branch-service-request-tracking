# Branch Service Request Tracking

Salesforce app for Meridian National Bank branch staff to log, assign and track counter service requests (address change, cheque book, statement copy, card block/unblock, nominee update).

Everything here is plain metadata. Nothing touches an org until you deploy it. Use a Developer Edition org or sandbox, never production.

## What is in the package

| Component | Files |
|---|---|
| Custom object `Service_Request__c` (auto number `SR-{0000}`, history, reports, activities) | `objects/Service_Request__c/` |
| 13 fields incl. formulas `Age_Days__c` and `Is_Aged__c` | `objects/Service_Request__c/fields/` |
| 5 validation rules (VR1 to VR5) | `objects/Service_Request__c/validationRules/` |
| 3 list views, 1 compact layout | `listViews/`, `compactLayouts/` |
| 3 queues (Card Services, Account Services, General Branch) | `queues/` |
| Tab, Lightning app `Branch Service Desk` | `tabs/`, `applications/` |
| Path on Status, plus Path setting | `pathAssistants/`, `settings/` |
| Flow 1: assign queue + set dates (before-save) | `flows/Service_Request_Assign_And_Set_Dates` |
| Flow 2: notifications (after-save) | `flows/Service_Request_Notifications` |
| Permission sets `Branch Staff` and `Branch Manager` | `permissionsets/` |
| Sample data script | `scripts/seed.apex` |

Both flows deploy as **Draft** so you can run Debug before activating.

## Deploy

```bash
sf org login web --alias meridian-dev
sf project deploy start --dry-run --target-org meridian-dev   # validate only, changes nothing
sf project deploy start --target-org meridian-dev             # real deploy
```

If the dry run reports errors, fix or send them to me before the real deploy. Errors usually come from the flow, path or app files.

## Manual steps after deploy

1. **Queue members.** Setup > Queues: add yourself and a couple of test users to each queue.
2. **Permission sets.** Assign `Branch Staff` and `Branch Manager` to your test users (and yourself).
3. **Path on the record page.** Open a Service Request record > gear icon > Edit Page > drag the **Path** component to the top > Save > Activate (Org Default).
4. **Page layout** (optional polish). Group fields into Request Details, Status & Resolution, System Information.
5. **Debug and activate both flows.** Setup > Flows > open each > Debug (with a record) > Activate.
   - Flow 2 emails go to the `Customer Email` field. In a Developer org use your own address.
6. **Load sample data.** `sf apex run --file scripts/seed.apex --target-org meridian-dev`. For backdated records, enable "Set Audit Fields upon Record Creation" first (see the script header), or set `backdate = false`.
7. **Reports.** Reports tab > New Report > report type **Service Requests** > save into a new folder `Branch Service Reports`:
   - *Requests by Status*: Summary, group by Status
   - *Requests by Category*: Summary, group by Category
   - *Requests by Owner*: Summary, group rows by Owner, columns by Status (matrix)
   - *Aged Open Requests*: Tabular, filter `Is Aged equals True`, sort by Age (Days) descending
8. **Dashboard `Branch Operations`.** Dashboards tab > New Dashboard, add: donut (Status), bar (Category), stacked bar (Owner), table (Aged Open Requests, top 10), metric (count of open requests). Set "View dashboard as" to a manager or the running user.

## Test checklist (screenshot each)

| # | Test | Expected |
|---|---|---|
| 1 | Create a Card Block/Unblock request with a description | Owner = Card Services Queue |
| 2 | Create an Address Change request | Owner = Account Services Queue |
| 3 | Create a Cheque Book Request | Owner = General Branch Queue |
| 4 | Set Status to In Progress, then Resolved with no notes | VR1 blocks it |
| 5 | Set Status to Waiting on Customer with no reason | VR2 blocks it |
| 6 | Create a request, go New to Resolved directly | VR5 blocks it |
| 7 | Create a Card request with no description | VR4 blocks it |
| 8 | Resolve with notes | Resolved Date set; email sent if Customer Email filled (after Flow 2 is active) |
| 9 | Close a resolved request, then try to change its status | VR3 blocks it |
| 10 | Aged Requests list view and the dashboard | Show backdated open records |

## Design notes and known behaviour

- **Owner on create is always set by the flow** from the category. A user-picked owner on a new record is overridden. Change the owner afterwards to reassign.
- **Resolved Date and Closed Date are not editable** by staff and are set only by Flow 1. Neither field is required, so saves are never blocked by them.
- **Closing a request that was never resolved** also fills Resolved Date, so `Age (Days)` stays correct.
- **Moving a resolved request back to an open status** clears Resolved Date.
- **Flow 2 sends one email per save** (waiting, resolved or new owner, in that priority). If a single save changes both status and owner, only the status email is sent.
- **Is Aged** means open (not Resolved or Closed) and older than 3 days. Change the number in `Is_Aged__c` to adjust the threshold.
- **Customer** is a lookup to Account. If your org uses Person Accounts, it works the same way.
- **Org-wide default** is Public Read/Write so queue members can see requests. Tighten in a real rollout.
- Tab icon is a placeholder (Custom1). Change it under Setup > Tabs.
