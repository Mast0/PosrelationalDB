/// Учасник команди розробки (збережений клас %Persistent).
Class TaskTracker.Model.Developer Extends (%Persistent, %Populate)
{

Property CorporateId As %String(MINLEN = 3, POPSPEC = "##class(TaskTracker.Model.PopUtils).CorporateIdGen()") [ Required ];

Index CorporateIdIndex On CorporateId [ Unique ];

Property FullName As %String(MAXLEN = 120, POPSPEC = "Name()") [ Required ];

Property Role As %String(POPSPEC = "##class(TaskTracker.Model.PopUtils).RoleGen()") [ Required ];

Property HourlyRate As %Numeric(MAXVAL = 10000, MINVAL = 10, POPSPEC = "Integer(50,1500)") [ Required ];

Property YearsOfExperience As %Integer(MAXVAL = 60, MINVAL = 0, POPSPEC = "Integer(1,15)");

/// Вбудований об'єкт контактів (%SerialObject).
Property Contacts As TaskTracker.Model.ContactInfo;

/// Колекція-масив рівнів володіння навичками (ключ — назва навички, значення — рівень 1..10).
Property SkillLevels As array Of %Integer(MAXVAL = 10, MINVAL = 1, POPSPEC = "##class(TaskTracker.Model.PopUtils).SkillLevelGen():3:##class(TaskTracker.Model.PopUtils).SkillKeyGen()");

}
