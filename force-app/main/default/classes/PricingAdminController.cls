/**
 * Controller for pricing admin operations. Delegates to {@link PricingAdminService}.
 */
public with sharing class PricingAdminController {

    /**
     * Creates a price rule for the running user, accessible from Lightning Web Components.
     * @param rule Price rule to insert. RuleName__c and ProductCode__c are required.
     * @return The Id of the inserted price rule returned by {@link PricingAdminService#createPriceRules}.
     * @throws AuraHandledException if rule creation fails or is denied under user mode.
     * @see PricingAdminService#createPriceRules
     */
    @AuraEnabled
    public static Id createPriceRule(PriceRule__c rule) {
        try {
            return new PricingAdminService().createPriceRules(new List<PriceRule__c>{ rule })[0];
        } catch (Exception e) {
            throw new AuraHandledException('Error creating price rule: ' + e.getMessage());
        }
    }

    /**
     * Creates a price configuration for the running user, accessible from Lightning Web Components.
     * @param configName Display name for the configuration. Cannot be null or blank.
     * @param productCode Product code the configuration applies to. Cannot be null or blank.
     * @param basePrice Base unit price for the product. Cannot be null.
     * @return The created price configuration returned by {@link PricingAdminService#createPriceConfigs}.
     * @throws AuraHandledException if config creation fails or is denied under user mode.
     * @see PricingAdminService#createPriceConfigs
     */
    @AuraEnabled
    public static PriceConfig__c createPriceConfig(String configName, String productCode, Decimal basePrice) {
        try {
            return new PricingAdminService().createPriceConfigs(new List<PriceConfig__c>{
                new PriceConfig__c(
                    ConfigName__c = configName,
                    ProductCode__c = productCode,
                    BasePrice__c = basePrice
                )
            })[0];
        } catch (Exception e) {
            throw new AuraHandledException('Error creating price config: ' + e.getMessage());
        }
    }
}
