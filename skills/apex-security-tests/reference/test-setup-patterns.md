# Test Data Setup (`@TestSetup` Method)

## Rules

- Create **one user per role** in `@TestSetup`; call the matching getter in each test method.
- Seed each record **as the user who would create it in production**.
- Do not insert admin-only configuration as a lower-privilege persona unless the test explicitly asserts a security denial.
- Run all setup DML inside `System.runAs` for the owning persona.
- Use a shared factory's `createPersonas()` in `@TestSetup` — see [user-factory.md](user-factory.md).

## Multi-persona structure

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

For a full illustrative example, see [quote-app.md](../examples/quote-app.md).
