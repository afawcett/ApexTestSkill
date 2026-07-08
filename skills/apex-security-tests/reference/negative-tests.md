# Negative Security Tests

Happy-path tests only prove that authorised users can succeed. A negative test runs the same operation as a persona who **should not** have access and asserts that the platform or application blocks it.

That guards against regressions where `runAs` is missing, the wrong permission set is assigned, or API 67 user-mode enforcement is accidentally bypassed. It also documents the security contract — for example, that a sales user cannot create price rules even if they can read them when building a quote.

**Include at least one negative case per permission boundary the feature relies on.**

## Pattern

```apex
@IsTest
static void createPriceRule_deniedForSalesUser() {
    User salesUser = TestUserFactory.getTestSalesUser();
    System.runAs(salesUser) {
        // Given a sales user without price rule create access

        // When the sales user attempts to create a price rule
        Test.startTest();
        Boolean denied = false;
        try {
            new PricingAdminService().createPriceRules(new List<PriceRule__c>{ /* ... */ });
        } catch (Exception e) {
            denied = true;

            // Then a platform access-denial exception is raised
            Exception cause = e.getCause() != null ? e.getCause() : e;
            System.assert(
                cause instanceof System.TypeException
                || cause instanceof System.SecurityException,
                'Unexpected: ' + e.getTypeName() + ' ' + e.getMessage()
            );
        }
        Test.stopTest();

        System.assert(denied, 'Expected a security or access failure');
    }
}
```

For quote-app context, see [quote-app.md](../examples/quote-app.md).
