/**
 * Selector for quote engine SOQL. At API 67.0, user mode and sharing are defaults.
 */
public with sharing class QuoteSelector {

    /**
     * Returns the price configuration for a product code visible to the running user.
     * @param productCode Product code to look up. Cannot be null or blank.
     * @return The matching price configuration, or null if none is found or readable.
     */
    public PriceConfig__c getPriceConfigByProductCode(String productCode) {
        Map<String, PriceConfig__c> configsByProductCode =
            getPriceConfigsByProductCodes(new Set<String>{ productCode });
        return configsByProductCode.get(productCode);
    }

    /**
     * Returns price configurations for multiple product codes visible to the running user.
     * @param productCodes Product codes to look up. Cannot be null.
     * @return Map of product code to price configuration for readable matches.
     */
    public Map<String, PriceConfig__c> getPriceConfigsByProductCodes(Set<String> productCodes) {
        Map<String, PriceConfig__c> configsByProductCode = new Map<String, PriceConfig__c>();
        if (productCodes == null || productCodes.isEmpty()) {
            return configsByProductCode;
        }

        for (PriceConfig__c config : [
            SELECT Id, ConfigName__c, ProductCode__c, BasePrice__c
            FROM PriceConfig__c
            WHERE ProductCode__c IN :productCodes
        ]) {
            configsByProductCode.put(config.ProductCode__c, config);
        }
        return configsByProductCode;
    }

    /**
     * Returns the active price rule for a product code visible to the running user.
     * @param productCode Product code to look up. Cannot be null or blank.
     * @return The active price rule, or null if none is found or readable.
     */
    public PriceRule__c getActivePriceRuleByProductCode(String productCode) {
        Map<String, PriceRule__c> rulesByProductCode =
            getActivePriceRulesByProductCodes(new Set<String>{ productCode });
        return rulesByProductCode.get(productCode);
    }

    /**
     * Returns active price rules for multiple product codes visible to the running user.
     * @param productCodes Product codes to look up. Cannot be null.
     * @return Map of product code to active price rule for readable matches.
     */
    public Map<String, PriceRule__c> getActivePriceRulesByProductCodes(Set<String> productCodes) {
        Map<String, PriceRule__c> rulesByProductCode = new Map<String, PriceRule__c>();
        if (productCodes == null || productCodes.isEmpty()) {
            return rulesByProductCode;
        }

        for (PriceRule__c rule : [
            SELECT Id, RuleName__c, ProductCode__c, MarkupPercent__c, Active__c, PriceConfig__c
            FROM PriceRule__c
            WHERE ProductCode__c IN :productCodes AND Active__c = true
        ]) {
            rulesByProductCode.put(rule.ProductCode__c, rule);
        }
        return rulesByProductCode;
    }

    /**
     * Returns a quote and its line items when readable to the running user.
     * @param quoteId Id of the quote to retrieve. Cannot be null.
     * @return The quote with child quote lines, or null if not found or readable.
     */
    public Quote__c getQuoteById(Id quoteId) {
        Map<Id, Quote__c> quotesById = getQuotesByIds(new Set<Id>{ quoteId });
        return quotesById.get(quoteId);
    }

    /**
     * Returns quotes and their line items for multiple ids when readable to the running user.
     * @param quoteIds Quote ids to retrieve. Cannot be null.
     * @return Map of quote id to quote with child quote lines.
     */
    public Map<Id, Quote__c> getQuotesByIds(Set<Id> quoteIds) {
        Map<Id, Quote__c> quotesById = new Map<Id, Quote__c>();
        if (quoteIds == null || quoteIds.isEmpty()) {
            return quotesById;
        }

        for (Quote__c quote : [
            SELECT Id, QuoteName__c, Status__c, OwnerId,
                   (SELECT Id, ProductCode__c, Quantity__c, UnitPrice__c FROM QuoteLines__r)
            FROM Quote__c
            WHERE Id IN :quoteIds
        ]) {
            quotesById.put(quote.Id, quote);
        }
        return quotesById;
    }

    /**
     * Returns quotes owned by a user, newest first.
     * @param ownerId Id of the quote owner. Cannot be null.
     * @return Quotes owned by the user; an empty list if none are found or readable.
     */
    public List<Quote__c> getQuotesByOwner(Id ownerId) {
        return [
            SELECT Id, QuoteName__c, Status__c, OwnerId
            FROM Quote__c
            WHERE OwnerId = :ownerId
            ORDER BY CreatedDate DESC
        ];
    }

    /**
     * Returns a quote line when readable to the running user.
     * @param lineId Id of the quote line to retrieve. Cannot be null.
     * @return The quote line, or null if not found or readable.
     */
    public QuoteLine__c getQuoteLineById(Id lineId) {
        Map<Id, QuoteLine__c> linesById = getQuoteLinesByIds(new Set<Id>{ lineId });
        return linesById.get(lineId);
    }

    /**
     * Returns quote lines for multiple ids when readable to the running user.
     * @param lineIds Quote line ids to retrieve. Cannot be null.
     * @return Map of quote line id to quote line.
     */
    public Map<Id, QuoteLine__c> getQuoteLinesByIds(Set<Id> lineIds) {
        Map<Id, QuoteLine__c> linesById = new Map<Id, QuoteLine__c>();
        if (lineIds == null || lineIds.isEmpty()) {
            return linesById;
        }

        for (QuoteLine__c line : [
            SELECT Id, Quote__c, ProductCode__c, Quantity__c, UnitPrice__c
            FROM QuoteLine__c
            WHERE Id IN :lineIds
        ]) {
            linesById.put(line.Id, line);
        }
        return linesById;
    }
}
