WITH daily AS (
    SELECT submission_date, hacker_id, COUNT(*) AS submissions
    FROM Submissions
    GROUP BY submission_date, hacker_id
),
consistent AS (
    SELECT submission_date, COUNT(DISTINCT hacker_id) AS hackers
    FROM (
        SELECT submission_date, hacker_id,
               DATEDIFF(submission_date, '2016-03-01') + 1 AS days_since_start,
               COUNT(DISTINCT submission_date) OVER (
                   PARTITION BY hacker_id ORDER BY submission_date
               ) AS days_submitted
        FROM (SELECT DISTINCT submission_date, hacker_id FROM Submissions) AS distinct_days
    ) AS progress
    WHERE days_since_start = days_submitted
    GROUP BY submission_date
),
top_hacker AS (
    SELECT submission_date, hacker_id,
           ROW_NUMBER() OVER (
               PARTITION BY submission_date
               ORDER BY submissions DESC, hacker_id
           ) AS rn
    FROM daily
)
SELECT c.submission_date, c.hackers, t.hacker_id, h.name
FROM consistent c
JOIN top_hacker t ON c.submission_date = t.submission_date AND t.rn = 1
JOIN Hackers h ON t.hacker_id = h.hacker_id
ORDER BY c.submission_date;
