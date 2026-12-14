# Informe de análisis: auditoría de EduTrack con tablas relacionadas (Q3)

Resultados reales de cada consulta de [queries.sql](queries.sql), ejecutadas en
Supabase sobre el esquema normalizado (`students`, `courses`, `enrollments`).
Los importes están en la moneda de la plataforma, igual que `monthly_fee`.

## Diagrama entidad-relación

![Diagrama E/R](diagram.png)

| Relación | Tipo | Clave foránea |
|---|---|---|
| `students` → `enrollments` | 1:n (un estudiante, muchas inscripciones) | `enrollments.student_id` → `students.id` |
| `courses` → `enrollments` | 1:n (un curso, muchas inscripciones) | `enrollments.course_id` → `courses.id` |
| `students` ↔ `courses` | n:m, resuelta con `enrollments` como tabla intermedia | — |

## Conclusiones: respuestas a Operaciones

| Pregunta de Operaciones | Respuesta | Consulta |
|---|---|---|
| ¿Qué estudiantes están inscritos en más de un curso? | Los 7 que tienen alguna inscripción. Emily Watson y Lucia Fernandes van a 3 cursos; Klaus Weber, Marco Rossi, Pierre Dubois, Priya Sharma y Yuki Nakamura, a 2 | Q6 |
| ¿Qué cursos no tienen ninguna inscripción? | Solo **Email Campaigns** (Marketing, Lucia Prades, 19.99): es el candidato a archivar | Q5 |
| ¿Cuál es el % de completado medio por instructor? | Marta López 66.14 · Carlos Vega 40.00 · Lucia Prades 36.50 · "Pending assignment" 0.00 | Q3 |
| ¿Qué estudiantes han aprobado al menos un curso? | 4 estudiantes y 6 aprobados: Emily Watson, Klaus Weber (2), Marco Rossi (2) y Priya Sharma | Q2 |
| ¿Hay inscripciones de estudiantes o cursos que ya no existen? | **No**: 0 huérfanos por estudiante y 0 por curso | Q9, Q10 |
| ¿Qué categoría genera más ingresos con el precio actual? | **Programming**, con 409.93 de 819.84 (50 %) | Q7 |

| Hallazgo extra | Dato | Recomendación |
|---|---|---|
| UI/UX Fundamentals sigue sin instructor | Su instructor es el texto "Pending assignment", y sus 2 inscripciones están al 0 % (Q1, Q3) | Asignar un instructor real y guardar `NULL` en vez de un texto de relleno, para que no se cuente como si fuera un instructor más |
| Giulia Romano no ha empezado nada | Se registró el 2024-05-07 y no tiene ninguna inscripción (Q4) | Campaña de activación para usuarios registrados sin curso |
| Lucia Fernandes en riesgo | 3 cursos con 5 %, 3 % y 0 % (Q1) | Contactarla antes de que abandone |

## Q1 - Todas las inscripciones (estudiante, curso, % completado)

Resultado: 16 filas (todas las inscripciones tienen estudiante y curso, así que
el INNER JOIN no descarta ninguna).

| enrollment_id | Estudiante | Curso | % completado |
|---|---|---|---|
| 1 | Emily Watson | Intro to Python | 85 |
| 2 | Emily Watson | Web Design Basics | 60 |
| 3 | Klaus Weber | Intro to Python | 92 |
| 4 | Klaus Weber | Data Analysis with SQL | 78 |
| 5 | Lucia Fernandes | Web Design Basics | 5 |
| 6 | Lucia Fernandes | Digital Marketing 101 | 3 |
| 7 | Marco Rossi | Advanced Python | 95 |
| 8 | Marco Rossi | Intro to Python | 88 |
| 9 | Yuki Nakamura | Data Analysis with SQL | 45 |
| 10 | Yuki Nakamura | UI/UX Fundamentals | 0 |
| 11 | Pierre Dubois | UI/UX Fundamentals | 0 |
| 12 | Priya Sharma | Digital Marketing 101 | 70 |
| 13 | Priya Sharma | Intro to Python | 55 |
| 14 | Pierre Dubois | Data Analysis with SQL | 20 |
| 15 | Emily Watson | Advanced Python | 40 |
| 16 | Lucia Fernandes | Advanced Python | 0 |

