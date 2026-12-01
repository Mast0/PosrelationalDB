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

}
