# Auditoría de datos en EduTrack: tablas relacionadas

Segunda auditoría SQL de EduTrack, ahora sobre el esquema normalizado: los
datos que antes estaban en una sola tabla plana se reparten entre
`students`, `courses` y `enrollments`, unidas por claves foráneas. Ninguna de
las preguntas de Operaciones se puede responder mirando una sola tabla.

## Archivos

| Archivo | Qué contiene |
|---|---|
| [diagram.png](diagram.png) | Diagrama entidad-relación de las tres tablas (diagram.4geeks.com) |
| [queries.sql](queries.sql) | Las 10 consultas (Q1 a Q10), comentadas |
| [analysis_report.md](analysis_report.md) | El resultado real de cada consulta |

## Cómo reproducirlo

1. Crear un proyecto en [Supabase](https://supabase.com).
2. En el SQL Editor, ejecutar el contenido completo de
   [`edutrack_v2.sql`](https://github.com/4GeeksAcademy/ai-engineering-syllabus/blob/main/content/projects/edutrack-data-audit-sql-related-tables/edutrack_v2.sql)
   (el script de 4Geeks que crea y puebla las tres tablas; no se incluye en
   este repo).
3. Comprobar la importación con `SELECT * FROM students LIMIT 5;`,
   `SELECT * FROM courses LIMIT 5;` y `SELECT * FROM enrollments LIMIT 5;`.
4. Ejecutar las consultas de [queries.sql](queries.sql). Son solo de lectura,
   así que el orden no importa.

## Reglas del ejercicio

- Cada consulta usa al menos un `JOIN`; no se usan subconsultas.
