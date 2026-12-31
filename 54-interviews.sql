SELECT con.contest_id, con.hacker_id, con.name,
       SUM(ss.total_submissions), SUM(ss.total_accepted_submissions),
       SUM(vs.total_views), SUM(vs.total_unique_views)
FROM Contests con
JOIN Colleges col ON con.contest_id = col.contest_id
JOIN Challenges ch ON col.college_id = ch.college_id
LEFT JOIN (
    SELECT challenge_id,
           SUM(total_submissions) AS total_submissions,
           SUM(total_accepted_submissions) AS total_accepted_submissions
    FROM Submission_Stats
    GROUP BY challenge_id
) AS ss ON ch.challenge_id = ss.challenge_id
LEFT JOIN (
    SELECT challenge_id,
           SUM(total_views) AS total_views,
           SUM(total_unique_views) AS total_unique_views
    FROM View_Stats
    GROUP BY challenge_id
) AS vs ON ch.challenge_id = vs.challenge_id
GROUP BY con.contest_id, con.hacker_id, con.name
HAVING COALESCE(SUM(ss.total_submissions), 0)
     + COALESCE(SUM(ss.total_accepted_submissions), 0)
     + COALESCE(SUM(vs.total_views), 0)
     + COALESCE(SUM(vs.total_unique_views), 0) > 0
ORDER BY con.contest_id;
