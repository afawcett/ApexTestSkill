/**
 * Admin operations for central pricing configuration and rules.
 */
public with sharing class PricingAdminService {

    private QuoteSelector selector;

    /**
     * Creates a service using the default selector dependency.
     */
    public PricingAdminService() {
        this.selector = new QuoteSelector();
    }

    /**
     * Creates a service with an injected selector for testing.
     * @param selector Selector used for pricing queries after DML.
     */
    public PricingAdminService(QuoteSelector selector) {
        this.selector = selector;
    }

    /**
     * Inserts price rules for the running user.
     * @param rules Price rules to insert. RuleName__c and ProductCode__c are required on each record.
     * @return Ids of the inserted price rules in the same order as the input list.
     * @throws PricingAdminServiceException if validation fails or insert is denied under user mode.
     */
    public List<Id> createPriceRules(List<PriceRule__c> rules) {
        Savepoint sp = Database.setSavepoint();
        try {
            if (rules == null || rules.isEmpty()) {
                return new List<Id>();
            }

            for (PriceRule__c rule : rules) {
                validatePriceRule(rule);
            }
            Database.insert(rules, AccessLevel.USER_MODE);

            List<Id> ruleIds = new List<Id>();
            for (PriceRule__c rule : rules) {
                ruleIds.add(rule.Id);
            }
            return ruleIds;
        } catch (DmlException e) {
            Database.rollback(sp);
            throw new PricingAdminServiceException('Error creating price rule: ' + e.getDmlMessage(0), e);
        } catch (Exception e) {
            Database.rollback(sp);
            throw new PricingAdminServiceException(e.getMessage(), e);
        }
    }

    /**
     * Creates price configurations for the running user.
     * @param configs Price configurations to insert. ConfigName__c, ProductCode__c, and BasePrice__c
     * are required on each record.
     * @return Inserted price configurations queried by product code in the same order as the input list.
     * @throws PricingAdminServiceException if validation fails or insert is denied under user mode.
     */
    public List<PriceConfig__c> createPriceConfigs(List<PriceConfig__c> configs) {
        Savepoint sp = Database.setSavepoint();
        try {
            if (configs == null || configs.isEmpty()) {
                return new List<PriceConfig__c>();
            }

            for (PriceConfig__c config : configs) {
                validatePriceConfig(config);
            }
            Database.insert(configs, AccessLevel.USER_MODE);

            Set<String> productCodes = new Set<String>();
            for (PriceConfig__c config : configs) {
                productCodes.add(config.ProductCode__c);
            }
            Map<String, PriceConfig__c> configsByProductCode =
                selector.getPriceConfigsByProductCodes(productCodes);

            List<PriceConfig__c> insertedConfigs = new List<PriceConfig__c>();
            for (PriceConfig__c config : configs) {
                insertedConfigs.add(configsByProductCode.get(config.ProductCode__c));
            }
            return insertedConfigs;
        } catch (DmlException e) {
            Database.rollback(sp);
            throw new PricingAdminServiceException('Error creating price config: ' + e.getDmlMessage(0), e);
        } catch (PricingAdminServiceException e) {
            Database.rollback(sp);
            throw e;
        } catch (Exception e) {
            Database.rollback(sp);
            throw new PricingAdminServiceException(e.getMessage(), e);
        }
    }

    private void validatePriceRule(PriceRule__c rule) {
        if (rule == null) {
            throw new PricingAdminServiceException('Price rule is required');
        }
        if (String.isBlank(rule.RuleName__c) || String.isBlank(rule.ProductCode__c)) {
            throw new PricingAdminServiceException('Rule name and product code are required');
        }
    }

    private void validatePriceConfig(PriceConfig__c config) {
        if (config == null) {
            throw new PricingAdminServiceException('Price config is required');
        }
        if (String.isBlank(config.ConfigName__c)
            || String.isBlank(config.ProductCode__c)
            || config.BasePrice__c == null) {
            throw new PricingAdminServiceException('Config name, product code, and base price are required');
        }
    }

    /**
     * Represents an exception thrown by {@link PricingAdminService} operations.
     */
    public class PricingAdminServiceException extends Exception {}
}
