WITH dept_concentration AS (
    SELECT
        d.name AS department_name,
        c.title AS course_title,
        COUNT(e.course_id) OVER(PARTITION BY e.course_id) AS course_enrollments,
        COUNT(*) OVER(PARTITION BY c.department_id) AS department_enrollments,
        ROW_NUMBER() OVER(PARTITION BY e.course_id ORDER BY e.id) AS rn
    FROM enrollments AS e
    LEFT JOIN courses AS c
    ON c.id = e.course_id
    LEFT JOIN departments AS d
    ON d.id = c.department_id
    WHERE e.status = 'completed'
)
, calculation AS(
    SELECT *,
        course_enrollments / department_enrollments * 100 AS course_enrollment_percentage
    FROM dept_concentration
)
SELECT *
FROM calculation
WHERE course_enrollment_percentage > 40 AND rn = 1
ORDER BY course_enrollment_percentage DESC, department_name ASC