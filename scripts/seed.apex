Boolean backdate = false;

List<Account> accts = [SELECT Id FROM Account LIMIT 5];
System.assert(!accts.isEmpty(), 'Create at least one Account first.');

String[] cats = new String[]{ 'Address Change', 'Cheque Book Request', 'Statement Copy', 'Card Block/Unblock', 'Nominee Update' };
String[] pris = new String[]{ 'Low', 'Medium', 'High', 'Urgent' };
String[] stats = new String[]{ 'New', 'In Progress', 'Waiting on Customer', 'Resolved', 'Closed' };
String[] branches = new String[]{ 'Central Branch', 'Riverside Branch', 'Airport Road Branch' };

List<Service_Request__c> recs = new List<Service_Request__c>();
for (Integer i = 0; i < 25; i++) {
    String status = stats[Math.mod(i + (i / 5), 5)];
    Service_Request__c r = new Service_Request__c(
        Customer__c = accts[Math.mod(i, accts.size())].Id,
        Category__c = cats[Math.mod(i, 5)],
        Priority__c = pris[Math.mod(i * 3, 4)],
        Status__c = status,
        Branch__c = branches[Math.mod(i, 3)],
        Description__c = 'Demo request ' + (i + 1) + ': ' + cats[Math.mod(i, 5)] + ' raised at the counter.'
    );
    if (status == 'Waiting on Customer') {
        r.Pending_Reason__c = 'Signed request form and ID proof';
    }
    if (status == 'Resolved' || status == 'Closed') {
        r.Resolution_Notes__c = 'Completed and confirmed with the customer.';
    }
    if (backdate) {
        r.put('CreatedDate', Datetime.now().addDays(-(Math.mod(i * 3, 14) + 1)));
    }
    recs.add(r);
}
insert recs;
System.debug('Created ' + recs.size() + ' Service Requests.');