/**
 * @description     Test class for  utility classes
 * @author          Brandon DeMatteis, Enclude
 * @since           18/08/2025
 */
@SuppressWarnings('PMD.AvoidHardcodingId')
@IsTest
private class QueryArchivedActivities_TEST {
    
    // Test data setup
    private static List<Task> createTestTasks() {
        Id testOwnerId = UserInfo.getUserId();
        Id otherOwnerId = '005000000000001';
        Id testWhoId = '003000000000001';
        Id testWhatId = '001000000000001';
        
        return new List<Task>{
            new Task(OwnerId = testOwnerId, Subject = 'Owner Match'),
            new Task(OwnerId = otherOwnerId, Subject = 'Owner No Match'),
            new Task(OwnerId = testOwnerId, WhoId = testWhoId, Subject = 'Owner Match with Who'),
            new Task(WhoId = testWhoId, Subject = 'Who Match'),
            new Task(WhatId = testWhatId, Subject = 'What Match'),
            new Task(OwnerId = testOwnerId, WhoId = testWhoId, WhatId = testWhatId, Subject = 'All Match'),
            new Task(Subject = 'No Matches')
        };
    }
    
    private static List<Event> createTestEvents() {
        Id testOwnerId = UserInfo.getUserId();
        Id otherOwnerId = '005000000000001';
        Id testWhoId = '003000000000001';
        Id testWhatId = '001000000000001';
        
        return new List<Event>{
            new Event(OwnerId = testOwnerId, Subject = 'Owner Match'),
            new Event(OwnerId = otherOwnerId, Subject = 'Owner No Match'),
            new Event(OwnerId = testOwnerId, WhoId = testWhoId, Subject = 'Owner Match with Who'),
            new Event(WhoId = testWhoId, Subject = 'Who Match'),
            new Event(WhatId = testWhatId, Subject = 'What Match'),
            new Event(OwnerId = testOwnerId, WhoId = testWhoId, WhatId = testWhatId, Subject = 'All Match'),
            new Event(Subject = 'No Matches')
        };
    }
    
    // ==========================================================================
    // SHARED UTILITY TESTS (QueryArchivedActivityParams)
    // ==========================================================================
    
    /**
     * @description Test filtering when only ownerId is specified
     */
    @IsTest
    static void testFilterByOwnerIdOnly() {
        // Create test data
        List<SObject> testActivities = createTestTasks();
        
        // Create filter parameters
        QueryArchivedActivityParams param = new QueryArchivedActivityParams();
        param.ownerId = UserInfo.getUserId();
        
        // Execute test
        List<SObject> result = QueryArchivedActivityParams.filterActivitiesForParam(testActivities, param);
        
        // Verify results
        Assert.areEqual(3, result.size(), 'Should return 3 activities matching the owner');
        Assert.areEqual('Owner Match', (String)result[0].get('Subject'), 'First activity should have correct subject');
        Assert.areEqual('Owner Match with Who', (String)result[1].get('Subject'), 'Second activity should have correct subject');
        Assert.areEqual('All Match', (String)result[2].get('Subject'), 'Third activity should have correct subject');
    }
    
    /**
     * @description Test filtering when only whoId is specified
     */
    @IsTest
    static void testFilterByWhoIdOnly() {
        // Create test data
        List<SObject> testActivities = createTestTasks();
        
        // Create filter parameters
        QueryArchivedActivityParams param = new QueryArchivedActivityParams();
        param.whoId = '003000000000001';
        
        // Execute test
        List<SObject> result = QueryArchivedActivityParams.filterActivitiesForParam(testActivities, param);
        
        // Verify results
        Assert.areEqual(3, result.size(), 'Should return 3 activities matching the who ID');
        Assert.areEqual('Owner Match with Who', (String)result[0].get('Subject'), 'First activity should have correct subject');
        Assert.areEqual('Who Match', (String)result[1].get('Subject'), 'Second activity should have correct subject');
        Assert.areEqual('All Match', (String)result[2].get('Subject'), 'Third activity should have correct subject');
    }
    
    /**
     * @description Test filtering when only whatId is specified
     */
    @IsTest
    static void testFilterByWhatIdOnly() {
        // Create test data
        List<SObject> testActivities = createTestTasks();
        
        // Create filter parameters
        QueryArchivedActivityParams param = new QueryArchivedActivityParams();
        param.whatId = '001000000000001';
        
        // Execute test
        List<SObject> result = QueryArchivedActivityParams.filterActivitiesForParam(testActivities, param);
        
        // Verify results
        Assert.areEqual(2, result.size(), 'Should return 2 activities matching the what ID');
        Assert.areEqual('What Match', (String)result[0].get('Subject'), 'First activity should have correct subject');
        Assert.areEqual('All Match', (String)result[1].get('Subject'), 'Second activity should have correct subject');
    }
    
