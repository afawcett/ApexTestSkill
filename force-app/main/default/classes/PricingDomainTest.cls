@IsTest
private class PricingDomainTest {

    @TestSetup
    static void setup() {
        // Given test personas with quote app permission sets
        TestUserFactory.createPersonas();

        // Given pricing config and an active rule created by the pricing admin
        User admin = TestUserFactory.getTestPricingAdminUser();
        System.runAs(admin) {
            insert QuoteTestData.buildPriceConfig();
            PriceConfig__c config = [
                SELECT Id FROM PriceConfig__c WHERE ProductCode__c = 'WIDGET-001' LIMIT 1
            ];
            insert QuoteTestData.buildPriceRule(config.Id);
        }
    }

    @IsTest
    static void calculateUnitPrice_appliesMarkup() {
        System.runAs(TestUserFactory.getTestSalesUser()) {
            // Given a priced product the sales user can read

            // When the unit price is calculated for that product
            Test.startTest();
            Decimal price = new PricingDomain().calculateUnitPrices(
                new Set<String>{ 'WIDGET-001' }
            ).get('WIDGET-001');
            Test.stopTest();

            // Then the active markup is applied to the base price
            System.assertEquals(110.00, price, 'Base 100 with 10% markup should be 110');
        }
    }

    @IsTest
    static void calculateUnitPrice_unknownProduct() {
        System.runAs(TestUserFactory.getTestSalesUser()) {
            // Given no price configuration for the product code

            // When the unit price is calculated for an unknown product
            Test.startTest();
            Boolean threwExpectedException = false;
            try {
                new PricingDomain().calculateUnitPrices(new Set<String>{ 'UNKNOWN' });
            } catch (PricingDomain.PricingDomainException e) {
                threwExpectedException = true;

                // Then the error explains that no configuration exists
                System.assert(e.getMessage().contains('No price configuration'));
            }
            Test.stopTest();

            System.assert(threwExpectedException, 'Expected PricingDomainException');
        }
    }
}
