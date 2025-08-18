/**
 * @description     InvocableVariable attributes used by QueryArchivedTasks.cls and QueryArchivedEvents.cls
 *                  Also contains shared utility methods
 * 
 * @author          Brandon DeMatteis, Enclude
 * @since           18/08/2025
 */
@SuppressWarnings('PMD.AvoidGlobalModifier')
global with sharing class QueryArchivedActivityParams {
    @InvocableVariable(label='Assigned To' description='User record assigned to the Activity (OwnerId)')
    public String ownerId;
    
    @InvocableVariable(label='Name' description='Contact/Lead related to the Activity (WhoId)')
    public String whoId;
    
    @InvocableVariable(label='Related To' description='Account/Opportunity/Case related to the Activity (WhatId)')
    public String whatId;
    
    @InvocableVariable(label='Query Limit' description='Total number of records that can be queried across all transactions' defaultValue='10000')
    public Integer queryLimit = 10000;
    /**
     * @description     Gathers all Activity lookup IDs for bulk query
     * 
     * @param           paramsList Invocable method params
     * @return          IdSets wrapper class for various lookup ID sets
     */
    public static IdSets getIdSets(QueryArchivedActivityParams[] paramsList) {
        return new IdSets(paramsList);
    }
    /**
     * @description     Filters the complete Activity result set to match the specific criteria 
     *                  of an individual request. Implements AND logic where all specified 
     *                  filter parameters must match for an Activity to be included.
     * 
     * @param           allActivities Complete list of Activities from the bulk query
     * @param           param Filter parameters for this specific request
     * @return          List of Activities that match all specified filter criteria
     */
    public static SObject[] filterActivitiesForParam(SObject[] allActivities, QueryArchivedActivityParams param) {
        SObject[] matchingActivities = new SObject[]{};

        // Exit early if all filter parameters are blank
        if (
            String.isBlank(param.ownerId) &&
            String.isBlank(param.whatId) &&
            String.isBlank(param.whoId)
        ) {
            return matchingActivities;
        }
        
        // Any populated parameters must match. If any one doesn't, continue to next Activity
        for (SObject activity : allActivities) {
            if(
                !paramMatches(param.ownerId, (String)activity.get('OwnerId')) ||
                !paramMatches(param.whoId, (String)activity.get('WhoId')) ||
                !paramMatches(param.whatId, (String)activity.get('WhatId'))
            ) {
                continue;
            }
            // If reached, this activity must match, so add it to results
            matchingActivities.add(activity);
        }

        return matchingActivities;
    }
    /**
     * @description     Helper method to safely add an ID to a Set, ignoring blank values.
     * 
     * @param           id The ID to add (can be null/blank)
     * @param           idSet The Set to add the ID to
     */
    @TestVisible
    private static void addToSet(String id, Set<Id> idSet) {
        if (String.isBlank(id)) {
            return;
        }
        idSet.add(id);
    }
    /**
     * @description     Helper method to determine if a filter parameter matches an Activity field value.
     * 
     * @param           paramId The filter parameter value (can be null/blank)
     * @param           activityLookup The Activity field value to compare against
     * @return          true if parameter is blank or matches the Activity field exactly
     */
    @TestVisible
    private static Boolean paramMatches(String paramId, Id activityLookup) {
        return String.isBlank(paramId) || paramId == activityLookup;
    }

    public class IdSets {
        public Set<Id> ownerIds = new Set<Id>();
        public Set<Id> whoIds = new Set<Id>();
        public Set<Id> whatIds = new Set<Id>();

        public IdSets(QueryArchivedActivityParams[] params) {
            // Collect all IDs for bulk query
            for (QueryArchivedActivityParams param : params) {
                addToSet(param.ownerId, ownerIds);
                addToSet(param.whoId, whoIds);
                addToSet(param.whatId, whatIds);
            }
        }

    }
}