namespace TaskTracker.Enums;

/// <summary>
/// Можливі статуси життєвого циклу робочого елемента.
/// </summary>
public enum WorkItemStatus : byte
{
    Todo,
    InProgress,
    InReview,
    Done,
    Blocked
}
