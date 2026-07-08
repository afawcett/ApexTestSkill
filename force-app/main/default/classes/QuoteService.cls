/**
 * Sales user operations for quotes and quote lines.
 */
public with sharing class QuoteService {

    private QuoteSelector selector;
    private PricingDomain pricingDomain;

    /**
     * Input for bulk quote line creation.
     */
    public class QuoteLineRequest {
        public Id quoteId;
        public String productCode;
        public Decimal quantity;
    }

    /**
     * Creates a service using default selector and pricing domain dependencies.
     */
    public QuoteService() {
        this.selector = new QuoteSelector();
        this.pricingDomain = new PricingDomain(this.selector);
    }

    /**
     * Creates a service with injected dependencies for testing.
     * @param selector Selector used for quote and pricing queries.
     * @param pricingDomain Domain used to resolve unit prices.
     */
    public QuoteService(QuoteSelector selector, PricingDomain pricingDomain) {
        this.selector = selector;
        this.pricingDomain = pricingDomain;
    }

    /**
     * Creates draft quotes for the running user.
     * @param quoteNames Display names for the new quotes. Cannot be null; blank names are rejected.
     * @return Inserted quotes with fields queried from the database in the same order as the input list.
     * @throws QuoteServiceException if any quote name is invalid or insert fails under user mode.
     */
    public List<Quote__c> createQuotes(List<String> quoteNames) {
        Savepoint sp = Database.setSavepoint();
        try {
            if (quoteNames == null || quoteNames.isEmpty()) {
                return new List<Quote__c>();
            }

            List<Quote__c> quotesToInsert = new List<Quote__c>();
            for (String quoteName : quoteNames) {
                if (String.isBlank(quoteName)) {
                    throw new QuoteServiceException('Quote name is required');
                }
                quotesToInsert.add(new Quote__c(
                    QuoteName__c = quoteName,
                    Status__c = 'Draft'
                ));
            }

            Database.insert(quotesToInsert, AccessLevel.USER_MODE);

            Set<Id> quoteIds = new Set<Id>();
            for (Quote__c quote : quotesToInsert) {
                quoteIds.add(quote.Id);
            }
            Map<Id, Quote__c> quotesById = selector.getQuotesByIds(quoteIds);

            List<Quote__c> insertedQuotes = new List<Quote__c>();
            for (Quote__c quote : quotesToInsert) {
                insertedQuotes.add(quotesById.get(quote.Id));
            }
            return insertedQuotes;
        } catch (DmlException e) {
            Database.rollback(sp);
            throw new QuoteServiceException('Error creating quote: ' + e.getDmlMessage(0), e);
        } catch (QuoteServiceException e) {
            Database.rollback(sp);
            throw e;
        } catch (Exception e) {
            Database.rollback(sp);
            throw new QuoteServiceException(e.getMessage(), e);
        }
    }

    /**
     * Adds priced line items to existing quotes.
     * @param lineRequests Line details to insert. Quote id, product code, and quantity are required on each request.
     * @return Inserted quote lines with fields queried from the database in the same order as the input list.
     * @throws QuoteServiceException if inputs are invalid, a quote is not found,
     * pricing cannot be resolved, or insert fails under user mode.
     */
    public List<QuoteLine__c> addLines(List<QuoteLineRequest> lineRequests) {
        Savepoint sp = Database.setSavepoint();
        try {
            if (lineRequests == null || lineRequests.isEmpty()) {
                return new List<QuoteLine__c>();
            }

            Set<Id> quoteIds = new Set<Id>();
            Set<String> productCodes = new Set<String>();
            for (QuoteLineRequest request : lineRequests) {
                validateLineRequest(request);
                quoteIds.add(request.quoteId);
                productCodes.add(request.productCode);
            }

            Map<Id, Quote__c> quotesById = selector.getQuotesByIds(quoteIds);
            for (QuoteLineRequest request : lineRequests) {
                if (!quotesById.containsKey(request.quoteId)) {
                    throw new QuoteServiceException('Quote not found');
                }
            }

            Map<String, Decimal> unitPricesByProductCode =
                pricingDomain.calculateUnitPrices(productCodes);

            List<QuoteLine__c> linesToInsert = new List<QuoteLine__c>();
            for (QuoteLineRequest request : lineRequests) {
                linesToInsert.add(new QuoteLine__c(
                    Quote__c = request.quoteId,
                    ProductCode__c = request.productCode,
                    Quantity__c = request.quantity,
                    UnitPrice__c = unitPricesByProductCode.get(request.productCode)
                ));
            }

            Database.insert(linesToInsert, AccessLevel.USER_MODE);

            Set<Id> lineIds = new Set<Id>();
            for (QuoteLine__c line : linesToInsert) {
                lineIds.add(line.Id);
            }
            Map<Id, QuoteLine__c> linesById = selector.getQuoteLinesByIds(lineIds);

            List<QuoteLine__c> insertedLines = new List<QuoteLine__c>();
            for (QuoteLine__c line : linesToInsert) {
                insertedLines.add(linesById.get(line.Id));
            }
            return insertedLines;
        } catch (DmlException e) {
            Database.rollback(sp);
            throw new QuoteServiceException('Error adding quote line: ' + e.getDmlMessage(0), e);
        } catch (QuoteServiceException e) {
            Database.rollback(sp);
            throw e;
        } catch (PricingDomain.PricingDomainException e) {
            Database.rollback(sp);
            throw new QuoteServiceException(e.getMessage(), e);
        } catch (Exception e) {
            Database.rollback(sp);
            throw new QuoteServiceException(e.getMessage(), e);
        }
    }

    /**
     * Returns quotes owned by the running user, newest first.
     * @return Quotes owned by {@code UserInfo.getUserId()}; an empty list if none are found.
     */
    public List<Quote__c> getMyQuotes() {
        return selector.getQuotesByOwner(UserInfo.getUserId());
    }

    private void validateLineRequest(QuoteLineRequest request) {
        if (request == null) {
            throw new QuoteServiceException('Line request is required');
        }
        if (request.quoteId == null) {
            throw new QuoteServiceException('Quote ID is required');
        }
        if (String.isBlank(request.productCode)) {
            throw new QuoteServiceException('Product code is required');
        }
        if (request.quantity == null || request.quantity <= 0) {
            throw new QuoteServiceException('Quantity must be greater than zero');
        }
    }

    /**
     * Represents an exception thrown by {@link QuoteService} operations.
     */
    public class QuoteServiceException extends Exception {}
}
