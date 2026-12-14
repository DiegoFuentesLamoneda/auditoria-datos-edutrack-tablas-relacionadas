-- =====================================================================
-- Auditoría de datos de EduTrack: tablas relacionadas (esquema v2)
-- students (1) ---< enrollments >--- (1) courses
-- Todas las consultas usan al menos un JOIN y ninguna usa subconsultas.
-- Ejecutar en el SQL Editor de Supabase después de importar edutrack_v2.sql.
-- =====================================================================


-- ---------------------------------------------------------------------
-- INNER JOIN
-- ---------------------------------------------------------------------

-- Q1: todas las inscripciones con el nombre del estudiante, el título del
--     curso y su porcentaje de completado.
SELECT e.id AS enrollment_id,
       s.name AS student_name,
       c.title AS course_title,
       e.completion_percentage
FROM enrollments e
INNER JOIN students s ON e.student_id = s.id
INNER JOIN courses c ON e.course_id = c.id
ORDER BY e.id;


-- Q2: nombre y email de los estudiantes que han aprobado al menos un curso,
--     junto con el título del curso que aprobaron.
SELECT s.name AS student_name,
       s.email,
       c.title AS course_title
FROM enrollments e
INNER JOIN students s ON e.student_id = s.id
INNER JOIN courses c ON e.course_id = c.id
WHERE e.passed = TRUE
ORDER BY s.name, c.title;


-- Q3: porcentaje de completado medio por instructor, de mayor a menor.
SELECT c.instructor_name,
       COUNT(e.id) AS enrollments,
       ROUND(AVG(e.completion_percentage), 2) AS avg_completion
FROM courses c
INNER JOIN enrollments e ON e.course_id = c.id
GROUP BY c.instructor_name
ORDER BY avg_completion DESC;


-- ---------------------------------------------------------------------
-- LEFT JOIN (detección de datos faltantes)
-- ---------------------------------------------------------------------

-- Q4: estudiantes sin ninguna inscripción.
--     LEFT JOIN conserva a todos los estudiantes; los que no tienen pareja
--     en enrollments llegan con e.id a NULL.
SELECT s.id, s.name, s.email, s.signup_date
FROM students s
LEFT JOIN enrollments e ON e.student_id = s.id
WHERE e.id IS NULL;


-- Q5: cursos sin ninguna inscripción.
SELECT c.id, c.title, c.category, c.instructor_name, c.monthly_fee
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.id
WHERE e.id IS NULL;


-- ---------------------------------------------------------------------
-- Agregación entre tablas
-- ---------------------------------------------------------------------

-- Q6: número de cursos de cada estudiante; solo los que tienen más de uno.
--     WHERE filtra filas antes de agrupar; HAVING filtra grupos después.
SELECT s.name AS student_name,
       COUNT(DISTINCT e.course_id) AS courses
FROM students s
INNER JOIN enrollments e ON e.student_id = s.id
GROUP BY s.id, s.name
HAVING COUNT(DISTINCT e.course_id) > 1
ORDER BY courses DESC, s.name;


-- Q7: ingresos totales por categoría con el precio actual del curso
--     (courses.monthly_fee, no enrollments.monthly_fee_paid).
SELECT c.category,
       COUNT(e.id) AS enrollments,
       SUM(c.monthly_fee) AS total_revenue
FROM enrollments e
INNER JOIN courses c ON e.course_id = c.id
GROUP BY c.category
ORDER BY total_revenue DESC;


-- Q8: cada instructor con el número de estudiantes inscritos en sus cursos.
--     DISTINCT: un estudiante en dos cursos del mismo instructor cuenta una vez.
--     LEFT JOIN: un instructor sin inscripciones aparecería con 0.
SELECT c.instructor_name,
       COUNT(DISTINCT e.student_id) AS students,
       COUNT(e.id) AS enrollments
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.id
GROUP BY c.instructor_name
ORDER BY students DESC, c.instructor_name;


-- ---------------------------------------------------------------------
-- Integridad de datos (registros huérfanos)
-- ---------------------------------------------------------------------

-- Q9: inscripciones cuyo student_id no corresponde a ningún estudiante.
SELECT e.id AS enrollment_id, e.student_id, e.course_id
FROM enrollments e
LEFT JOIN students s ON e.student_id = s.id
WHERE s.id IS NULL;


-- Q10: inscripciones cuyo course_id no corresponde a ningún curso.
SELECT e.id AS enrollment_id, e.student_id, e.course_id
FROM enrollments e
LEFT JOIN courses c ON e.course_id = c.id
WHERE c.id IS NULL;
