/// Обхід дерева глобала ^TaskTracker та форматоване виведення вузлів.
Class TaskTracker.Globals.Traversal
{

/// Перегляд окремого рівня глобала через $Order у вибраному напрямку.
ClassMethod BrowseWithOrder()
{
    Write "Оберіть рівень для перегляду:",!
    Write "  1 - Проєкти",!
    Write "  2 - Спринти проєкту",!
    Write "  3 - Робочі дати спринту",!
    Write "  4 - Задачі за датою",!
    Set level = ##class(TaskTracker.Globals.Input).ReadNonEmpty("Рівень (1-4): ")
    Set dir = ##class(TaskTracker.Globals.Input).ReadDirection()
    Set count = 0

    If level = "1" {
        Set k1 = ""
        For {
            Kill val
            Set k1 = $Order(^TaskTracker(k1), dir, val)
            Quit:k1=""
            Set count = count + 1
            Write "Проєкт: ",k1," ($Data=",$Data(^TaskTracker(k1)),")",!
            If $Data(val) {
                Do ..PrintNodeValue(1, val)
            } Else {
                Write "  (прямі дані відсутні, є дочірні вузли)",!
            }
        }
    } ElseIf level = "2" {
        Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
        Set k2 = ""
        For {
            Kill val
            Set k2 = $Order(^TaskTracker(pKey, k2), dir, val)
            Quit:k2=""
            Set count = count + 1
            Write "Спринт #",k2," ($Data=",$Data(^TaskTracker(pKey, k2)),")",!
            If $Data(val) {
                Do ..PrintNodeValue(2, val)
            } Else {
                Write "  (метадані спринту видалено, є дочірні задачі)",!
            }
        }
    } ElseIf level = "3" {
        Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
        Set sNum = ##class(TaskTracker.Globals.Input).ReadPositiveInt("Номер спринту: ")
        Set k3 = ""
        For {
            Set k3 = $Order(^TaskTracker(pKey, sNum, k3), dir)
            Quit:k3=""
            Set count = count + 1
            Try {
                Set dateStr = $ZDate(k3, 3)
            } Catch {
                Set dateStr = k3
            }
            Write "Дата: ",dateStr," ($HOROLOG=",k3,", $Data=",$Data(^TaskTracker(pKey, sNum, k3)),")",!
        }
    } ElseIf level = "4" {
        Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
        Set sNum = ##class(TaskTracker.Globals.Input).ReadPositiveInt("Номер спринту: ")
        Set wDate = ##class(TaskTracker.Globals.Input).ReadDate("Дата (YYYY-MM-DD): ")
        Set k4 = ""
        For {
            Kill val
            Set k4 = $Order(^TaskTracker(pKey, sNum, wDate, k4), dir, val)
            Quit:k4=""
            Set count = count + 1
            Set keyStr = $Select($ListValid(k4):$ListToString(k4, ":", 1), 1:k4)
            Write "Задача: ",keyStr," ($Data=",$Data(^TaskTracker(pKey, sNum, wDate, k4)),")",!
            If $Data(val) {
                Do ..PrintNodeValue(4, val)
            }
        }
    } Else {
        Write "Невірний рівень.",!
        Quit
    }

    If count = 0 {
        Write "Вузлів на цьому рівні не знайдено.",!
    }
    Quit
}

/// Повний або вибірковий обхід дерева через $Query, $QLength та $QSubscript.
ClassMethod TraverseWithQuery()
{
    If '$Data(^TaskTracker) {
        Write "Глобал ^TaskTracker порожній.",!
        Quit
    }

    Write "Область обходу: 1 - увесь глобал, 2 - гілка проєкту: "
    Read scope
    Write !
    Set scope = $ZStrip(scope, "<>W")
    Set dir = ##class(TaskTracker.Globals.Input).ReadDirection()
    Set visited = 0

    If scope = "1" {
        If dir = 1 {
            Set ref = $Name(^TaskTracker)
            For {
                Kill val
                Set ref = $Query(@ref, 1, val)
                Quit:ref=""
                Set visited = visited + 1
                Do ..PrintNode(ref, $Get(val))
            }
        } Else {
            Set ref = $Name(^TaskTracker(""))
            For {
                Kill val
                Set ref = $Query(@ref, -1, val)
                Quit:ref=""
                Set visited = visited + 1
                Do ..PrintNode(ref, $Get(val))
            }
        }
    } ElseIf scope = "2" {
        Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
        If '$Data(^TaskTracker(pKey)) {
            Write "Проєкт '",pKey,"' не знайдено.",!
            Quit
        }

        If dir = 1 {
            If $Data(^TaskTracker(pKey), rootVal)#2 {
                Set visited = visited + 1
                Do ..PrintNode($Name(^TaskTracker(pKey)), rootVal)
            }
            Set ref = $Name(^TaskTracker(pKey))
            For {
                Kill val
                Set ref = $Query(@ref, 1, val)
                Quit:ref=""
                Quit:($QSubscript(ref, 1)'=pKey)
                Set visited = visited + 1
                Do ..PrintNode(ref, $Get(val))
            }
        } Else {
            Set seenRoot = 0
            Set ref = $Name(^TaskTracker(pKey, ""))
            For {
                Kill val
                Set ref = $Query(@ref, -1, val)
                Quit:ref=""
                Quit:($QSubscript(ref, 1)'=pKey)
                If $QLength(ref) = 1 {
                    Set seenRoot = 1
                }
                Set visited = visited + 1
                Do ..PrintNode(ref, $Get(val))
            }
            If 'seenRoot && ($Data(^TaskTracker(pKey), rootVal)#2) {
                Set visited = visited + 1
                Do ..PrintNode($Name(^TaskTracker(pKey)), rootVal)
            }
        }
    } Else {
        Write "Невірний вибір області обходу.",!
        Quit
    }

    Write "Оброблено вузлів: ",visited,!
    Quit
}

