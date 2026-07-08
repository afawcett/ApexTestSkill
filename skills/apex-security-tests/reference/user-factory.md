# User Factory Patterns

Adapt to the project — do not copy verbatim.

## Create a Standard User and assign a permission set

```apex
private static User createStandardUserWithPermissionSet(
    String permissionSetApiName,
    String lastName,
    String email
) {
    Profile standardProfile = [
        SELECT Id FROM Profile
        WHERE Name = 'Standard User' AND UserLicense.Name = 'Salesforce'
        LIMIT 1
    ];
    User u = new User(
        Alias = lastName.left(8),
        Email = email,
        EmailEncodingKey = 'UTF-8',
        LastName = lastName,
        LanguageLocaleKey = 'en_US',
        LocaleSidKey = 'en_US',
        ProfileId = standardProfile.Id,
        TimeZoneSidKey = 'America/Los_Angeles',
        UserName = lastName.toLowerCase() + '.' + Datetime.now().getTime() + '@example.com'
    );
    insert u;

    PermissionSet ps = [
        SELECT Id FROM PermissionSet WHERE Name = :permissionSetApiName LIMIT 1
    ];
    insert new PermissionSetAssignment(
        AssigneeId = u.Id,
        PermissionSetId = ps.Id
    );
    return u;
}
```

Use a **unique `UserName`** and a **stable `LastName` + `Email`** pair so getters can retrieve the user reliably.

## Role-named getters (not a generic `getTestUser`)

Derive getter names from the permission set's **role**, not from the class under test:

```apex
// Permission set API name → getter name (examples of naming convention)
// QuoteAppPricingAdmin → getTestPricingAdminUser()
// QuoteAppSalesUser    → getTestSalesUser()

private static final String PRICING_ADMIN_LASTNAME = 'TestPricingAdmin';
private static final String PRICING_ADMIN_EMAIL = 'pricingadmin@example.com';
private static final String SALES_USER_LASTNAME = 'TestSalesUser';
private static final String SALES_USER_EMAIL = 'salesuser@example.com';

private static User pricingAdminUser;
private static User salesUser;

private static User getTestPricingAdminUser() {
    if (pricingAdminUser == null) {
        pricingAdminUser = [
            SELECT Id FROM User
            WHERE LastName = :PRICING_ADMIN_LASTNAME AND Email = :PRICING_ADMIN_EMAIL
            LIMIT 1
        ];
    }
    return pricingAdminUser;
}

private static User getTestSalesUser() {
    if (salesUser == null) {
        salesUser = [
            SELECT Id FROM User
            WHERE LastName = :SALES_USER_LASTNAME AND Email = :SALES_USER_EMAIL
            LIMIT 1
        ];
    }
    return salesUser;
}
```

Define one `LASTNAME` + `EMAIL` constant pair per persona; use the same values in `@TestSetup` when creating users.

If two permission sets map to similar roles, disambiguate in the getter name (e.g. `getTestPricingAdminUser()` vs `getTestQuoteApproverUser()`).

## Shared test-data factory (optional)

When many test classes need the same personas, centralise user creation in a `@IsTest` factory class. Keep persona-specific constants (`lastName`, `email`, permission set API name) in the factory once per role.

```apex
@IsTest
public class TestUserFactory {
    public static final String QUOTE_APP_PRICING_ADMIN_PS = 'QuoteAppPricingAdmin';
    public static final String QUOTE_APP_SALES_USER_PS = 'QuoteAppSalesUser';

    private static final String PRICING_ADMIN_LASTNAME = 'TestPricingAdmin';
    private static final String PRICING_ADMIN_EMAIL = 'pricingadmin@example.com';
    private static final String SALES_USER_LASTNAME = 'TestSalesUser';
    private static final String SALES_USER_EMAIL = 'salesuser@example.com';

    private static User pricingAdminUser;
    private static User salesUser;

    public static void createPersonas() {
        pricingAdminUser = createStandardUserWithPermissionSet(
            QUOTE_APP_PRICING_ADMIN_PS,
            PRICING_ADMIN_LASTNAME,
            PRICING_ADMIN_EMAIL
        );
        salesUser = createStandardUserWithPermissionSet(
            QUOTE_APP_SALES_USER_PS,
            SALES_USER_LASTNAME,
            SALES_USER_EMAIL
        );
    }

    public static User getTestPricingAdminUser() {
        if (pricingAdminUser == null) {
            pricingAdminUser = [
                SELECT Id FROM User
                WHERE LastName = :PRICING_ADMIN_LASTNAME AND Email = :PRICING_ADMIN_EMAIL
                LIMIT 1
            ];
        }
        return pricingAdminUser;
    }

    public static User getTestSalesUser() {
        if (salesUser == null) {
            salesUser = [
                SELECT Id FROM User
                WHERE LastName = :SALES_USER_LASTNAME AND Email = :SALES_USER_EMAIL
                LIMIT 1
            ];
        }
        return salesUser;
    }

    private static User createStandardUserWithPermissionSet(
        String permissionSetApiName,
        String lastName,
        String email
    ) {
        // same pattern as createStandardUserWithPermissionSet above
        return null; // implementation
    }
}
```

In each test class: call `TestUserFactory.createPersonas()` in `@TestSetup`, then `System.runAs(TestUserFactory.getTestSalesUser()) { ... }`.
