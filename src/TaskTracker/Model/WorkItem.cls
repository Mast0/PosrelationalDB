/// Абстрактний базовий клас для всіх типів задач у трекері.
Class TaskTracker.Model.WorkItem Extends (%Persistent, %Populate) [ Abstract ]
{

Property Code As %String(MINLEN = 3, POPSPEC = "##class(TaskTracker.Model.PopUtils).WorkItemCodeGen()") [ Required ];

Index CodeIndex On Code [ Unique ];

Property Title As %String(MAXLEN = 200, POPSPEC = "Title()") [ Required ];

Property Status As %String(VALUELIST = ",Todo,InProgress,InReview,Done,Blocked") [ Required ];

Property Priority As %String(VALUELIST = ",Low,Medium,High,Critical");

Property BaseHours As %Numeric(MAXVAL = 500, MINVAL = 0.5, POPSPEC = "Integer(1,40)");

Property CreatedAt As %Date(POPSPEC = "Date(67000,67900)");

Property Tags As list Of %String(MAXLEN = 60, POPSPEC = "##class(TaskTracker.Model.PopUtils).TagGen():3");

Property DetailedSpec As %Stream.GlobalCharacter;

Property Attachment As %Stream.GlobalBinary;

/// Обчислювана орієнтовна вартість виконання задачі (BaseHours * ставка виконавця).
Property EstimatedCost As %Numeric [ Calculated, SqlComputeCode = { Set {*}=##class(TaskTracker.Model.WorkItem).CalcEstimatedCost({BaseHours},{Assignee}) }, SqlComputed ];

Property Assignee As TaskTracker.Model.Developer;

/// Незалежний зв'язок зі спринтом (one-many).
Relationship Sprint As TaskTracker.Model.Sprint [ Cardinality = one, Inverse = Items ];

Index SprintIndex On Sprint;

/// Коментарі до задачі (parent-children).
Relationship Comments As TaskTracker.Model.Comment [ Cardinality = children, Inverse = WorkItem ];

/// Геттер обчислюваної вартості виконання (підтримує також незбережене посилання в пам'яті).
Method EstimatedCostGet() As %Numeric
{
    If (..BaseHours = "") || '$IsObject(..Assignee) {
        Return 0
    }
    Return $Normalize(..BaseHours * ..Assignee.HourlyRate, 2)
}

/// Метод розрахунку вартості для SQL-обчислення властивості EstimatedCost.
ClassMethod CalcEstimatedCost(baseHours As %Numeric, assigneeId As %String) As %Numeric
{
    If (baseHours = "") || (assigneeId = "") {
        Return 0
    }
    Set dev = ##class(TaskTracker.Model.Developer).%OpenId(assigneeId)
    If '$IsObject(dev) {
        Return 0
    }
    Return $Normalize(baseHours * dev.HourlyRate, 2)
}

/// Заповнення потоків даних і посилань на Sprint та Assignee під час автогенерації.
Method OnPopulate() As %Status
{
    Do ..DetailedSpec.WriteLine(##class(TaskTracker.Model.PopUtils).SpecTextGen())
    Do ..Attachment.Write(##class(TaskTracker.Model.PopUtils).BinaryPayloadGen())

    If '$IsObject(..Assignee) {
        Set devId = ##class(TaskTracker.Model.PopUtils).RandomDeveloperId()
        If devId '= "" {
            Do ..AssigneeSetObjectId(devId)
        }
    }
    If '$IsObject(..Sprint) {
        Set sprId = ##class(TaskTracker.Model.PopUtils).RandomSprintId()
        If sprId '= "" {
            Do ..SprintSetObjectId(sprId)
        }
    }
    Return $$$OK
}

/// Пошук задач за статусом з використанням неявних з'єднань (->).
Query ByStatus(status As %String = "Todo") As %SQLQuery(CONTAINID = 1)
{
SELECT %ID, Code, Title, Status, Priority, BaseHours, EstimatedCost, Assignee->FullName AS AssigneeName, Sprint->Project->Key AS ProjectKey
FROM TaskTracker_Model.WorkItem
WHERE Status = :status
ORDER BY Code
}

/// COS-запит (%Query): відбір ресурсомістких задач з розрахунковою вартістю не нижче minCost.
Query HighCostItems(minCost As %Numeric = 500) As %Query(ROWSPEC = "Code:%String,Title:%String,Status:%String,AssigneeName:%String,ProjectKey:%String,EstimatedCost:%Numeric")
{
}

ClassMethod HighCostItemsExecute(ByRef qHandle As %Binary, minCost As %Numeric = 500) As %Status
{
    Kill qHandle
    Set rowIdx = 0
    Set id = ""
    For {
        Set id = $Order(^TaskTracker.Model.WorkItemD(id))
        Quit:id=""
        Set obj = ##class(TaskTracker.Model.WorkItem).%OpenId(id)
        Continue:'$IsObject(obj)
        If obj.EstimatedCost >= minCost {
            Set rowIdx = rowIdx + 1
            Set assigneeName = $Select($IsObject(obj.Assignee):obj.Assignee.FullName, 1:"")
            Set projKey = $Select($IsObject(obj.Sprint)&&$IsObject(obj.Sprint.Project):obj.Sprint.Project.Key, 1:"")
            Set qHandle(rowIdx) = $ListBuild(obj.Code, obj.Title, obj.Status, assigneeName, projKey, obj.EstimatedCost)
        }
    }
    Set qHandle("currRow") = 1
    Return $$$OK
}

