--1. Revisa el tipo de relación y crea el modelo correspondiente. Respeta las claves primarias, foráneas y tipos de datos.
+-----------------------+          +---------------------------+          +-----------------------+
|       peliculas       |          |      peliculas_tags       |          |         tags          |
+-----------------------+          +---------------------------+          +-----------------------+
| PK | id     | SERIAL  |1       N | PK,FK | pelicula_id | INT | N       1| PK | id  | SERIAL    |
|    | nombre | VARCHAR |<-------->| PK,FK | tag_id      | INT |<-------->|    | tag | VARCHAR(32)|
|    | año   | INTEGER |          +---------------------------+          +-----------------------+
+-----------------------+

CREATE TABLE peliculas (  id SERIAL PRIMARY KEY,  nombre VARCHAR(255),  ano INTEGER  );
CREATE TABLE tags (  id SERIAL PRIMARY KEY,  tag VARCHAR(32)  );
CREATE TABLE peliculas_tags (  pelicula_id INT REFERENCES peliculas(id),  tag_id INT REFERENCES tags(id),  PRIMARY KEY (pelicula_id, tag_id)  );

--2. Inserta 5 películas y 5 tags; la primera película debe tener 3 tags asociados, la segunda película debe tener 2 tags asociados.
INSERT INTO peliculas (nombre, "ano") VALUES
  ('Interstellar', 2014),
  ('Dune', 2021),
  ('Fight Club', 1999),
  ('Joker', 2019),
  ('The Truman Show', 1998);

INSERT INTO tags (tag) VALUES
  ('Ciencia Ficción'),
  ('Drama'),
  ('Thriller'),
  ('Acción'),
  ('Comedia');

-- Insertar asociaciones entre películas y tags
INSERT INTO peliculas_tags (pelicula_id, tag_id) VALUES
  (1, 1), (1, 2), (1, 3),  -- Interstellar
  (2, 1), (2, 2);           -- Dune
  (3, 2), (3, 3),           -- Fight Club
  (4, 2), (4, 3),           -- Joker
  (5, 2), (5, 5);           -- The Truman Show

--3. Muestra el nombre de cada película y la cantidad de tags asociados.
SELECT p.nombre, COUNT(pt.tag_id) AS cantidad_tags
FROM peliculas p
LEFT JOIN peliculas_tags pt ON p.id = pt.pelicula_id
GROUP BY p.id, p.nombre
ORDER BY p.id;

--4. Crea las tablas correspondientes respetando los nombres, tipos, claves primarias y foráneas y tipos de datos.
CREATE TABLE usuarios (
  id SERIAL PRIMARY KEY,
  nombre VARCHAR(255),
  edad INTEGER
);

CREATE TABLE preguntas (
  id SERIAL PRIMARY KEY,
  pregunta VARCHAR(255),
  respuesta_correcta VARCHAR
);

CREATE TABLE respuestas (
  id SERIAL PRIMARY KEY,
  respuesta VARCHAR(255),
  usuario_id INTEGER REFERENCES usuarios(id) ON DELETE CASCADE,
  pregunta_id INTEGER REFERENCES preguntas(id)
);

-- 5. Agrega 5 usuarios y 5 preguntas.
-- a. La primera pregunta debe estar respondida correctamente dos veces, por dos usuarios diferentes.
-- b. La segunda pregunta debe estar contestada correctamente solo por un usuario.
-- c. Las otras dos preguntas deben tener respuestas incorrectas.

INSERT INTO usuarios (nombre, edad) VALUES
  ('Ana', 28),
  ('Luis', 34),
  ('Carla', 22),
  ('Diego', 40),
  ('Sofia', 19);

INSERT INTO preguntas (pregunta, respuesta_correcta) VALUES
  ('Que clausula filtra filas?', 'WHERE'),
  ('Que clausula agrupa registros?', 'GROUP BY'),
  ('Que funcion cuenta filas?', 'COUNT'),
  ('Que comando crea tablas?', 'CREATE TABLE'),
  ('Que funcion suma valores?', 'SUM');

INSERT INTO respuestas (respuesta, usuario_id, pregunta_id) VALUES
  ('WHERE', 1, 1),      -- Usuario 1 acierta pregunta 1
  ('WHERE', 2, 1),      -- Usuario 2 acierta pregunta 1 (2 aciertos distintos)
  ('GROUP BY', 1, 2),   -- Usuario 1 acierta pregunta 2 (1 acierto)
  ('AVG', 3, 3),        -- Usuario 3 falla pregunta 3 (correcta: COUNT)
  ('DROP TABLE', 4, 4); -- Usuario 4 falla pregunta 4 (correcta: CREATE TABLE)

-- 6. Cuenta la cantidad de respuestas correctas totales por usuario (independiente de lapregunta).

SELECT u.nombre, p.pregunta, r.respuesta
FROM public.usuarios u
JOIN public.respuestas r ON u.id = r.usuario_id
JOIN public.preguntas p
  ON r.pregunta_id = p.id
 AND LOWER(TRIM(r.respuesta)) = LOWER(TRIM(p.respuesta_correcta))
ORDER BY u.id, p.id;

-- 7. Por cada pregunta, en la tabla preguntas, cuenta cuántos usuarios respondieron correctamente.

SELECT preguntas.id, preguntas.pregunta, COUNT(DISTINCT respuestas.usuario_id) AS usuarios_correctos
FROM preguntas
LEFT JOIN respuestas
  ON preguntas.id = respuestas.pregunta_id
 AND respuestas.respuesta = preguntas.respuesta_correcta
GROUP BY preguntas.id, preguntas.pregunta
ORDER BY preguntas.id;

-- 8. Implementa un borrado en cascada de las respuestas al borrar un usuario. Prueba la implementación borrando el primer usuario.

DELETE FROM usuarios WHERE id = 1;
SELECT * FROM respuestas; 

-- 9. Crea una restricción que impida insertar usuarios menores de 18 años en la base de datos.

ALTER TABLE usuarios
  ADD CONSTRAINT chk_usuarios_edad_minima CHECK (edad >= 18);

INSERT INTO usuarios (nombre, edad) VALUES ('Menor', 16); -- Esto debería fallar debido a la restricción de edad mínima.

-- 10. Altera la tabla existente de usuarios agregando el campo email. Debe tener la restricción de ser único.

ALTER TABLE usuarios
  ADD COLUMN email VARCHAR(255) UNIQUE;