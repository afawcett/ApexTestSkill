@IsTest
private class QuoteControllerTest {

    @TestSetup
    static void setup() {
        // Given test personas with quote app permission sets
        TestUserFactory.createPersonas();

        // Given pricing data the sales user can read
        User pricingAdmin = TestUserFactory.getTestPricingAdminUser();
        System.runAs(pricingAdmin) {
            insert QuoteTestData.buildPriceConfig();
        }
    }

    @IsTest
    static void addLine_asSalesUser() {
        User salesUser = TestUserFactory.getTestSalesUser();
        System.runAs(salesUser) {
            // Given a quote and readable pricing data
            Quote__c quote = QuoteController.createQuote('Controller Quote');

            // When the sales user adds a line via the controller
            Test.startTest();
            QuoteLine__c line = QuoteController.addLine(quote.Id, 'WIDGET-001', 1);
            Test.stopTest();

            // Then the line is priced from readable config data
            System.assertNotEquals(null, line.UnitPrice__c);
        }
    }
}