    /**
     * @description Test filtering with multiple criteria (AND logic)
     */
    @IsTest
    static void testFilterByMultipleCriteria() {
        // Create test data
        List<SObject> testActivities = createTestTasks();
        
        // Create filter parameters with all three criteria
        QueryArchivedActivityParams param = new QueryArchivedActivityParams();
        param.ownerId = UserInfo.getUserId();
        param.whoId = '003000000000001';
        param.whatId = '001000000000001';
        
        // Execute test
        List<SObject> result = QueryArchivedActivityParams.filterActivitiesForParam(testActivities, param);
        
        // Verify results - only the activity with ALL criteria should match
        Assert.areEqual(1, result.size(), 'Should return only 1 activity matching all criteria');
        Assert.areEqual('All Match', (String)result[0].get('Subject'), 'Returned activity should have correct subject');
    }
    
    /**
     * @description Test filtering with partial multiple criteria
     */
    @IsTest
    static void testFilterByPartialMultipleCriteria() {
        // Create test data
        List<SObject> testActivities = createTestTasks();
        
        // Create filter parameters with owner and who criteria
        QueryArchivedActivityParams param = new QueryArchivedActivityParams();
        param.ownerId = UserInfo.getUserId();
        param.whoId = '003000000000001';
        
        // Execute test
        List<SObject> result = QueryArchivedActivityParams.filterActivitiesForParam(testActivities, param);
        
        // Verify results - only activities matching BOTH criteria
        Assert.areEqual(2, result.size(), 'Should return 2 activities matching both owner and who');
        Assert.areEqual('Owner Match with Who', (String)result[0].get('Subject'), 'First returned activity should have correct subject');
        Assert.areEqual('All Match', (String)result[1].get('Subject'), 'Second returned activity should have correct subject');
    }
    
    /**
     * @description Test filtering when all parameters are blank (should return empty list)
     */
    @IsTest
    static void testFilterWithAllBlankParameters() {
        // Create test data
        List<SObject> testActivities = createTestTasks();
        
        // Create filter parameters with all blank values
        QueryArchivedActivityParams param = new QueryArchivedActivityParams();
        // All fields left blank
        
        // Execute test
        List<SObject> result = QueryArchivedActivityParams.filterActivitiesForParam(testActivities, param);
        
        // Verify results
        Assert.areEqual(0, result.size(), 'Should return empty list when all parameters are blank');
    }
    
    /**
     * @description Test filtering with empty activity list
     */
    @IsTest
    static void testFilterWithEmptyActivityList() {
        // Create empty activity list
        List<SObject> testActivities = new List<SObject>();
        
        // Create filter parameters
        QueryArchivedActivityParams param = new QueryArchivedActivityParams();
        param.ownerId = UserInfo.getUserId();
        
        // Execute test
        List<SObject> result = QueryArchivedActivityParams.filterActivitiesForParam(testActivities, param);
        
        // Verify results
        Assert.areEqual(0, result.size(), 'Should return empty list when activity list is empty');
    }
    
    /**
     * @description Test filtering with null activity fields
     */
    @IsTest
    static void testFilterWithNullActivityFields() {
        // Create test data with null lookup fields
        List<SObject> testActivities = new List<SObject>{
            new Task(Subject = 'All Null Fields'),
            new Task(OwnerId = UserInfo.getUserId(), Subject = 'Only Owner Set'),
            new Task(WhoId = '003000000000001', Subject = 'Only Who Set'),
            new Task(WhatId = '001000000000001', Subject = 'Only What Set')
        };
        
        // Create filter parameters
        QueryArchivedActivityParams param = new QueryArchivedActivityParams();
        param.ownerId = UserInfo.getUserId();
        
        // Execute test
        List<SObject> result = QueryArchivedActivityParams.filterActivitiesForParam(testActivities, param);
        
        // Verify results
        Assert.areEqual(1, result.size(), 'Should return only activity with matching owner');
        Assert.areEqual('Only Owner Set', (String)result[0].get('Subject'), 'Returned activity should have correct subject');
    }
    
    /**
     * @description Test the paramMatches helper method directly
     */
    @IsTest
    static void testParamMatchesHelper() {
        Id testId = UserInfo.getUserId();
        Id differentId = '005000000000001';
        
        // Test blank parameter (should always match)
        Assert.areEqual(true, QueryArchivedActivityParams.paramMatches(null, testId), 'Null param should match any value');
        Assert.areEqual(true, QueryArchivedActivityParams.paramMatches('', testId), 'Blank param should match any value');
        Assert.areEqual(true, QueryArchivedActivityParams.paramMatches(null, null), 'Null param should match null value');
        
        // Test matching values
        Assert.areEqual(true, QueryArchivedActivityParams.paramMatches(testId, testId), 'Matching IDs should return true');
        
        // Test non-matching values
        Assert.areEqual(false, QueryArchivedActivityParams.paramMatches(testId, differentId), 'Different IDs should return false');
        Assert.areEqual(false, QueryArchivedActivityParams.paramMatches(testId, null), 'Non-blank param should not match null');
    }
    
