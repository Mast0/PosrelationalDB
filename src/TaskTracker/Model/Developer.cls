/// Учасник команди розробки (збережений клас %Persistent).
Class TaskTracker.Model.Developer Extends %Persistent
{

Property CorporateId As %String [ Required ];

Index CorporateIdIndex On CorporateId [ Unique ];

Property FullName As %String(MAXLEN = 120) [ Required ];

Property Role As %String [ Required ];

Property HourlyRate As %Numeric [ Required ];

Property YearsOfExperience As %Integer;

/// Вбудований об'єкт контактів (%SerialObject).
Property Contacts As TaskTracker.Model.ContactInfo;

/// Колекція-масив рівнів володіння навичками (ключ — назва навички, значення — рівень 1..10).
Property SkillLevels As array Of %Integer;

}
