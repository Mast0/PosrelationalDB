namespace TaskTracker.Models;

/// <summary>
/// Коментар або службова нотатка до робочої задачі.
/// </summary>
public class Comment
{
    // Приватна властивість для відстеження кількості редагувань тексту коментаря
    private int EditCount { get; set; }

    // Публічні властивості простих типів та посилання на об'єкт Developer
    public int Id { get; set; }
    public Developer Author { get; set; }
    public string Text { get; set; }
    public DateTime CreatedAt { get; set; }
    public bool IsInternalNote { get; set; }

    /// <summary>
    /// Створює новий коментар із перевіркою непорожнього тексту.
    /// </summary>
    public Comment(int id, Developer author, string text, bool isInternalNote = false)
    {
        Id = id;
        Author = author ?? throw new ArgumentNullException(nameof(author));
        Text = SanitizeText(text);
        CreatedAt = DateTime.Now;
        IsInternalNote = isInternalNote;
        EditCount = 0;
    }

    // Приватний метод очищення та перевірки тексту коментаря
    private string SanitizeText(string rawText)
    {
        if (string.IsNullOrWhiteSpace(rawText))
            throw new ArgumentException("Текст коментаря не може бути порожнім.", nameof(rawText));

        return rawText.Trim();
    }

    /// <summary>
    /// Публічний метод редагування тексту коментаря з оновленням приватного лічильника редагувань.
    /// </summary>
    public void EditText(string newText)
    {
        Text = SanitizeText(newText);
        EditCount++;
    }

    /// <summary>
    /// Формує зручний для виведення рядок коментаря з міткою типу та кількістю редагувань.
    /// </summary>
    public string FormatDisplay()
    {
        string visibility = IsInternalNote ? "[Внутрішня нотатка]" : "[Публічний коментар]";
        string editedMark = EditCount > 0 ? $" (ред. {EditCount})" : string.Empty;
        return $"#{Id} [{CreatedAt:yyyy-MM-dd HH:mm}] {visibility} {Author.FullName}{editedMark}: {Text}";
    }
}
