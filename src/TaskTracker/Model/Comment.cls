/// Коментар або службова нотатка до робочої задачі.
Class TaskTracker.Model.Comment Extends %Persistent
{

Property Text As %String(MAXLEN = 1000) [ Required ];

Property CreatedAt As %TimeStamp;

Property IsInternal As %Boolean;

Property Author As TaskTracker.Model.Developer;

/// Батьківська задача з каскадним видаленням.
Relationship WorkItem As TaskTracker.Model.WorkItem [ Cardinality = parent, Inverse = Comments ];

}
