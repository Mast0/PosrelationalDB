/// Абстрактний базовий клас для всіх типів задач у трекері.
Class TaskTracker.Model.WorkItem Extends %Persistent [ Abstract ]
{

Property Code As %String [ Required ];

Index CodeIndex On Code [ Unique ];

Property Title As %String(MAXLEN = 200) [ Required ];

Property Status As %String [ Required ];

Property Priority As %String;

Property BaseHours As %Numeric;

Property CreatedAt As %Date;

Property Tags As list Of %String;

Property DetailedSpec As %Stream.GlobalCharacter;

Property Attachment As %Stream.GlobalBinary;

/// Обчислювана орієнтовна вартість виконання задачі (BaseHours * ставка виконавця).
Property EstimatedCost As %Numeric [ Calculated, SqlComputeCode = { Set {*}=##class(TaskTracker.Model.WorkItem).CalcEstimatedCost({BaseHours},{Assignee}) }, SqlComputed ];

Property Assignee As TaskTracker.Model.Developer;

/// Незалежний зв'язок зі спринтом (one-many).
Relationship Sprint As TaskTracker.Model.Sprint [ Cardinality = one, Inverse = Items ];

Index SprintIndex On Sprint;

/// Коментарі до задачі.
Relationship Comments As TaskTracker.Model.Comment [ Cardinality = children, Inverse = WorkItem ];

Method EstimatedCostGet() As %Numeric
{
    If (..BaseHours = "") || '$IsObject(..Assignee) {
        Return 0
    }
    Return $Normalize(..BaseHours * ..Assignee.HourlyRate, 2)
}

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

}
