@IsTest
private class QuoteSelectorTest {

    @TestSetup
    static void setup() {
        // Given test personas with quote app permission sets
        TestUserFactory.createPersonas();

        // Given pricing data created by the pricing admin
        User pricingAdmin = TestUserFactory.getTestPricingAdminUser();
        System.runAs(pricingAdmin) {
            insert QuoteTestData.buildPriceConfig();
        }

        // Given a draft quote owned by the sales user
        User salesUser = TestUserFactory.getTestSalesUser();
        System.runAs(salesUser) {
            insert QuoteTestData.buildQuote(salesUser.Id);
        }
    }

    @IsTest
    static void getPriceConfigByProductCode_asSalesUser() {
        System.runAs(TestUserFactory.getTestSalesUser()) {
            // Given pricing data the sales user can read

            // When the sales user queries price config by product code
            Test.startTest();
            PriceConfig__c config = new QuoteSelector().getPriceConfigByProductCode('WIDGET-001');
            Test.stopTest();

            // Then the matching config and base price are returned
            System.assertNotEquals(null, config);
            System.assertEquals(100, config.BasePrice__c);
        }
    }

    @IsTest
    static void getQuotesByOwner_asSalesUser() {
        User salesUser = TestUserFactory.getTestSalesUser();
        System.runAs(salesUser) {
            // Given a quote owned by the sales user

            // When the sales user queries quotes by owner
            Test.startTest();
            List<Quote__c> quotes = new QuoteSelector().getQuotesByOwner(salesUser.Id);
            Test.stopTest();

            // Then their owned quote is returned
            System.assertEquals(1, quotes.size());
        }
    }
}
