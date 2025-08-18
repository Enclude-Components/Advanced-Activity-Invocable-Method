/**
 * @description     Invocable method class for querying archived Task records that cannot be accessed 
 *                  in flows due to the ALL ROWS requirement for archived records.
 * 
 * @author          Brandon DeMatteis, Enclude
 * @since           18/08/2025
 */
@SuppressWarnings('PMD.AvoidGlobalModifier')
global with sharing class QueryArchivedTasks {
    /**
     * @description     Invocable method class for querying archived Task records that cannot be accessed 
     *                  in Salesforce Flows due to the ALL ROWS requirement for archived records.
     * 
     * @param           paramsList List of filter parameters, each representing a separate query request
     * @return          List of Result objects containing filtered Task records for each request
     */
    @InvocableMethod(label='Query Archived Tasks')
    global static Result[] queryTask(Params[] paramsList) {
        Set<Id> allOwnerIds = new Set<Id>();
        Set<Id> allWhoIds = new Set<Id>();
        Set<Id> allWhatIds = new Set<Id>();
        Integer queryLimit = paramsList.get(0)?.queryLimit ?? 10000;

        // Collect all IDs for bulk query
        for (Params param : paramsList) {
            addToSet(param.ownerId, allOwnerIds);
            addToSet(param.whoId, allWhoIds);
            addToSet(param.whatId, allWhatIds);
        }

        // Single bulk query
        Task[] allTasks = [
            SELECT FIELDS(STANDARD)
            FROM Task
            WHERE (
                OwnerId IN :allOwnerIds OR
                WhoId IN :allWhoIds OR
                WhatId IN :allWhatIds
            )
                AND IsArchived = true
                AND IsDeleted = false
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            LIMIT :queryLimit
            ALL ROWS
        ];
        
        // Filter results for each request
        Result[] results = new Result[]{};
        for (Params param : paramsList) {
            Result result = new Result();
            result.tasks = filterTasksForParam(allTasks, param);
            results.add(result);
        }
        
        return results;
    }
    /**
     * @description     Filters the complete Task result set to match the specific criteria 
     *                  of an individual request. Implements AND logic where all specified 
     *                  filter parameters must match for a Task to be included.
     * 
     * @param           allTasks Complete list of Tasks from the bulk query
     * @param           param Filter parameters for this specific request
     * @return          List of Tasks that match all specified filter criteria
     */
    @TestVisible
    private static Task[] filterTasksForParam(Task[] allTasks, Params param) {
        Task[] matchingTasks = new Task[]{};

        // Exit early if all filter parameters are blank
        if (
            String.isBlank(param.ownerId) &&
            String.isBlank(param.whatId) &&
            String.isBlank(param.whoId)
        ) {
            return matchingTasks;
        }
        
        // Any populated parameters must match. If any one doesn't, continue to next Task
        for (Task task : allTasks) {
            if(
                !paramMatches(param.ownerId, task.OwnerId) ||
                !paramMatches(param.whoId, task.WhoId) ||
                !paramMatches(param.whatId, task.WhatId)
            ) {
                continue;
            }
            // If reached, this task must match, so add it to results
            matchingTasks.add(task);
        }

        return matchingTasks;
    }
    /**
     * @description     Helper method to determine if a filter parameter matches a Task field value.
     * 
     * @param           paramId The filter parameter value (can be null/blank)
     * @param           taskLookupId The Task field value to compare against
     * @return          true if parameter is blank or matches the Task field exactly
     */
    @TestVisible
    private static Boolean paramMatches(String paramId, Id taskLookupId) {
        return String.isBlank(paramId) || paramId == taskLookupId;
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
     * @description     Input parameters for querying archived Tasks
     */
    global class Params {
        @InvocableVariable(label='Assigned To' description='User record assigned to the Task (OwnerId)')
        public String ownerId;
        
        @InvocableVariable(label='Name' description='Contact/Lead related to the Task (WhoId)')
        public String whoId;
        
        @InvocableVariable(label='Related To' description='Account/Opportunity/Case related to the Task (WhatId)')
        public String whatId;
        
        @InvocableVariable(label='Query Limit' description='Total number of records that can be queried across all transactions' defaultValue='10000')
        public Integer queryLimit = 10000;
    }
    /**
     * @description     Output result containing the filtered Task records for a single request.
     */
    global class Result {
        @InvocableVariable(label='Tasks')
        public Task[] tasks;
    }
}