ClassMethod HighCostItemsFetch(ByRef qHandle As %Binary, ByRef Row As %List, ByRef AtEnd As %Integer = 0) As %Status [ PlaceAfter = HighCostItemsExecute ]
{
    Set idx = $Get(qHandle("currRow"), 1)
    If $Data(qHandle(idx)) {
        Set Row = qHandle(idx)
        Set qHandle("currRow") = idx + 1
        Set AtEnd = 0
    } Else {
        Set Row = ""
        Set AtEnd = 1
    }
    Return $$$OK
}

ClassMethod HighCostItemsClose(ByRef qHandle As %Binary) As %Status [ PlaceAfter = HighCostItemsExecute ]
{
    Kill qHandle
    Return $$$OK
}

/// Динамічний SQL-пошук задач (%SQL.Statement) із довільною комбінацією фільтрів і неявним з'єднанням (->).
ClassMethod SearchDynamic(status As %String = "", projectKey As %String = "", minHours As %Numeric = 0, showOutput As %Boolean = 1) As %Integer
{
    Set sql = "SELECT Code, Title, Status, BaseHours, EstimatedCost, Assignee->FullName AS AssigneeName, Sprint->Project->Key AS ProjectKey, Sprint->Number AS SprintNum FROM TaskTracker_Model.WorkItem WHERE 1=1"
    Set args = 0
    If status '= "" {
        Set sql = sql_" AND Status = ?"
        Set args($Increment(args)) = status
    }
    If projectKey '= "" {
        Set sql = sql_" AND Sprint->Project->Key = ?"
        Set args($Increment(args)) = projectKey
    }
    If minHours > 0 {
        Set sql = sql_" AND BaseHours >= ?"
        Set args($Increment(args)) = minHours
    }
    Set sql = sql_" ORDER BY EstimatedCost DESC, Code"

    Set stmt = ##class(%SQL.Statement).%New()
    Set sc = stmt.%Prepare(sql)
    If $$$ISERR(sc) {
        If showOutput {
            Do $System.Status.DisplayError(sc)
        }
        Return 0
    }
    Set rs = stmt.%Execute(args...)
    If rs.%SQLCODE < 0 {
        If showOutput {
            Write "Помилка динамічного запиту, SQLCODE=",rs.%SQLCODE,!
        }
        Return 0
    }

    Set count = 0
    While rs.%Next() {
        Set count = count + 1
        If showOutput {
            Write "  ",rs.%Get("Code")," (",rs.%Get("ProjectKey")," #",rs.%Get("SprintNum"),") | ",rs.%Get("Title")," | ",rs.%Get("Status")," | ",rs.%Get("BaseHours")," год | ",rs.%Get("EstimatedCost")," грн | ",rs.%Get("AssigneeName"),!
        }
    }
    Return count
}

/// Оновлення статусу задачі за її кодом
ClassMethod UpdateStatusByCode(code As %String, newStatus As %String) As %Status
{
    New SQLCODE
    &sql(UPDATE TaskTracker_Model.WorkItem
         SET Status = :newStatus
         WHERE Code = :code)
    If SQLCODE = 0 {
        Return $$$OK
    }
    If SQLCODE = 100 {
        Return $$$ERROR($$$GeneralError, "Задачу не знайдено: "_code)
    }
    Return $$$ERROR($$$GeneralError, "Помилка оновлення статусу, SQLCODE="_SQLCODE)
}

/// Тригер аудиту створення, зміни статусу та видалення задач у глобалі ^TaskTrackerAudit.
Trigger AuditWorkItemChanges [ Event = INSERT/UPDATE/DELETE, Foreach = row/object, Time = AFTER ]
{
    Set op = {%%OPERATION}
    Set oldStatus = $Select(op="INSERT":"", 1:{Status*O})
    Set newStatus = $Select(op="DELETE":"", 1:{Status*N})
    Set seq = $Increment(^TaskTrackerAudit)
    Set ^TaskTrackerAudit(seq) = $ListBuild($ZDateTime($Horolog, 3), op, {%%ID}, {Code}, oldStatus, newStatus)
}

/// Очищення журналу аудиту тригера.
ClassMethod ClearAuditLog()
{
    Kill ^TaskTrackerAudit
    Quit
}

/// Виведення записів журналу аудиту тригера з глобала ^TaskTrackerAudit.
ClassMethod PrintAuditLog() As %Integer
{
    Set count = 0
    Set seq = ""
    For {
        Set seq = $Order(^TaskTrackerAudit(seq))
        Quit:seq=""
        Set entry = ^TaskTrackerAudit(seq)
        Set count = count + 1
        Write "  #",seq," [",$List(entry, 1),"] ",$List(entry, 2)," | ID=",$List(entry, 3)," | Code=",$List(entry, 4)," | Status: '",$List(entry, 5),"' -> '",$List(entry, 6),"'",!
    }
    Return count
}

}
