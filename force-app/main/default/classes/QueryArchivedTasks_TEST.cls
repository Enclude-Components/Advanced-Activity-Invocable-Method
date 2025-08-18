/**
 * @description     Test class for QueryArchivedTasks
 * @author          Brandon DeMatteis, Enclude
 * @since           18/08/2025
 */
@SuppressWarnings('PMD.AvoidHardcodingId')
@IsTest
private class QueryArchivedTasks_TEST {
    /**
     * @description Test filtering when only ownerId is specified
     */
    @IsTest
    static void testFilterByOwnerIdOnly() {
        // Create test data
        Id testOwnerId = UserInfo.getUserId();
        Id otherOwnerId = '005000000000001'; // Different user ID
        
        List<Task> testTasks = new List<Task>{
            new Task(OwnerId = testOwnerId, Subject = 'Owner Match'),
            new Task(OwnerId = otherOwnerId, Subject = 'Owner No Match'),
            new Task(OwnerId = testOwnerId, WhoId = '003000000000001', Subject = 'Owner Match with Who')
        };
        
        // Create filter parameters
        QueryArchivedTasks.Params param = new QueryArchivedTasks.Params();
        param.ownerId = testOwnerId;
        
        // Execute test
        List<Task> result = QueryArchivedTasks.filterTasksForParam(testTasks, param);
        
        // Verify results
        Assert.areEqual(2, result.size(), 'Should return 2 tasks matching the owner');
        Assert.areEqual('Owner Match', result[0].Subject, 'First task should have correct subject');
        Assert.areEqual('Owner Match with Who', result[1].Subject, 'Second task should have correct subject');
    }
    /**
     * @description Test filtering when only whoId is specified
     */
    @IsTest
    static void testFilterByWhoIdOnly() {
        // Create test data
        Id testWhoId = '003000000000001'; // Contact ID
        Id otherWhoId = '003000000000002';
        
        List<Task> testTasks = new List<Task>{
            new Task(WhoId = testWhoId, Subject = 'Who Match'),
            new Task(WhoId = otherWhoId, Subject = 'Who No Match'),
            new Task(WhatId = '001000000000001', Subject = 'No Who ID'),
            new Task(WhoId = testWhoId, WhatId = '001000000000001', Subject = 'Who Match with What')
        };
        
        // Create filter parameters
        QueryArchivedTasks.Params param = new QueryArchivedTasks.Params();
        param.whoId = testWhoId;
        
        // Execute test
        List<Task> result = QueryArchivedTasks.filterTasksForParam(testTasks, param);
        
        // Verify results
        Assert.areEqual(2, result.size(), 'Should return 2 tasks matching the who ID');
        Assert.areEqual('Who Match', result[0].Subject, 'First task should have correct subject');
        Assert.areEqual('Who Match with What', result[1].Subject, 'Second task should have correct subject');
    }
    /**
     * @description Test filtering when only whatId is specified
     */
    @IsTest
    static void testFilterByWhatIdOnly() {
        // Create test data
        Id testWhatId = '001000000000001'; // Account ID
        Id otherWhatId = '001000000000002';
        
        List<Task> testTasks = new List<Task>{
            new Task(WhatId = testWhatId, Subject = 'What Match'),
            new Task(WhatId = otherWhatId, Subject = 'What No Match'),
            new Task(WhoId = '003000000000001', Subject = 'No What ID'),
            new Task(WhatId = testWhatId, OwnerId = UserInfo.getUserId(), Subject = 'What Match with Owner')
        };
        
        // Create filter parameters
        QueryArchivedTasks.Params param = new QueryArchivedTasks.Params();
        param.whatId = testWhatId;
        
        // Execute test
        List<Task> result = QueryArchivedTasks.filterTasksForParam(testTasks, param);
        
        // Verify results
        Assert.areEqual(2, result.size(), 'Should return 2 tasks matching the what ID');
        Assert.areEqual('What Match', result[0].Subject, 'First task should have correct subject');
        Assert.areEqual('What Match with Owner', result[1].Subject, 'Second task should have correct subject');
    }
    /**
     * @description Test filtering with multiple criteria (AND logic)
     */
    @IsTest
    static void testFilterByMultipleCriteria() {
        // Create test data
        Id testOwnerId = UserInfo.getUserId();
        Id testWhoId = '003000000000001';
        Id testWhatId = '001000000000001';
        
        List<Task> testTasks = new List<Task>{
            new Task(OwnerId = testOwnerId, WhoId = testWhoId, WhatId = testWhatId, Subject = 'All Match'),
            new Task(OwnerId = testOwnerId, WhoId = testWhoId, Subject = 'Owner and Who Match'),
            new Task(OwnerId = testOwnerId, WhatId = testWhatId, Subject = 'Owner and What Match'),
            new Task(WhoId = testWhoId, WhatId = testWhatId, Subject = 'Who and What Match'),
            new Task(OwnerId = testOwnerId, Subject = 'Only Owner Match'),
            new Task(Subject = 'No Matches')
        };
        
        // Create filter parameters with all three criteria
        QueryArchivedTasks.Params param = new QueryArchivedTasks.Params();
        param.ownerId = testOwnerId;
        param.whoId = testWhoId;
        param.whatId = testWhatId;
        
        // Execute test
        List<Task> result = QueryArchivedTasks.filterTasksForParam(testTasks, param);
        
        // Verify results - only the task with ALL criteria should match
        Assert.areEqual(1, result.size(), 'Should return only 1 task matching all criteria');
        Assert.areEqual('All Match', result[0].Subject, 'Returned task should have correct subject');
    }
    /**
     * @description Test filtering with partial multiple criteria
     */
    @IsTest
    static void testFilterByPartialMultipleCriteria() {
        // Create test data
        Id testOwnerId = UserInfo.getUserId();
        Id testWhoId = '003000000000001';
        
        List<Task> testTasks = new List<Task>{
            new Task(OwnerId = testOwnerId, WhoId = testWhoId, Subject = 'Both Match'),
            new Task(OwnerId = testOwnerId, WhoId = '003000000000002', Subject = 'Owner Match, Who Different'),
            new Task(OwnerId = '005000000000002', WhoId = testWhoId, Subject = 'Who Match, Owner Different'),
            new Task(OwnerId = testOwnerId, WhatId = '001000000000001', Subject = 'Owner Match, No Who'),
            new Task(WhoId = testWhoId, WhatId = '001000000000001', Subject = 'Who Match, No Owner')
        };
        
        // Create filter parameters with owner and who criteria
        QueryArchivedTasks.Params param = new QueryArchivedTasks.Params();
        param.ownerId = testOwnerId;
        param.whoId = testWhoId;
        
        // Execute test
        List<Task> result = QueryArchivedTasks.filterTasksForParam(testTasks, param);
        
        // Verify results - only tasks matching BOTH criteria
        Assert.areEqual(1, result.size(), 'Should return only 1 task matching both owner and who');
        Assert.areEqual('Both Match', result[0].Subject, 'Returned task should have correct subject');
    }
    /**
     * @description Test filtering when all parameters are blank (should return empty list)
     */
    @IsTest
    static void testFilterWithAllBlankParameters() {
        // Create test data
        List<Task> testTasks = new List<Task>{
            new Task(OwnerId = UserInfo.getUserId(), Subject = 'Has Owner'),
            new Task(WhoId = '003000000000001', Subject = 'Has Who'),
            new Task(WhatId = '001000000000001', Subject = 'Has What')
        };
        
        // Create filter parameters with all blank values
        QueryArchivedTasks.Params param = new QueryArchivedTasks.Params();
        // All fields left blank
        
        // Execute test
        List<Task> result = QueryArchivedTasks.filterTasksForParam(testTasks, param);
        
        // Verify results
        Assert.areEqual(0, result.size(), 'Should return empty list when all parameters are blank');
    }
    /**
     * @description Test filtering with empty task list
     */
    @IsTest
    static void testFilterWithEmptyTaskList() {
        // Create empty task list
        List<Task> testTasks = new List<Task>();
        
        // Create filter parameters
        QueryArchivedTasks.Params param = new QueryArchivedTasks.Params();
        param.ownerId = UserInfo.getUserId();
        
        // Execute test
        List<Task> result = QueryArchivedTasks.filterTasksForParam(testTasks, param);
        
        // Verify results
        Assert.areEqual(0, result.size(), 'Should return empty list when task list is empty');
    }
    /**
     * @description Test filtering with null task fields
     */
    @IsTest
    static void testFilterWithNullTaskFields() {
        // Create test data with null lookup fields
        List<Task> testTasks = new List<Task>{
            new Task(Subject = 'All Null Fields'),
            new Task(OwnerId = UserInfo.getUserId(), Subject = 'Only Owner Set'),
            new Task(WhoId = '003000000000001', Subject = 'Only Who Set'),
            new Task(WhatId = '001000000000001', Subject = 'Only What Set')
        };
        
        // Create filter parameters
        QueryArchivedTasks.Params param = new QueryArchivedTasks.Params();
        param.ownerId = UserInfo.getUserId();
        
        // Execute test
        List<Task> result = QueryArchivedTasks.filterTasksForParam(testTasks, param);
        
        // Verify results
        Assert.areEqual(1, result.size(), 'Should return only task with matching owner');
        Assert.areEqual('Only Owner Set', result[0].Subject, 'Returned task should have correct subject');
    }
    /**
     * @description Test the paramMatches helper method directly
     */
    @IsTest
    static void testParamMatchesHelper() {
        Id testId = UserInfo.getUserId();
        Id differentId = '005000000000001';
        
        // Test blank parameter (should always match)
        Assert.areEqual(true, QueryArchivedTasks.paramMatches(null, testId), 'Null param should match any value');
        Assert.areEqual(true, QueryArchivedTasks.paramMatches('', testId), 'Blank param should match any value');
        Assert.areEqual(true, QueryArchivedTasks.paramMatches(null, null), 'Null param should match null value');
        
        // Test matching values
        Assert.areEqual(true, QueryArchivedTasks.paramMatches(testId, testId), 'Matching IDs should return true');
        
        // Test non-matching values
        Assert.areEqual(false, QueryArchivedTasks.paramMatches(testId, differentId), 'Different IDs should return false');
        Assert.areEqual(false, QueryArchivedTasks.paramMatches(testId, null), 'Non-blank param should not match null');
    }
    /**
     * @description Test the addToSet helper method directly
     */
    @IsTest
    static void testAddToSetHelper() {
        Set<Id> testSet = new Set<Id>();
        Id testId = UserInfo.getUserId();
        
        // Test adding valid ID
        QueryArchivedTasks.addToSet(testId, testSet);
        Assert.areEqual(1, testSet.size(), 'Valid ID should be added to set');
        Assert.isTrue(testSet.contains(testId), 'Set should contain the added ID');
        
        // Test adding null ID (should be ignored)
        QueryArchivedTasks.addToSet(null, testSet);
        Assert.areEqual(1, testSet.size(), 'Null ID should not be added to set');
        
        // Test adding blank string (should be ignored)
        QueryArchivedTasks.addToSet('', testSet);
        Assert.areEqual(1, testSet.size(), 'Blank string should not be added to set');
        
        // Test adding duplicate ID (Set should remain same size)
        QueryArchivedTasks.addToSet(testId, testSet);
        Assert.areEqual(1, testSet.size(), 'Duplicate ID should not increase set size');
    }
    /**
     * @description Test the main queryTask method for basic coverage
     * Note: This won't return actual archived records, just tests the method flow
     */
    @IsTest
    static void testQueryTaskMethod() {
        // Create test parameters
        QueryArchivedTasks.Params param1 = new QueryArchivedTasks.Params();
        param1.ownerId = UserInfo.getUserId();
        param1.queryLimit = 100;
        
        QueryArchivedTasks.Params param2 = new QueryArchivedTasks.Params();
        param2.whoId = '003000000000001';
        
        List<QueryArchivedTasks.Params> paramsList = new List<QueryArchivedTasks.Params>{param1, param2};
        
        // Execute test (will query but likely return no results since no archived tasks exist)
        Test.startTest();
        List<QueryArchivedTasks.Result> results = QueryArchivedTasks.queryTask(paramsList);
        Test.stopTest();
        
        // Verify structure
        Assert.areEqual(2, results.size(), 'Should return one result per parameter set');
        Assert.isNotNull(results[0].tasks, 'First result should contain task list');
        Assert.isNotNull(results[1].tasks, 'Second result should contain task list');
    }
}