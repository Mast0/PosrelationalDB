/// ІТ-проєкт, що містить команду розробників та спринти.
Class TaskTracker.Model.Project Extends (%Persistent, %Populate)
{

Property Key As %String(MAXLEN = 16, MINLEN = 2, POPSPEC = "##class(TaskTracker.Model.PopUtils).ProjectKeyGen()") [ Required ];

Index KeyIndex On Key [ IdKey, Unique ];

Property Name As %String(MAXLEN = 150, POPSPEC = "Company()") [ Required ];

Property AllocatedBudget As %Numeric(MINVAL = 0, POPSPEC = "Integer(10000,200000)");

Property TeamLead As TaskTracker.Model.Developer;

Property Team As list Of TaskTracker.Model.Developer(POPSPEC = ":3");

/// Дочірні спринти проєкту (відношення parent-children, каскадне видалення).
Relationship Sprints As TaskTracker.Model.Sprint [ Cardinality = children, Inverse = Project ];

/// Вибірка проєктів із бюджетом не меншим за заданий
Query ByMinBudget(minBudget As %Numeric = 0) As %SQLQuery(CONTAINID = 1)
{
SELECT %ID, Key, Name, AllocatedBudget, TeamLead->FullName AS TeamLeadName, TeamLead->Contacts_Email AS LeadEmail
FROM TaskTracker_Model.Project
WHERE AllocatedBudget >= :minBudget
ORDER BY AllocatedBudget DESC
}

/// Оновлення виділеного бюджету проєкту за ключем
ClassMethod UpdateBudgetByKey(projectKey As %String, newBudget As %Numeric) As %Status
{
    New SQLCODE
    &sql(UPDATE TaskTracker_Model.Project
         SET AllocatedBudget = :newBudget
         WHERE Key = :projectKey)
    If SQLCODE = 0 {
        Return $$$OK
    }
    If SQLCODE = 100 {
        Return $$$ERROR($$$GeneralError, "Проєкт не знайдено: "_projectKey)
    }
    Return $$$ERROR($$$GeneralError, "Помилка оновлення бюджету, SQLCODE="_SQLCODE)
}

/// Виведення задач проєкту через курсор вбудованого SQL та ланцюжок неявних з'єднань (->).
ClassMethod PrintProjectTasks(projectKey As %String, showOutput As %Boolean = 1) As %Integer
{
    New SQLCODE
    Set rowCount = 0
    &sql(DECLARE ProjectTasksCursor CURSOR FOR
         SELECT Code, Title, Status, Assignee->FullName, Sprint->Number, EstimatedCost
         INTO :code, :title, :status, :devName, :sprintNum, :cost
         FROM TaskTracker_Model.WorkItem
         WHERE Sprint->Project->Key = :projectKey
         ORDER BY Sprint->Number, Code)
    &sql(OPEN ProjectTasksCursor)
    If SQLCODE '= 0 {
        Quit 0
    }
    For {
        &sql(FETCH ProjectTasksCursor)
        Quit:SQLCODE'=0
        Set rowCount = rowCount + 1
        If showOutput {
            Write "  [Спринт #",sprintNum,"] ",code," | ",title," | ",status," | Виконавець: ",devName," | Вартість: ",cost,!
        }
    }
    &sql(CLOSE ProjectTasksCursor)
    Return rowCount
}

}
