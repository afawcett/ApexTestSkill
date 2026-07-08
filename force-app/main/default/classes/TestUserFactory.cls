/**
 * Shared test personas with Quote App permission sets.
 * Call {@link #createPersonas()} once in {@code @TestSetup}, then use getters inside {@code System.runAs}.
 */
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

    /**
     * Creates and assigns the pricing admin and sales user personas used by quote app tests.
     */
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

    /**
     * Inserts a Standard User and assigns the given permission set.
     * @param permissionSetApiName Developer name of the permission set to assign. Cannot be null or blank.
     * @param lastName Last name stored on the user record. Cannot be null or blank.
     * @param email Email stored on the user record. Cannot be null or blank.
     * @return The inserted user with the permission set assignment.
     */
    public static User createStandardUserWithPermissionSet(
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

    /**
     * Returns the pricing admin persona created in {@code @TestSetup}.
     * Reloads from the database when static state is reset between setup and test methods.
     * @return The pricing admin test user.
     */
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

    /**
     * Returns the sales user persona created in {@code @TestSetup}.
     * Reloads from the database when static state is reset between setup and test methods.
     * @return The sales user test persona.
     */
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
}
