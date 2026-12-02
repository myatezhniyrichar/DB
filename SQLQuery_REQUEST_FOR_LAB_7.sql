--Задание_1
CREATE PROCEDURE AddEmployee
    @Таб_номер INT,
    @Шифр NVARCHAR(10),
    @Фамилия NVARCHAR(50),
    @Должность NVARCHAR(50),
    @Зарплата DECIMAL(10,2),
    @Код INT
AS
BEGIN
    SET NOCOUNT ON; 
    INSERT INTO  Сотрудник (Таб_номер, Шифр, Фамилия, Должность, Зарплата, Код) VALUES --перечисление значений
    (@Таб_номер, @Шифр, @Фамилия, @Должность, @Зарплата, @Код);
END;
GO

EXEC AddEmployee 801, N'пи', N'Иванов И.И.', N'преподаватель', 28000.00, 101;

SELECT * FROM Сотрудник WHERE Таб_номер = 801;
GO

--Задание_2
CREATE PROCEDURE GetAverageSalaryByDepartment
    @Шифр NVARCHAR(10),
    @Средняя_зарплата DECIMAL(10,2) OUTPUT --тип данных, подходящий для денег и сред. знач. OUTPUT-принимает значение извне, но и возвращает значение из процедуры
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @Средняя_зарплата = AVG(Зарплата) --вычисляет среднее арифметическое значений в столбце
    FROM Сотрудник
    WHERE Шифр = @Шифр;
END;
GO

DECLARE @Средняя DECIMAL(10,2);

EXEC GetAverageSalaryByDepartment N'пи', @Средняя OUTPUT; --тип данных, подходящий для денег и сред. знач. OUTPUT-принимает значение извне, но и возвращает значение из процедуры

SELECT @Средняя AS Средняя_зарплата;
GO

--Задание_3
CREATE PROCEDURE IncreaseSalary
    @Должность NVARCHAR(50), --хранения строк переменной длины.
    @Процент DECIMAL(5,2) --тип данных, подходящий для денег и сред. знач
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Сотрудник --обновить сведения
    SET Зарплата = ROUND(Зарплата * (1 + @Процент / 100), 2) --set--присваивает новое знач колонке. 1--коэффицент. Round округляет результат до 2 знаков после запятой
    WHERE Должность = @Должность;
END;
GO

SELECT Таб_номер, Фамилия, Должность, Зарплата FROM Сотрудник WHERE Должность = N'преподаватель';

EXEC IncreaseSalary N'преподаватель', 10.00; --запуск хранимой процедуры

SELECT Таб_номер, Фамилия, Должность, Зарплата FROM Сотрудник WHERE Должность = N'преподаватель';
SELECT * FROM История_зарплат;
GO

--Задание_4
CREATE PROCEDURE GetStudentsBySpecialty
    @Номер NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON; --
    SELECT С.Рег_номер,
        С.Фамилия,
        С.Номер,
        Сп.Направление
    FROM Студент С
    JOIN Специальность Сп ON С.Номер = Сп.Номер
    WHERE С.Номер = @Номер;
END;
GO

EXEC GetStudentsBySpecialty N'09.03.03';
GO

--Задание_5
CREATE PROCEDURE GetExamCount
    @Рег_номер INT,
    @Количество INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @Количество = COUNT(*) --читает количество строк в результирующем наборе
    FROM Экзамен
    WHERE Рег_номер = @Рег_номер
        AND Оценка > 2;
END;
GO

DECLARE @Кол_экзаменов INT;

EXEC GetExamCount 10101, @Кол_экзаменов OUTPUT;

SELECT @Кол_экзаменов AS Сдано_экзаменов;
GO

