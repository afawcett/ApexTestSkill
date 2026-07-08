@IsTest
private class QuoteServiceTest {

    @TestSetup
    static void setup() {
        // Given test personas with quote app permission sets
        TestUserFactory.createPersonas();

        // Given pricing data created by the pricing admin
        User pricingAdmin = TestUserFactory.getTestPricingAdminUser();
        System.runAs(pricingAdmin) {
            insert QuoteTestData.buildPriceConfig();
            PriceConfig__c config = [
                SELECT Id FROM PriceConfig__c WHERE ProductCode__c = 'WIDGET-001' LIMIT 1
            ];
            insert QuoteTestData.buildPriceRule(config.Id);
        }

        // Given a draft quote owned by the sales user
        User salesUser = TestUserFactory.getTestSalesUser();
        System.runAs(salesUser) {
            insert QuoteTestData.buildQuote(salesUser.Id);
        }
    }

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
            QuoteService.QuoteLineRequest request = new QuoteService.QuoteLineRequest();
            request.quoteId = quote.Id;
            request.productCode = 'WIDGET-001';
            request.quantity = 2;
            QuoteLine__c line = new QuoteService().addLines(
                new List<QuoteService.QuoteLineRequest>{ request }
            )[0];
            Test.stopTest();

            // Then the line is priced from config and rules with the requested quantity
            System.assertNotEquals(null, line.UnitPrice__c, 'Line should be priced using readable config/rules');
            System.assertEquals(110.00, line.UnitPrice__c);
            System.assertEquals(2, line.Quantity__c);
        }
    }

    @IsTest
    static void createQuote_asSalesUser() {
        User salesUser = TestUserFactory.getTestSalesUser();
        System.runAs(salesUser) {
            // Given a sales user with quote create access

            // When the sales user creates a quote
            Test.startTest();
            Quote__c quote = new QuoteService().createQuotes(new List<String>{ 'New Deal' })[0];
            Test.stopTest();

            // Then the quote is saved with the name and Draft status
            System.assertEquals('New Deal', quote.QuoteName__c);
            System.assertEquals('Draft', quote.Status__c);
        }
    }

    @IsTest
    static void createQuote_deniedForPricingAdmin() {
        User pricingAdmin = TestUserFactory.getTestPricingAdminUser();
        System.runAs(pricingAdmin) {
            // Given a pricing admin without quote create access

            // When the pricing admin attempts to create a quote
            Test.startTest();
            Boolean denied = false;
            try {
                new QuoteService().createQuotes(new List<String>{ 'Denied Quote' });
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
}
