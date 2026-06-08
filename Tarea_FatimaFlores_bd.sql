-- Actividad: Consultas CRUD y JOIN
-- Base de datos: accommodations_tourism
-- Motor: PostgreSQL
 
 
-- 01 | Vamos a agregar un nuevo propietario a la base de datos
 
INSERT INTO owners (
    first_name, last_name, company_name, email, phone,
    tax_id, address_line1, city, state, country, postal_code,
    created_at, updated_at
)
VALUES (
    'Carlos', 'Mendoza', 'Inmobiliaria Mendoza S.A.',
    'carlos.mendoza@example.com', '+503 7123-4567',
    'SV-12345678', 'Calle Principal 45',
    'San Salvador', 'San Salvador', 'El Salvador', '01101',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
);

-- verificamos que quedó bien registrado
SELECT * FROM owners WHERE email = 'carlos.mendoza@example.com';

-- 02  Ahora le creamos un alojamiento a Carlos

INSERT INTO accommodations (
    owner_id, accommodation_type_id, location_id, name, description,
    max_guests, bedroom_count, bathroom_count, base_price_per_night,
    currency_code, check_in_time, check_out_time, is_active,
    created_at, updated_at
)
VALUES (
    (SELECT owner_id FROM owners WHERE email = 'carlos.mendoza@example.com'),
    1, 19,
    'Hotel El Faro San Salvador',
    'Hotel boutique en el corazón de San Salvador con vista panorámica.',
    8, 4, 3, 150.00, 'USD', '14:00:00', '11:00:00', TRUE,
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
);

-- vemos el alojamiento recién creado
SELECT * FROM accommodations WHERE name = 'Hotel El Faro San Salvador';
-- 03| Registramos una huéspeda nueva y luego su reserva

INSERT INTO guests (
    first_name, last_name, email, phone, date_of_birth,
    nationality, passport_number, emergency_contact_name,
    emergency_contact_phone, created_at, updated_at
)
VALUES (
    'Lucía', 'Ramírez', 'lucia.ramirez@example.com',
    '+503 6789-0123', '1995-03-15', 'El Salvador', 'SV12345678',
    'Pedro Ramírez', '+503 6000-0001',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
);

INSERT INTO bookings (
    guest_id, accommodation_id, room_id, booking_status_id,
    check_in_date, check_out_date, adult_count, child_count,
    subtotal_amount, tax_amount, discount_amount, total_amount,
    special_requests, booking_reference, booked_at, created_at, updated_at
)
VALUES (
    (SELECT guest_id FROM guests WHERE email = 'lucia.ramirez@example.com'),
    (SELECT accommodation_id FROM accommodations WHERE name = 'Hotel El Faro San Salvador'),
    NULL, 1, '2026-07-10', '2026-07-15', 2, 0,
    750.00, 90.00, 0.00, 840.00,
    'Habitación con vista al volcán, por favor.',
    'BK-ELSALVADOR01',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
);
-- revisamos que la huéspeda y su reserva quedaron creadas
SELECT * FROM guests WHERE email = 'lucia.ramirez@example.com';
SELECT * FROM bookings WHERE booking_reference = 'BK-ELSALVADOR01';

-- 04  Le registramos el pago a esa reserva

INSERT INTO payments (
    booking_id, payment_date, amount, payment_method,
    payment_status, transaction_reference, notes, created_at
)
VALUES (
    (SELECT booking_id FROM bookings WHERE booking_reference = 'BK-ELSALVADOR01'),
    CURRENT_TIMESTAMP, 840.00, 'CreditCard', 'Completed',
    'TXN-2026-ELSV-001', 'Pago completo al momento de la reserva.',
    CURRENT_TIMESTAMP
);
-- confirmamos que el pago se guardó
SELECT * FROM payments WHERE transaction_reference = 'TXN-2026-ELSV-001';

-- 05  Veamos cuáles alojamientos están activos en este momento

SELECT
    accommodation_id,
    name,
    base_price_per_night,
    currency_code,
    max_guests,
    bedroom_count,
    bathroom_count
FROM accommodations
WHERE is_active = TRUE
ORDER BY base_price_per_night DESC;

-- 06  Filtramos los huéspedes según su nacionalidad

SELECT
    guest_id,
    first_name,
    last_name,
    email,
    nationality,
    date_of_birth
FROM guests
WHERE nationality = 'El Salvador'
ORDER BY last_name, first_name;

-- 07  Miramos las reservas que entraron en el segundo semestre del 2025

SELECT
    booking_id,
    booking_reference,
    check_in_date,
    check_out_date,
    total_nights,
    total_amount
FROM bookings
WHERE check_in_date BETWEEN '2025-06-01' AND '2025-12-31'
ORDER BY check_in_date;

-- 08  Le subimos el precio al hotel de Carlos

UPDATE accommodations
SET
    base_price_per_night = 175.00,
    updated_at           = CURRENT_TIMESTAMP
WHERE name = 'Hotel El Faro San Salvador';

-- vemos que el precio quedó actualizado
SELECT name, base_price_per_night, updated_at
FROM accommodations
WHERE name = 'Hotel El Faro San Salvador';
-- 09  Confirmamos la reserva de Lucía, ya que el pago fue exitoso

UPDATE bookings
SET
    booking_status_id = 2,
    updated_at        = CURRENT_TIMESTAMP
WHERE booking_reference = 'BK-ELSALVADOR01';

-- revisamos el nuevo estado de la reserva
SELECT booking_reference, booking_status_id, updated_at
FROM bookings
WHERE booking_reference = 'BK-ELSALVADOR01';

-- 10  Eliminamos una reseña que ya no debe estar en el sistema