## Q2 - Estudiantes que han aprobado al menos un curso

Resultado: 6 filas (4 estudiantes distintos).

| Estudiante | Email | Curso aprobado |
|---|---|---|
| Emily Watson | emily.watson@student.edutrack.com | Intro to Python |
| Klaus Weber | klaus.weber@student.edutrack.com | Data Analysis with SQL |
| Klaus Weber | klaus.weber@student.edutrack.com | Intro to Python |
| Marco Rossi | marco.rossi@student.edutrack.com | Advanced Python |
| Marco Rossi | marco.rossi@student.edutrack.com | Intro to Python |
| Priya Sharma | priya.sharma@student.edutrack.com | Digital Marketing 101 |

Intro to Python es el curso con más aprobados (3).

## Q3 - Porcentaje de completado medio por instructor

Resultado: 4 filas.

| Instructor | Inscripciones | % completado medio |
|---|---|---|
| Marta López | 7 | 66.14 |
| Carlos Vega | 5 | 40.00 |
| Lucia Prades | 2 | 36.50 |
| Pending assignment | 2 | 0.00 |

"Pending assignment" no es un instructor: es el texto que tiene UI/UX
Fundamentals mientras no se le asigna uno.

## Q4 - Estudiantes sin ninguna inscripción

Resultado: 1 fila.

| id | Estudiante | Email | Fecha de registro |
|---|---|---|---|
| 8 | Giulia Romano | giulia.romano@student.edutrack.com | 2024-05-07 |

## Q5 - Cursos sin ninguna inscripción

Resultado: 1 fila.

| id | Curso | Categoría | Instructor | Precio mensual |
|---|---|---|---|---|
| 7 | Email Campaigns | Marketing | Lucia Prades | 19.99 |

## Q6 - Estudiantes inscritos en más de un curso

Resultado: 7 filas. Todos los estudiantes con alguna inscripción tienen al
menos 2; la única que queda fuera es Giulia Romano, que no tiene ninguna (Q4).

| Estudiante | Cursos |
|---|---|
| Emily Watson | 3 |
| Lucia Fernandes | 3 |
| Klaus Weber | 2 |
| Marco Rossi | 2 |
| Pierre Dubois | 2 |
| Priya Sharma | 2 |
| Yuki Nakamura | 2 |

## Q7 - Ingresos totales por categoría (precio actual del curso)

Resultado: 4 filas. Total: 819.84.

| Categoría | Inscripciones | Ingresos |
|---|---|---|
| Programming | 7 | 409.93 |
| Data | 3 | 179.97 |
| Design | 4 | 169.96 |
| Marketing | 2 | 59.98 |

Data tiene menos inscripciones que Design pero ingresa más, porque su curso es
más caro (59.99). En estos datos `monthly_fee_paid` coincide con el precio
actual en las 16 inscripciones, así que usar una columna u otra da hoy el mismo
total; la diferencia aparecerá cuando cambien los precios.

## Q8 - Estudiantes inscritos por instructor

Resultado: 4 filas.

| Instructor | Estudiantes distintos | Inscripciones |
|---|---|---|
| Marta López | 6 | 7 |
| Carlos Vega | 3 | 5 |
| Lucia Prades | 2 | 2 |
| Pending assignment | 2 | 2 |

Carlos Vega tiene 5 inscripciones pero solo 3 estudiantes: Emily Watson y
Lucia Fernandes están en sus dos cursos. Por eso se cuentan estudiantes con
`COUNT(DISTINCT ...)`.

## Q9 - Inscripciones con `student_id` huérfano

Resultado: 0 filas. Todas las inscripciones apuntan a un estudiante que existe.

## Q10 - Inscripciones con `course_id` huérfano

Resultado: 0 filas. Todas las inscripciones apuntan a un curso que existe.

Es lo esperado: las columnas `student_id` y `course_id` están declaradas con
`REFERENCES`, así que la base de datos rechaza cualquier inscripción que apunte
a un estudiante o curso inexistente. Las claves foráneas evitan el problema en
origen; estas consultas sirven para comprobarlo, o para auditar bases sin esas
restricciones.
