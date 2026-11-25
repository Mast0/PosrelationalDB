/// Діагностика вузлів глобала ($Data, $Get) та операції над системними списками ($ListFind, $ListSame).
Class TaskTracker.Globals.Inspect
{

/// Перевірка довільного вузла на глибині 1..4 через $Data та $Get.
ClassMethod CheckNode()
{
    Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Індекс 1 — ключ проєкту: "), "U")
    Set depth = 1
    Set ref = $Name(^TaskTracker(pKey))
    Set d = $Data(^TaskTracker(pKey))
    Set val = $Get(^TaskTracker(pKey), "<вузол без прямого значення>")

    Set rawSprint = ##class(TaskTracker.Globals.Input).ReadOptional("Індекс 2 — номер спринту (Enter для перевірки рівня 1): ")
    If rawSprint '= "" {
        If '($IsValidNum(rawSprint) && (+rawSprint > 0) && (+rawSprint = (+rawSprint \ 1))) {
            Write "Некоректний номер спринту.",!
            Quit
        }
        Set sNum = +rawSprint
        Set depth = 2
        Set ref = $Name(^TaskTracker(pKey, sNum))
        Set d = $Data(^TaskTracker(pKey, sNum))
        Set val = $Get(^TaskTracker(pKey, sNum), "<вузол без прямого значення>")

        Set rawDate = ##class(TaskTracker.Globals.Input).ReadOptional("Індекс 3 — дата YYYY-MM-DD (Enter для перевірки рівня 2): ")
        If rawDate '= "" {
            Set wDate = ""
            If rawDate?4N1"-"2N1"-"2N {
                Try {
                    Set wDate = $ZDateH(rawDate, 3)
                } Catch {
                    Set wDate = ""
                }
            }
            If wDate = "" {
                Write "Некоректна дата.",!
                Quit
            }
            Set depth = 3
            Set ref = $Name(^TaskTracker(pKey, sNum, wDate))
            Set d = $Data(^TaskTracker(pKey, sNum, wDate))
            Set val = $Get(^TaskTracker(pKey, sNum, wDate), "<вузол без прямого значення>")

            Set rawType = ##class(TaskTracker.Globals.Input).ReadOptional("Індекс 4 — тип задачі (Enter для перевірки рівня 3): ")
            If rawType '= "" {
                Set tType = $ZConvert(rawType, "U")
                Set tCode = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Індекс 4 — код задачі: "), "U")
                Set tKey = $ListBuild(tType, tCode)
                Set depth = 4
                Set ref = $Name(^TaskTracker(pKey, sNum, wDate, tKey))
                Set d = $Data(^TaskTracker(pKey, sNum, wDate, tKey))
                Set val = $Get(^TaskTracker(pKey, sNum, wDate, tKey), "<вузол без прямого значення>")
            }
        }
    }

    Write !,"Кількість індексів ($QLength): ",$QLength(ref),!
    Write "Компоненти ($QSubscript): ",$QSubscript(ref, 0)
    For i=1:1:depth {
        Set sub = $QSubscript(ref, i)
        If i = 3 {
            Try {
                Set sub = $ZDate(sub, 3)
            } Catch {
            }
        } ElseIf (i = 4) && $ListValid(sub) {
            Set sub = "$LB("_$ListToString(sub, ", ", 1)_")"
        }
        Write " | [",i,"]=",sub
    }
    Write !
    Write "Стан $Data = ",d," (",..FormatDataState(d),")",!
    If d#2 {
        Do ##class(TaskTracker.Globals.Traversal).PrintNodeValue(depth, val)
    } Else {
        Write "Значення ($Get): ",val,!
    }
    Quit
}

