# Quote App Example (Illustrative Only)

Teaching example — **not** a checklist of roles or objects for every org. Always discover actual permission sets in project metadata and adapt object names.

## Domain

In a quote app, pricing configuration and price rules are maintained by admins (full create/edit/delete). Quotes and quote line items are created and updated by sales users. Users need read-only access to price config and rules when building a quote — they must not be able to change central pricing data.

## Permission set mapping

| Scenario | What to look for in metadata |
|----------|------------------------------|
| Admin maintains price config and pricing rules | Full CRUD on configuration objects |
| Sales user creates quotes and line items | CRUD on quote/line objects; read (not create/edit/delete) on price config and rules |
| User reads pricing data while editing a quote | Read on config/rule fields the service queries, plus edit on quote line fields |
| Apex entry point tied to a specific UI or integration | `classAccesses` grants the controller or service class |

## @TestSetup

```apex
@testSetup
static void setup() {
    // Given test personas with quote app permission sets
    TestUserFactory.createPersonas();

    // Given pricing data created by the pricing admin
    User pricingAdmin = TestUserFactory.getTestPricingAdminUser();
    System.runAs(pricingAdmin) {
        insert new PriceConfig__c(/* required fields */);
        insert new PriceRule__c(/* required fields */);
    }

    // Given a draft quote owned by the sales user
    User salesUser = TestUserFactory.getTestSalesUser();
    System.runAs(salesUser) {
        insert new Quote__c(OwnerId = salesUser.Id, /* ... */);
        insert new QuoteLine__c(/* ... */);
    }
}
```

User factory: [user-factory.md](../reference/user-factory.md).

## Happy-path tests

```apex
@IsTest
static void addQuoteLine_asSalesUser() {
    User salesUser = TestUserFactory.getTestSalesUser();
    System.runAs(salesUser) {
        // Given an owned quote and readable pricing data
        Quote__c quote = [
            SELECT Id FROM Quote__c
            WHERE OwnerId = :salesUser.Id
            LIMIT 1
        ];

        // When the sales user adds a line to the quote
        Test.startTest();
        QuoteService.addLine(quote.Id, /* product, qty, etc. */);
        Test.stopTest();

        // Then the line is priced using readable config and rules
        QuoteLine__c line = [SELECT Id, UnitPrice__c FROM QuoteLine__c WHERE Quote__c = :quote.Id LIMIT 1];
        System.assertNotEquals(null, line.UnitPrice__c, 'Line should be priced using readable config/rules');
    }
}

@IsTest
static void createPriceRule_asPricingAdmin() {
    User pricingAdmin = TestUserFactory.getTestPricingAdminUser();
    System.runAs(pricingAdmin) {
        // Given a pricing admin with rule create access

        // When the pricing admin creates a price rule
        Test.startTest();
        Id ruleId = PricingAdminService.createPriceRule(new PriceRule__c(/* ... */));
        Test.stopTest();

        // Then the rule is persisted and its id is returned
        System.assertNotEquals(null, ruleId);
    }
}
```

## Negative test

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
            PricingAdminService.createPriceRule(new PriceRule__c(/* ... */));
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
