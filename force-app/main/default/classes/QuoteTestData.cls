/**
 * Builds quote engine test records. Insert only inside {@code System.runAs} as the owning persona.
 */
@IsTest
public class QuoteTestData {

    /**
     * Builds an in-memory price configuration for widget pricing tests.
     * @return An unsaved {@code PriceConfig__c} with product code {@code WIDGET-001}.
     */
    public static PriceConfig__c buildPriceConfig() {
        return new PriceConfig__c(
            ConfigName__c = 'Standard Widget Pricing',
            ProductCode__c = 'WIDGET-001',
            BasePrice__c = 100
        );
    }

    /**
     * Builds an in-memory active price rule linked to a price configuration.
     * @param priceConfigId Id of the parent price configuration. Cannot be null.
     * @return An unsaved {@code PriceRule__c} with a 10% markup for {@code WIDGET-001}.
     */
    public static PriceRule__c buildPriceRule(Id priceConfigId) {
        return new PriceRule__c(
            RuleName__c = 'Widget Markup',
            ProductCode__c = 'WIDGET-001',
            MarkupPercent__c = 10,
            Active__c = true,
            PriceConfig__c = priceConfigId
        );
    }

    /**
     * Builds an in-memory draft quote for the given owner.
     * @param ownerId Id of the user who will own the quote. Cannot be null.
     * @return An unsaved draft {@code Quote__c}.
     */
    public static Quote__c buildQuote(Id ownerId) {
        return new Quote__c(
            QuoteName__c = 'Acme Opportunity',
            Status__c = 'Draft',
            OwnerId = ownerId
        );
    }
}
