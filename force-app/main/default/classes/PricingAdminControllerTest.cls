@IsTest
private class PricingAdminControllerTest {

    @TestSetup
    static void setup() {
        // Given test personas with quote app permission sets
        TestUserFactory.createPersonas();
    }

    @IsTest
    static void createPriceConfig_asPricingAdmin() {
        System.runAs(TestUserFactory.getTestPricingAdminUser()) {
            // Given a pricing admin with config create access

            // When the pricing admin creates a price config via the controller
            Test.startTest();
            PriceConfig__c config = PricingAdminController.createPriceConfig(
                'Controller Config',
                'CTRL-001',
                25
            );
            Test.stopTest();

            // Then the config is persisted with the product code
            System.assertEquals('CTRL-001', config.ProductCode__c);
        }
    }
}