/// Виведення вузла з розшифруванням індексів різного типу через $QLength та $QSubscript.
ClassMethod PrintNode(ref As %String, val As %String = "")
{
    Set depth = $QLength(ref)
    Write $QSubscript(ref, 0),"("
    For i=1:1:depth {
        Set sub = $QSubscript(ref, i)
        If i > 1 {
            Write ", "
        }
        If i = 1 {
            Write """",sub,""""
        } ElseIf i = 2 {
            Write sub
        } ElseIf i = 3 {
            Try {
                Write $ZDate(sub, 3)
            } Catch {
                Write sub
            }
        } ElseIf i = 4 {
            If $ListValid(sub) {
                Write "$LB(",$ListToString(sub, ", ", 1),")"
            } Else {
                Write sub
            }
        } Else {
            Write sub
        }
    }
    Write ")  [індексів: ",depth,"]",!
    Do ..PrintNodeValue(depth, val)
    Quit
}

/// Виведення архівної гілки через $Query.
ClassMethod PrintArchiveBranch(archiveTag As %String)
{
    Set ref = $Name(^TaskTrackerArchive(archiveTag))
    Set count = 0
    For {
        Kill val
        Set ref = $Query(@ref, 1, val)
        Quit:ref=""
        Quit:($QSubscript(ref, 1)'=archiveTag)
        Set count = count + 1
        Set depth = $QLength(ref)
        Write $QSubscript(ref, 0),"("
        For i=1:1:depth {
            Set sub = $QSubscript(ref, i)
            If i > 1 {
                Write ", "
            }
            If (i = 1) || (i = 2) {
                Write """",sub,""""
            } ElseIf i = 3 {
                Write sub
            } ElseIf i = 4 {
                Try {
                    Write $ZDate(sub, 3)
                } Catch {
                    Write sub
                }
            } ElseIf (i = 5) && $ListValid(sub) {
                Write "$LB(",$ListToString(sub, ", ", 1),")"
            } Else {
                Write sub
            }
        }
        Write ")",!
        If $Data(val) {
            Do ..PrintNodeValue(depth - 1, val)
        }
    }
    If count = 0 {
        Write "Архів порожній.",!
    }
    Quit
}

/// Форматоване виведення значення вузла залежно від глибини та типу списку.
ClassMethod PrintNodeValue(depth As %Integer, val As %String)
{
    If depth = 1 {
        Set cnt = $Length(val, "^")
        Write "  [Рядковий список, полів: ",cnt,"] Назва: ",$Piece(val, "^", 1)," | Тімлід: ",$Piece(val, "^", 2)," | Бюджет: ",$Piece(val, "^", 3)," грн",!
    } ElseIf depth = 2 {
        Set cnt = $Length(val, "^")
        Set period = $Piece(val, "^", 3)
        Write "  [Вкладений рядковий список, полів: ",cnt,"] Мета: ",$Piece(val, "^", 1)," | Скрам-майстер: ",$Piece(val, "^", 2)," | Період: ",$Piece(period, "/", 1)," .. ",$Piece(period, "/", 2)," | Ємність: ",$Piece(val, "^", 4)," год",!
    } ElseIf (depth = 4) && $ListValid(val) {
        Set title = $ListGet(val, 1, "-")
        Set status = $ListGet(val, 2, "-")
        Set priority = $ListGet(val, 3, "-")
        Set assignee = $ListGet(val, 4, "-")
        Set estHours = $ListGet(val, 5, 0)
        Set tagsList = $ListGet(val, 6, "")
        Set tagsText = $Select($ListValid(tagsList)&&($ListLength(tagsList)>0):$ListToString(tagsList, ", ", 1), 1:"немає")
        Write "  [Системний список, елементів: ",$ListLength(val),"] ",title," | Статус: ",status," | Пріоритет: ",priority," | Виконавець: ",assignee," | ",estHours," год | Теги: [",tagsText,"]",!
    } Else {
        Write "  Значення: ",val,!
    }
    Quit
}

}