/// Пошук задач за тегом ($ListFind) та порівняння тегів двох задач ($ListSame).
ClassMethod SearchAndCompareTags()
{
    Write "1 - Пошук задач за тегом ($ListFind)",!
    Write "2 - Порівняння тегів двох задач ($ListSame)",!
    Write "Ваш вибір: "
    Read mode
    Write !
    Set mode = $ZStrip(mode, "<>W")

    If mode = "1" {
        Set rawTag = ##class(TaskTracker.Globals.Input).ReadNonEmpty("Введіть тег для пошуку: ")
        Set searchTag = $Translate($ZConvert(rawTag, "L"), " ", "-")
        Set found = 0
        Set ref = $Name(^TaskTracker)
        For {
            Kill val
            Set ref = $Query(@ref, 1, val)
            Quit:ref=""
            If $QLength(ref) = 4 {
                Set nodeVal = $Get(val)
                If $ListValid(nodeVal) {
                    Set tagsList = $ListGet(nodeVal, 6, "")
                    If $ListValid(tagsList) && ($ListLength(tagsList) > 0) {
                        Set pos = $ListFind(tagsList, searchTag)
                        If pos > 0 {
                            Set found = found + 1
                            Write !,"Збіг #",found," (позиція тегу в $ListFind: ",pos," із ",$ListLength(tagsList),"):",!
                            Do ##class(TaskTracker.Globals.Traversal).PrintNode(ref, nodeVal)
                        }
                    }
                }
            }
        }
        If found = 0 {
            Write "Задач із тегом '",searchTag,"' не знайдено.",!
        }
    } ElseIf mode = "2" {
        Write "--- Задача 1 ---",!
        Set p1 = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
        Set s1 = ##class(TaskTracker.Globals.Input).ReadPositiveInt("Номер спринту: ")
        Set d1 = ##class(TaskTracker.Globals.Input).ReadDate("Дата (YYYY-MM-DD): ")
        Set t1 = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Тип задачі: "), "U")
        Set c1 = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Код задачі: "), "U")
        Set k1 = $ListBuild(t1, c1)

        If '($Data(^TaskTracker(p1, s1, d1, k1), val1)#2) {
            Write "Першу задачу не знайдено.",!
            Quit
        }

        Write "--- Задача 2 ---",!
        Set p2 = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
        Set s2 = ##class(TaskTracker.Globals.Input).ReadPositiveInt("Номер спринту: ")
        Set d2 = ##class(TaskTracker.Globals.Input).ReadDate("Дата (YYYY-MM-DD): ")
        Set t2 = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Тип задачі: "), "U")
        Set c2 = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Код задачі: "), "U")
        Set k2 = $ListBuild(t2, c2)

        If '($Data(^TaskTracker(p2, s2, d2, k2), val2)#2) {
            Write "Другу задачу не знайдено.",!
            Quit
        }

        Set tags1 = $ListGet(val1, 6, "")
        Set tags2 = $ListGet(val2, 6, "")
        Set same = $ListSame(tags1, tags2)

        Write "Теги задачі 1 (кількість=",$ListLength(tags1),"): ",$Select($ListLength(tags1)>0:$ListToString(tags1, ", ", 1), 1:"немає"),!
        Write "Теги задачі 2 (кількість=",$ListLength(tags2),"): ",$Select($ListLength(tags2)>0:$ListToString(tags2, ", ", 1), 1:"немає"),!
        Write "Результат $ListSame = ",same," (",$Select(same:"набори тегів ідентичні", 1:"набори тегів відрізняються"),")",!
    } Else {
        Write "Невірний вибір.",!
    }
    Quit
}

/// Текстове пояснення коду стану $Data.
ClassMethod FormatDataState(d As %Integer) As %String
{
    If d = 0 {
        Return "вузол не існує"
    } ElseIf d = 1 {
        Return "містить значення без дочірніх вузлів"
    } ElseIf d = 10 {
        Return "не має власного значення, але має дочірні вузли"
    } ElseIf d = 11 {
        Return "містить і власне значення, і дочірні вузли"
    }
    Return "невідомий стан"
}

}