--Задание_6
CREATE PROCEDURE CalculateFacultySalaryFund
    @Факультет NVARCHAR(10),
    @Фонд DECIMAL(12,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @Фонд = ISNULL(SUM(С.Зарплата), 0) --проверяет первый аргумент. Если он NULL, возвращает второй аргумент (0). Если не NULL — возвращает само значение.
    FROM Сотрудник С
    JOIN Кафедра К ON С.Шифр = К.Шифр
    WHERE К.Факультет = @Факультет;
END;
GO

DECLARE @Фонд_оплаты DECIMAL(12,2);

EXEC CalculateFacultySalaryFund N'ит', @Фонд_оплаты OUTPUT; --команда запуска хранимой процедуры. OUTPUT обязательно указывает: «значение надо вернуть через этот параметр наружу».

SELECT @Фонд_оплаты AS Фонд_оплаты_труда;
GO

--Задание_7
CREATE PROCEDURE TransferStudent
    @Рег_номер INT,
    @Новый_номер NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON; --отключает отправку клиенту сообщений о количестве затронутых строк
    IF NOT EXISTS (SELECT * FROM Студент WHERE Рег_номер = @Рег_номер) --я проверяет, есть ли в таблице подходящие строки
    BEGIN
        RAISERROR(N'Студент с указанным регистрационным номером не найден', 16, 1);
        RETURN; 
    END;
    IF NOT EXISTS (SELECT * FROM Специальность WHERE Номер = @Новый_номер)
    BEGIN
        RAISERROR(N'Указанная специальность не существует', 16, 1);
        RETURN;
    END;
    UPDATE Студент SET Номер = @Новый_номер WHERE Рег_номер = @Рег_номер; --меняем данные таблицы
END;
GO

EXEC TransferStudent 10102, N'99.99.99'; -- вызов хранимой процедуры

EXEC TransferStudent 10102, N'09.03.02'; -- вызов хранимой процедуры

SELECT * FROM Студент WHERE Рег_номер = 10102;
SELECT * FROM Аудит_студентов;
GO

--Задание_8
CREATE PROCEDURE GetStudentProgressReport
    @Рег_номер INT
AS
BEGIN
    SET NOCOUNT ON; --отключает вывод сообщений о количестве затронутых строк
    SELECT Э.Дата,
        Д.Название AS Дисциплина,
        С.Фамилия AS Преподаватель,
        Э.Аудитория,
        Э.Оценка
    FROM Экзамен Э
    JOIN Дисциплина Д ON Э.Код = Д.Код
    JOIN Сотрудник С ON Э.Таб_номер = С.Таб_номер
    WHERE Э.Рег_номер = @Рег_номер
    ORDER BY Э.Дата;

    SELECT Ст.Рег_номер,
        Ст.Фамилия,
        COUNT(Э.ID) AS Всего_экзаменов, --читает количество строк в результирующем наборе. читает количество строк в результирующем наборе
        SUM(CASE WHEN Э.Оценка > 2 THEN 1 ELSE 0 END) AS Сдано, -- количество сданных экзаменов.
        ROUND(AVG(Э.Оценка * 1.0), 2) AS Средний_балл, --Считает средний балл и округляет его до 2 знаков
        MIN(Э.Оценка) AS Мин_оценка, --минимальная оценка среди всех экзаменов
        MAX(Э.Оценка) AS Макс_оценка --максимальная оценка
    FROM Студент Ст
    LEFT JOIN Экзамен Э ON Ст.Рег_номер = Э.Рег_номер
    WHERE Ст.Рег_номер = @Рег_номер
    GROUP BY Ст.Рег_номер, Ст.Фамилия;
END;
GO

EXEC GetStudentProgressReport 10101;
GO

--Задание_9
CREATE PROCEDURE AppointDepartmentHead
    @Таб_номер INT,
    @Стаж INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT * FROM Зав_кафедрой WHERE Таб_номер = @Таб_номер) --проверяет, есть ли в таблице хотя бы одна строка, удовлетворяющая условию
        UPDATE Зав_кафедрой SET Стаж = @Стаж WHERE Таб_номер = @Таб_номер; --обновляем данные
    ELSE
        INSERT INTO Зав_кафедрой (Таб_номер, Стаж) VALUES --задаёт сами данные, которые нужно вставить в таблицу.
        (@Таб_номер, @Стаж);
END;
GO

EXEC AppointDepartmentHead 101, 16;

EXEC AppointDepartmentHead 302, 5;

SELECT С.Таб_номер, С.Фамилия, С.Шифр, С.Должность, З.Стаж
FROM Сотрудник С
JOIN Зав_кафедрой З ON С.Таб_номер = З.Таб_номер
WHERE С.Таб_номер IN (101, 302);
GO

--Задание_10
CREATE PROCEDURE GetExamStatistics
    @Начало DATE,
    @Конец DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Д.Название AS Дисциплина,
        COUNT(*) AS Кол_экзаменов, --общее количество экзаменов по этой дисциплине. 
        ROUND(AVG(Э.Оценка * 1.0), 2) AS Средний_балл, --средний балл по дисциплине. средний балл и округляет его до 2 знаков
        SUM(CASE WHEN Э.Оценка = 5 THEN 1 ELSE 0 END) AS Кол_отлично, --количество оценок «5» 
        SUM(CASE WHEN Э.Оценка = 2 THEN 1 ELSE 0 END) AS Кол_неудовлетворительно --количество оценок «2» 
    FROM Экзамен Э
    JOIN Дисциплина Д ON Э.Код = Д.Код
    WHERE Э.Дата BETWEEN @Начало AND @Конец
    GROUP BY Д.Название
    ORDER BY Д.Название;
END;
GO

EXEC GetExamStatistics '20150601', '20150610';
GO

--Задание_11
CREATE PROCEDURE SearchEmployees --вызываем старый запрос
    @Фамилия NVARCHAR(50), 
    @Должность NVARCHAR(50),
    @Мин_зарплата DECIMAL(10,2),
    @Макс_зарплата DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON; --не выводим лишний мусор
    SELECT Таб_номер, Шифр, Фамилия, Должность, Зарплата 
    FROM Сотрудник
    WHERE Фамилия LIKE N'%' + @Фамилия + N'%'
        AND Должность = @Должность
        AND Зарплата BETWEEN @Мин_зарплата AND @Макс_зарплата;
END;
GO

EXEC SearchEmployees N'ов', N'преподаватель', 20000, 30000;
GO
