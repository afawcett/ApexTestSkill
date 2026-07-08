# Test Method Patterns

## Rules

- Every test method runs as the **correct persona** for that scenario.
- Keep **setup queries, the act, and assertions** inside `System.runAs` so SOQL, DML, sharing, and `UserInfo.getUserId()` match the persona.
- Place `Test.startTest()` / `Test.stopTest()` **inside** `runAs`.

## Happy-path structure

```apex
@IsTest
static void doOperation_asAuthorisedUser() {
    User appUser = getTestAppUser();
    System.runAs(appUser) {
        // Given setup data visible to this persona
        Transaction__c txn = [
            SELECT Id FROM Transaction__c
            WHERE OwnerId = :appUser.Id
            LIMIT 1
        ];

        // When the authorised user performs the operation
        Test.startTest();
        MyService.doOperation(txn.Id);
        Test.stopTest();

        // Then the transaction status is updated
        Transaction__c updated = [SELECT Id, Status__c FROM Transaction__c WHERE Id = :txn.Id];
        System.assertEquals('Complete', updated.Status__c);
    }
}
```

For concrete examples with multiple personas, see [quote-app.md](../examples/quote-app.md).
