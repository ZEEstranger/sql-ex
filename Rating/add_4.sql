/*
Схема базы данных состоит из трех отношений:
utQ (Q_ID int, Q_NAME varchar(35)); utV (V_ID int, V_NAME varchar(35), V_COLOR char(1)); utB (B_DATETIME datetime, B_Q_ID int, B_V_ID int, B_VOL tinyint).
Таблица utQ содержит идентификатор и название квадрата, цвет которого первоначально черный.
Таблица utV содержит идентификатор, название и цвет баллончика с краской.
Таблица utB содержит информацию об окраске квадрата баллончиком: время окраски, идентификатор квадрата, идентификатор баллончика, количество краски.
При этом следует иметь в виду, что:
- баллончики с краской могут быть трех цветов - красный V_COLOR='R', зеленый V_COLOR='G', голубой V_COLOR='B' (латинские буквы).
- объем баллончика равен 255 и первоначально он полный;
- цвет квадрата определяется по правилу RGB, т.е. R=0,G=0,B=0 - черный, R=255, G=255, B=255 - белый;
- запись в таблице закрасок utB уменьшает количество краски в баллончике на величину B_VOL и соответственно увеличивает количество краски в квадрате на эту же величину;
- значение 0 < B_VOL <= 255;
- количество краски одного цвета в квадрате не превышает 255, а количество краски в баллончике не может быть меньше нуля;
- время окраски B_DATETIME дано с точностью до секунды, т.е. не содержит миллисекунд.
*/

/*
Найти квадраты, время между первой и последней окраской которых превышает среднее время по всем окрашенным квадратам.
Вывести название квадрата и наибольшее время между двумя его последовательными окрасками в секундах.
*/

WITH sq_tbb AS (
    -- Square and diff bw adjacent paintings
    SELECT 
        B_Q_ID
        , DATEDIFF(
            SECOND
            , B_DATETIME
            , LEAD(B_DATETIME) OVER (PARTITION BY B_Q_ID ORDER BY B_DATETIME)
        ) AS diff
    FROM utB
)
, sq_max_tbb AS (
    -- Square max diff bw paintings
    SELECT B_Q_ID, MAX(diff) AS max_diff
    FROM sq_tbb
    GROUP BY B_Q_ID
)
, max_min_dt_diff AS (
    -- Max diff bw min and max painting time
    SELECT
        B_Q_ID, DATEDIFF(SECOND, MIN(B_DATETIME), MAX(B_DATETIME)) AS mm_diff
    FROM utB
    GROUP BY B_Q_ID
)
, sq_gr_avg_diff AS (
    -- Squares w painting time above avg
    SELECT B_Q_ID
    FROM max_min_dt_diff AS t1
    WHERE mm_diff > (SELECT avg(mm_diff) FROM max_min_dt_diff)
)
SELECT 
    utQ.Q_NAME
    , smt.max_diff AS PAUSE
FROM utQ
-- Only above average time
INNER JOIN sq_gr_avg_diff AS sgad
    ON utQ.Q_ID = sgad.B_Q_ID
-- max_diff column
INNER JOIN sq_max_tbb AS smt 
    ON utQ.Q_ID = smt.B_Q_ID