DELETE FROM reviews
WHERE review_id = 60;

-- nos aseguramos de que ya no existe
SELECT * FROM reviews WHERE review_id = 60;

-- 11  Cruzamos las reservas con los datos del huésped para saber quién reservó qué

SELECT
    b.booking_id,
    b.booking_reference,
    g.first_name || ' ' || g.last_name AS huesped,
    g.email,
    g.nationality,
    b.check_in_date,
    b.check_out_date,
    b.total_nights,
    b.total_amount
FROM bookings     AS b
INNER JOIN guests AS g ON b.guest_id = g.guest_id
ORDER BY b.check_in_date;
-- 12  Vista completa del alojamiento junto a su propietario, tipo y ubicación

SELECT
    a.accommodation_id,
    a.name                              AS alojamiento,
    at.type_name                        AS tipo,
    o.first_name || ' ' || o.last_name AS propietario,
    o.email                             AS email_propietario,
    l.city                              AS ciudad,
    l.country                           AS pais,
    a.base_price_per_night,
    a.currency_code
FROM accommodations            AS a
INNER JOIN accommodation_types AS at ON a.accommodation_type_id = at.accommodation_type_id
INNER JOIN owners              AS o  ON a.owner_id              = o.owner_id
INNER JOIN locations           AS l  ON a.location_id           = l.location_id
ORDER BY a.accommodation_id;

-- 13  Vemos los pagos junto con la reserva y el huésped que los realizó

SELECT
    p.payment_id,
    b.booking_reference,
    g.first_name || ' ' || g.last_name AS huesped,
    p.payment_date,
    p.amount,
    p.payment_method,
    p.payment_status
FROM payments      AS p
INNER JOIN bookings AS b ON p.booking_id = b.booking_id
INNER JOIN guests   AS g ON b.guest_id   = g.guest_id
ORDER BY p.payment_date DESC;

-- 14  Buscamos las reservas que aún no tienen ninguna reseña

SELECT
    b.booking_id,
    b.booking_reference,
    g.first_name || ' ' || g.last_name AS huesped,
    a.name                              AS alojamiento,
    b.check_in_date,
    b.check_out_date
FROM bookings             AS b
INNER JOIN guests         AS g ON b.guest_id         = g.guest_id
INNER JOIN accommodations AS a ON b.accommodation_id = a.accommodation_id
LEFT JOIN  reviews        AS r ON b.booking_id       = r.booking_id
WHERE r.booking_id IS NULL
ORDER BY b.check_in_date;

-- 15  Vemos qué alojamientos no han tenido ninguna reserva todavía

SELECT
    a.accommodation_id,
    a.name             AS alojamiento,
    at.type_name       AS tipo,
    a.base_price_per_night,
    a.is_active
FROM accommodations            AS a
INNER JOIN accommodation_types AS at ON a.accommodation_type_id = at.accommodation_type_id
LEFT JOIN  bookings            AS b  ON a.accommodation_id      = b.accommodation_id
WHERE b.booking_id IS NULL
ORDER BY a.accommodation_id;
-- 16  Cuánto ha ingresado cada alojamiento en total

SELECT
    a.name                  AS alojamiento,
    COUNT(b.booking_id)     AS total_reservas,
    SUM(b.total_amount)     AS ingresos_totales,
    a.currency_code
FROM accommodations AS a
INNER JOIN bookings AS b ON a.accommodation_id = b.accommodation_id
GROUP BY a.accommodation_id, a.name, a.currency_code
ORDER BY ingresos_totales DESC;

-- 17  Promedio de calificaciones que tiene cada alojamiento

SELECT
    a.name                      AS alojamiento,
    COUNT(r.review_id)          AS total_resenas,
    ROUND(AVG(r.rating), 2)     AS promedio_rating,
    MIN(r.rating)               AS rating_minimo,
    MAX(r.rating)               AS rating_maximo
FROM accommodations AS a
INNER JOIN reviews  AS r ON a.accommodation_id = r.accommodation_id
GROUP BY a.accommodation_id, a.name
ORDER BY promedio_rating DESC;
-- 18  Los 5 alojamientos con más reservas registradas

SELECT
    a.name                        AS alojamiento,
    COUNT(b.booking_id)           AS total_reservas,
    SUM(b.total_amount)           AS ingresos_totales,
    ROUND(AVG(b.total_nights), 1) AS promedio_noches
FROM accommodations AS a
INNER JOIN bookings AS b ON a.accommodation_id = b.accommodation_id
GROUP BY a.accommodation_id, a.name
ORDER BY total_reservas DESC
LIMIT 5;
-- 19  Solo los alojamientos que superan las 3 reservas

SELECT
    a.name               AS alojamiento,
    COUNT(b.booking_id)  AS total_reservas,
    SUM(b.total_amount)  AS ingresos_totales
FROM accommodations AS a
INNER JOIN bookings AS b ON a.accommodation_id = b.accommodation_id
GROUP BY a.accommodation_id, a.name
HAVING COUNT(b.booking_id) > 3
ORDER BY total_reservas DESC;

-- 20 | Cuál es el alojamiento activo con el precio más alto

SELECT
    a.name                 AS alojamiento,
    at.type_name           AS tipo,
    a.base_price_per_night AS precio_por_noche,
    a.currency_code,
    l.city                 AS ciudad,
    l.country              AS pais
FROM accommodations            AS a
INNER JOIN accommodation_types AS at ON a.accommodation_type_id = at.accommodation_type_id
INNER JOIN locations           AS l  ON a.location_id           = l.location_id
WHERE a.base_price_per_night = (
    SELECT MAX(base_price_per_night)
    FROM   accommodations
    WHERE  is_active = TRUE
);





























