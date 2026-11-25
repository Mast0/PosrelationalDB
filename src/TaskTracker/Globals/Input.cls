/// Зчитування та валідація параметрів із клавіатури.
Class TaskTracker.Globals.Input
{

/// Зчитування непорожнього рядка.
ClassMethod ReadNonEmpty(prompt As %String) As %String
{
    For {
        Write prompt
        Read raw
        Write !
        Set val = $ZStrip(raw, "<>W")
        If val '= "" {
            Return val
        }
        Write "Помилка: значення не може бути порожнім.",!
    }
    Return ""
}

/// Зчитування необов'язкового рядка (Enter повертає порожній рядок).
ClassMethod ReadOptional(prompt As %String) As %String
{
    Write prompt
    Read raw
    Write !
    Return $ZStrip(raw, "<>W")
}

/// Зчитування цілого додатного числа.
ClassMethod ReadPositiveInt(prompt As %String) As %Integer
{
    For {
        Write prompt
        Read raw
        Write !
        Set raw = $ZStrip(raw, "<>W")
        If $IsValidNum(raw) && (+raw > 0) && (+raw = (+raw \ 1)) {
            Return +raw
        }
        Write "Помилка: введіть ціле додатне число.",!
    }
    Return 1
}

/// Зчитування додатного числа (цілого або дробового).
ClassMethod ReadPositiveNum(prompt As %String) As %Numeric
{
    For {
        Write prompt
        Read raw
        Write !
        Set raw = $ZStrip(raw, "<>W")
        If $IsValidNum(raw) && (+raw > 0) {
            Return +raw
        }
        Write "Помилка: введіть додатне число (напр. 12.5).",!
    }
    Return 1
}

/// Зчитування дати у форматі YYYY-MM-DD із перетворенням у $HOROLOG.
ClassMethod ReadDate(prompt As %String) As %Integer
{
    For {
        Write prompt
        Read raw
        Write !
        Set raw = $ZStrip(raw, "<>W")
        If raw?4N1"-"2N1"-"2N {
            Try {
                Set hDate = $ZDateH(raw, 3)
                Return hDate
            } Catch {
            }
        }
        Write "Помилка: введіть коректну дату у форматі YYYY-MM-DD (напр. 2026-11-19).",!
    }
    Return +$Horolog
}

/// Вибір напрямку обходу (1 - прямий, -1 - зворотний).
ClassMethod ReadDirection() As %Integer
{
    For {
        Write "Напрямок обходу (1 - прямий, -1 - зворотний): "
        Read raw
        Write !
        Set raw = $ZStrip(raw, "<>W")
        If (raw = "1") || (raw = "-1") {
            Return +raw
        }
        Write "Помилка: введіть 1 або -1.",!
    }
    Return 1
}

}
