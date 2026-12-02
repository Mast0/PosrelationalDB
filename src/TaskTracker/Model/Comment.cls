/// Коментар або службова нотатка до робочої задачі.
Class TaskTracker.Model.Comment Extends (%Persistent, %Populate)
{

Property Text As %String(MAXLEN = 1000, POPSPEC = "Mission()") [ Required ];

Property CreatedAt As %TimeStamp;

Property IsInternal As %Boolean;

Property Author As TaskTracker.Model.Developer;

/// Батьківська задача (parent-children, каскадне видалення).
Relationship WorkItem As TaskTracker.Model.WorkItem [ Cardinality = parent, Inverse = Comments ];

/// Автоматичне заповнення часу створення та посилань при генерації даних.
Method OnPopulate() As %Status
{
    Set ..CreatedAt = $ZDateTime($Horolog, 3)
    If '$IsObject(..Author) {
        Set devId = ##class(TaskTracker.Model.PopUtils).RandomDeveloperId()
        If devId '= "" {
            Do ..AuthorSetObjectId(devId)
        }
    }
    If '$IsObject(..WorkItem) {
        Set wiId = ##class(TaskTracker.Model.PopUtils).RandomWorkItemId()
        If wiId '= "" {
            Do ..WorkItemSetObjectId(wiId)
        }
    }
    Return $$$OK
}

/// Коментарі до конкретної задачі за її кодом через неявне з'єднання.
Query ByWorkItemCode(itemCode As %String) As %SQLQuery(CONTAINID = 1)
{
SELECT %ID, WorkItem->Code AS WorkItemCode, WorkItem->Title AS WorkItemTitle, Author->FullName AS AuthorName, IsInternal, CreatedAt, Text
FROM TaskTracker_Model.Comment
WHERE WorkItem->Code = :itemCode
ORDER BY CreatedAt
}

}
