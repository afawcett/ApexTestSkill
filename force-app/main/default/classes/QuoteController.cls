/**
 * Controller for quote operations. Delegates to {@link QuoteService}.
 */
public with sharing class QuoteController {

    /**
     * Creates a draft quote for the running user, accessible from Lightning Web Components.
     * @param quoteName Display name for the new quote. Cannot be null or blank.
     * @return The created quote returned by {@link QuoteService#createQuotes}.
     * @throws AuraHandledException if quote creation fails.
     * @see QuoteService#createQuotes
     */
    @AuraEnabled
    public static Quote__c createQuote(String quoteName) {
        try {
            return new QuoteService().createQuotes(new List<String>{ quoteName })[0];
        } catch (Exception e) {
            throw new AuraHandledException('Error creating quote: ' + e.getMessage());
        }
    }

    /**
     * Adds a priced line to a quote for the running user, accessible from Lightning Web Components.
     * @param quoteId Id of the parent quote. Cannot be null.
     * @param productCode Product code used to resolve pricing. Cannot be null or blank.
     * @param quantity Line quantity. Must be greater than zero.
     * @return The created quote line returned by {@link QuoteService#addLines}.
     * @throws AuraHandledException if the line cannot be added.
     * @see QuoteService#addLines
     */
    @AuraEnabled
    public static QuoteLine__c addLine(Id quoteId, String productCode, Decimal quantity) {
        try {
            QuoteService.QuoteLineRequest request = new QuoteService.QuoteLineRequest();
            request.quoteId = quoteId;
            request.productCode = productCode;
            request.quantity = quantity;
            return new QuoteService().addLines(new List<QuoteService.QuoteLineRequest>{ request })[0];
        } catch (Exception e) {
            throw new AuraHandledException('Error adding quote line: ' + e.getMessage());
        }
    }

    /**
     * Returns quotes owned by the running user, accessible from Lightning Web Components.
     * Results are cacheable; call {@code refreshApex} if quote data may change during interaction.
     * @return Quotes owned by the running user; an empty list if none are found.
     * @throws AuraHandledException if the query fails.
     * @see QuoteService#getMyQuotes
     */
    @AuraEnabled(cacheable=true)
    public static List<Quote__c> getMyQuotes() {
        try {
            return new QuoteService().getMyQuotes();
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving quotes: ' + e.getMessage());
        }
    }
}
