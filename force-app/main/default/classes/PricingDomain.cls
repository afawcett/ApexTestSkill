/**
 * Domain logic for resolving unit prices from central pricing configuration.
 */
public with sharing class PricingDomain {

    private QuoteSelector selector;

    /**
     * Creates a domain using the default selector dependency.
     */
    public PricingDomain() {
        this.selector = new QuoteSelector();
    }

    /**
     * Creates a domain with an injected selector for testing.
     * @param selector Selector used to read price configuration and rules.
     */
    public PricingDomain(QuoteSelector selector) {
        this.selector = selector;
    }

    /**
     * Calculates unit prices for multiple product codes from base price and active markup rules.
     * @param productCodes Product codes to price. Cannot be null; blank codes are ignored.
     * @return Map of product code to unit price rounded to two decimal places.
     * @throws PricingDomainException if any product code has no readable price configuration.
     */
    public Map<String, Decimal> calculateUnitPrices(Set<String> productCodes) {
        Map<String, Decimal> unitPricesByProductCode = new Map<String, Decimal>();
        if (productCodes == null || productCodes.isEmpty()) {
            return unitPricesByProductCode;
        }

        Set<String> validProductCodes = new Set<String>();
        for (String productCode : productCodes) {
            if (String.isNotBlank(productCode)) {
                validProductCodes.add(productCode);
            }
        }
        if (validProductCodes.isEmpty()) {
            return unitPricesByProductCode;
        }

        Map<String, PriceConfig__c> configsByProductCode =
            selector.getPriceConfigsByProductCodes(validProductCodes);
        Map<String, PriceRule__c> rulesByProductCode =
            selector.getActivePriceRulesByProductCodes(validProductCodes);

        for (String productCode : validProductCodes) {
            PriceConfig__c config = configsByProductCode.get(productCode);
            if (config == null || config.BasePrice__c == null) {
                throw new PricingDomainException('No price configuration for product: ' + productCode);
            }

            Decimal unitPrice = config.BasePrice__c;
            PriceRule__c rule = rulesByProductCode.get(productCode);
            if (rule != null && rule.MarkupPercent__c != null) {
                unitPrice = unitPrice * (1 + (rule.MarkupPercent__c / 100));
            }
            unitPricesByProductCode.put(productCode, unitPrice.setScale(2));
        }

        return unitPricesByProductCode;
    }

    /**
     * Represents an exception thrown when pricing cannot be resolved.
     */
    public class PricingDomainException extends Exception {}
}
