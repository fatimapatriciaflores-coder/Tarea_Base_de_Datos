# Base de datos de alojamientos turísticos — Consultas SQL

> **Estudiante:** Fátima Patricia Flores  
> **Motor:** PostgreSQL 14+  
> **Base de datos:** accommodations_tourism

---

## ¿De qué trata este proyecto?

Se trabajó sobre una base de datos de gestión de alojamientos turísticos. El objetivo fue escribir y ejecutar 20 consultas SQL que cubren desde operaciones básicas como insertar y eliminar registros, hasta consultas más complejas con JOIN entre varias tablas, funciones de agregación y subconsultas.

---

## Diagrama entidad-relación

![ERD](diagrama_erd.png)

---

## Tablas de la base de datos

La base de datos está compuesta por 14 tablas relacionadas entre sí:

- **owners** — propietarios de los alojamientos
- **accommodations** — alojamientos disponibles
- **accommodation_types** — categorías como Hotel, Villa, Hostel, Cabaña, etc.
- **accommodation_amenities** — qué amenidades tiene cada alojamiento
- **amenities** — catálogo de amenidades (WiFi, Piscina, Gimnasio, etc.)
- **locations** — ciudades y países donde están los alojamientos
- **rooms** — habitaciones de cada alojamiento
- **guests** — huéspedes registrados en el sistema
- **bookings** — reservas realizadas por los huéspedes
- **booking_guests** — acompañantes incluidos en una reserva
- **booking_statuses** — estados de una reserva (Pending, Confirmed, Cancelled, etc.)
- **payments** — pagos vinculados a cada reserva
- **reviews** — reseñas y calificaciones de los huéspedes
- **staff_users** — personal administrativo con roles en el sistema

---

## Archivos del repositorio

- `FatimaFlores_tareaBD.sql` — script con las 20 consultas documentadas
- `diagrama_erd.png` — diagrama de la base de datos
- `capturas.pdf` — evidencia de ejecución en pgAdmin
- `README.md` — este archivo

---

## Resumen de consultas

### CRUD básico
| N° | Operación | Qué hace |
|---|---|---|
| 01 | INSERT | Agrega un propietario nuevo |
| 02 | INSERT | Crea un alojamiento para ese propietario |
| 03 | INSERT | Registra una huéspeda y su reserva |
| 04 | INSERT | Guarda el pago de esa reserva |
| 05 | SELECT | Muestra los alojamientos activos |
| 06 | SELECT | Filtra huéspedes por nacionalidad |
| 07 | SELECT | Busca reservas en un rango de fechas |
| 08 | UPDATE | Actualiza el precio de un alojamiento |
| 09 | UPDATE | Cambia el estado de una reserva |
| 10 | DELETE | Elimina una reseña del sistema |

### JOIN y agregaciones
| N° | Operación | Qué hace |
|---|---|---|
| 11 | INNER JOIN | Reservas con nombre y datos del huésped |
| 12 | INNER JOIN | Alojamiento con propietario, tipo y ubicación |
| 13 | JOIN | Pagos junto a la reserva y el huésped |
| 14 | LEFT JOIN | Reservas que aún no tienen reseña |
| 15 | LEFT JOIN | Alojamientos que nunca han sido reservados |
| 16 | SUM | Ingresos totales por alojamiento |
| 17 | AVG | Calificación promedio por alojamiento |
| 18 | COUNT + LIMIT | Top 5 alojamientos más reservados |
| 19 | HAVING | Alojamientos con más de 3 reservas |
| 20 | Subconsulta | El alojamiento activo con el precio más alto |