    /**
     * @description Test the addToSet helper method directly
     */
    @IsTest
    static void testAddToSetHelper() {
        Set<Id> testSet = new Set<Id>();
        Id testId = UserInfo.getUserId();
        
        // Test adding valid ID
        QueryArchivedActivityParams.addToSet(testId, testSet);
        Assert.areEqual(1, testSet.size(), 'Valid ID should be added to set');
        Assert.isTrue(testSet.contains(testId), 'Set should contain the added ID');
        
        // Test adding null ID (should be ignored)
        QueryArchivedActivityParams.addToSet(null, testSet);
        Assert.areEqual(1, testSet.size(), 'Null ID should not be added to set');
        
        // Test adding blank string (should be ignored)
        QueryArchivedActivityParams.addToSet('', testSet);
        Assert.areEqual(1, testSet.size(), 'Blank string should not be added to set');
        
        // Test adding duplicate ID (Set should remain same size)
        QueryArchivedActivityParams.addToSet(testId, testSet);
        Assert.areEqual(1, testSet.size(), 'Duplicate ID should not increase set size');
    }
    
    /**
     * @description Test the IdSets utility class
     */
    @IsTest
    static void testIdSetsUtility() {
        // Create test parameters
        List<QueryArchivedActivityParams> paramsList = new List<QueryArchivedActivityParams>();
        
        QueryArchivedActivityParams param1 = new QueryArchivedActivityParams();
        param1.ownerId = UserInfo.getUserId();
        param1.whoId = '003000000000001';
        paramsList.add(param1);
        
        QueryArchivedActivityParams param2 = new QueryArchivedActivityParams();
        param2.whatId = '001000000000001';
        paramsList.add(param2);
        
        // Test IdSets creation
        QueryArchivedActivityParams.IdSets idSets = QueryArchivedActivityParams.getIdSets(paramsList);
        
        // Verify results
        Assert.areEqual(1, idSets.ownerIds.size(), 'Should contain 1 owner ID');
        Assert.areEqual(1, idSets.whoIds.size(), 'Should contain 1 who ID');
        Assert.areEqual(1, idSets.whatIds.size(), 'Should contain 1 what ID');
        Assert.isTrue(idSets.ownerIds.contains(UserInfo.getUserId()), 'Should contain the test owner ID');
        Assert.isTrue(idSets.whoIds.contains('003000000000001'), 'Should contain the test who ID');
        Assert.isTrue(idSets.whatIds.contains('001000000000001'), 'Should contain the test what ID');
    }
    
    // ==========================================================================
    // TASK INVOCABLE METHOD TESTS
    // ==========================================================================
    
    /**
     * @description Test the main queryTask method for basic coverage
     * Note: This won't return actual archived records, just tests the method flow
     */
    @IsTest
    static void testQueryTaskMethod() {
        // Create test parameters
        QueryArchivedActivityParams param1 = new QueryArchivedActivityParams();
        param1.ownerId = UserInfo.getUserId();
        param1.queryLimit = 100;
        
        QueryArchivedActivityParams param2 = new QueryArchivedActivityParams();
        param2.whoId = '003000000000001';
        
        List<QueryArchivedActivityParams> paramsList = new List<QueryArchivedActivityParams>{param1, param2};
        
        // Execute test (will query but likely return no results since no archived tasks exist)
        Test.startTest();
        List<QueryArchivedTasks.Result> results = QueryArchivedTasks.queryTask(paramsList);
        Test.stopTest();
        
        // Verify structure
        Assert.areEqual(2, results.size(), 'Should return one result per parameter set');
        Assert.isNotNull(results[0].tasks, 'First result should contain task list');
        Assert.isNotNull(results[1].tasks, 'Second result should contain task list');
        // Note: Task lists will likely be empty since no archived tasks exist in test context
    }
    
    // ==========================================================================
    // EVENT INVOCABLE METHOD TESTS
    // ==========================================================================
    
    /**
     * @description Test the main queryEvent method for basic coverage
     * Note: This won't return actual archived records, just tests the method flow
     */
    @IsTest
    static void testQueryEventMethod() {
        // Create test parameters
        QueryArchivedActivityParams param1 = new QueryArchivedActivityParams();
        param1.ownerId = UserInfo.getUserId();
        param1.queryLimit = 100;
        
        QueryArchivedActivityParams param2 = new QueryArchivedActivityParams();
        param2.whoId = '003000000000001';
        
        List<QueryArchivedActivityParams> paramsList = new List<QueryArchivedActivityParams>{param1, param2};
        
        // Execute test (will query but likely return no results since no archived events exist)
        Test.startTest();
        List<QueryArchivedEvents.Result> results = QueryArchivedEvents.queryEvent(paramsList);
        Test.stopTest();
        
        // Verify structure
        Assert.areEqual(2, results.size(), 'Should return one result per parameter set');
        Assert.isNotNull(results[0].events, 'First result should contain event list');
        Assert.isNotNull(results[1].events, 'Second result should contain event list');
        // Note: Event lists will likely be empty since no archived events exist in test context
    }
}