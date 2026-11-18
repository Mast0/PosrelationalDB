namespace TaskTracker.Enums;

/// <summary>
/// Рівень критичності багу.
/// </summary>
public enum BugSeverity : byte
{
    Minor,
    Major,
    Critical,
    Blocker
}
