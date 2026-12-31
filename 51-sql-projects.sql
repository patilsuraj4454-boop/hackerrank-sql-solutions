SELECT starts.Start_Date, MIN(ends.End_Date) AS End_Date
FROM (
    SELECT Start_Date FROM Projects
    WHERE Start_Date NOT IN (SELECT End_Date FROM Projects)
) AS starts,
(
    SELECT End_Date FROM Projects
    WHERE End_Date NOT IN (SELECT Start_Date FROM Projects)
) AS ends
WHERE starts.Start_Date < ends.End_Date
GROUP BY starts.Start_Date
ORDER BY DATEDIFF(MIN(ends.End_Date), starts.Start_Date), starts.Start_Date;
