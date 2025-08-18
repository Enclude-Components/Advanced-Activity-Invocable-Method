/**
 * @description     Invocable method class for querying archived Event records that cannot be accessed 
 *                  in flows due to the ALL ROWS requirement for archived records.
 * 
 * @author          Brandon DeMatteis, Enclude
 * @since           18/08/2025
 */
@SuppressWarnings('PMD.AvoidGlobalModifier')
global inherited sharing class QueryArchivedEvents {
    /**
     * @description     Invocable method for querying archived Event records that cannot be accessed 
     *                  in flows due to the ALL ROWS requirement for archived records.
     * 
     * @param           paramsList List of filter parameters, each representing a separate query request
     * @return          List of Result objects containing filtered Event records for each request
     */
    @InvocableMethod(label='Query Archived Events')
    global static Result[] queryEvent(QueryArchivedActivityParams[] paramsList) {
        QueryArchivedActivityParams.IdSets idSets = QueryArchivedActivityParams.getIdSets(paramsList);
        Integer queryLimit = paramsList.get(0)?.queryLimit ?? 10000;

        // Single bulk query
        Event[] allEvents = [
            SELECT FIELDS(STANDARD)
            FROM Event
            WHERE (
                OwnerId IN :idSets.ownerIds OR
                WhoId IN :idSets.whoIds OR
                WhatId IN :idSets.whatIds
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
        for (QueryArchivedActivityParams param : paramsList) {
            Result result = new Result();
            result.events = (Event[])QueryArchivedActivityParams.filterActivitiesForParam(allEvents, param);
            results.add(result);
        }
        
        return results;
    }
    /**
     * @description     Output result containing the filtered Event records for a single request.
     */
    global class Result {
        @InvocableVariable(label='Events')
        public Event[] events;
    }
}