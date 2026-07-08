@IsTest
private class PricingAdminServiceTest {

    @TestSetup
    static void setup() {
        // Given test personas with quote app permission sets
        TestUserFactory.createPersonas();
    }

    @IsTest
    static void createPriceRule_asPricingAdmin() {
        User pricingAdmin = TestUserFactory.getTestPricingAdminUser();
        System.runAs(pricingAdmin) {
            // Given a price config created by the pricing admin
            List<PriceConfig__c> configs = new PricingAdminService().createPriceConfigs(
                new List<PriceConfig__c>{
                    new PriceConfig__c(
                        ConfigName__c = 'Gadget Pricing',
                        ProductCode__c = 'GADGET-001',
                        BasePrice__c = 50
                    )
                }
            );
            PriceConfig__c config = configs[0];

            // When the pricing admin creates a price rule for that config
            Test.startTest();
            List<Id> ruleIds = new PricingAdminService().createPriceRules(
                new List<PriceRule__c>{
                    new PriceRule__c(
                        RuleName__c = 'Gadget Markup',
                        ProductCode__c = 'GADGET-001',
                        MarkupPercent__c = 5,
                        Active__c = true,
                        PriceConfig__c = config.Id
                    )
                }
            );
            Test.stopTest();

            // Then the rule is persisted and its id is returned
            System.assertNotEquals(null, ruleIds[0]);
        }
    }

    @IsTest
    static void createPriceRule_deniedForSalesUser() {
        User salesUser = TestUserFactory.getTestSalesUser();
        System.runAs(salesUser) {
            // Given a sales user without price rule create access

            // When the sales user attempts to create a price rule
            Test.startTest();
            Boolean denied = false;
            try {
                new PricingAdminService().createPriceRules(
                    new List<PriceRule__c>{
                        new PriceRule__c(
                            RuleName__c = 'Denied Rule',
                            ProductCode__c = 'DENIED-001',
                            MarkupPercent__c = 5,
                            Active__c = true
                        )
                    }
                );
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

    @IsTest
    static void createPriceConfig_deniedForSalesUser() {
        User salesUser = TestUserFactory.getTestSalesUser();
        System.runAs(salesUser) {
            // Given a sales user without price config create access

            // When the sales user attempts to create a price config
            Test.startTest();
            Boolean denied = false;
            try {
                new PricingAdminService().createPriceConfigs(
                    new List<PriceConfig__c>{
                        new PriceConfig__c(
                            ConfigName__c = 'Denied Config',
                            ProductCode__c = 'DENIED-002',
                            BasePrice__c = 99
                        )
                    }
                );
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
