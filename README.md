# 🧪 Prueba SQL - Modelo de Datos y Consultas en PostgreSQL.

Este repositorio contiene el desarrollo de la **Prueba SQL** en **PostgreSQL**. El objetivo principal es diseñar modelos relacionales (`N:N` y `1:N`), aplicar claves primarias y foráneas, ejecutar consultas con `JOIN` y funciones de agregado (`COUNT`), validar restricciones (`ON DELETE CASCADE`, `CHECK`, `UNIQUE`) y documentar cada requerimiento con su evidencia.

## 📺 Link video 

https://youtu.be/SK6NHC24rbM

## 🛠️ Tecnologías Utilizadas

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-1E293B?style=flat-square&logo=postgresql&logoColor=417598) ![psql / pgAdmin](https://img.shields.io/badge/psql%20%2F%20pgAdmin-1E293B?style=flat-square&logo=postgresql&logoColor=417598) ![Git & GitHub](https://img.shields.io/badge/Git%20%26%20GitHub-1E293B?style=flat-square&logo=github&logoColor=white)

---

## 🗄️ Estructura y Carga de Datos.

Para replicar el entorno y ejecutar las consultas, primero se definen las tablas del modelo `peliculas` / `tags` (relación `N:N`) y luego el modelo `usuarios` / `preguntas` / `respuestas` (relación `1:N`).

---

<img width="635" height="161" alt="image" src="https://github.com/user-attachments/assets/33c6d6ee-6bc3-466d-8ed2-8b03825c197a" />
<br>



### 1. Revisa el tipo de relación y crea el modelo correspondiente. Respeta las claves primarias, foráneas y tipos de datos.

## Modelo de base de datos

### Script SQL (PostgreSQL)

```sql
CREATE TABLE peliculas (
  id SERIAL PRIMARY KEY,
  nombre VARCHAR(255),
  ano INTEGER
);

CREATE TABLE tags (
  id SERIAL PRIMARY KEY,
  tag VARCHAR(32)
);

CREATE TABLE peliculas_tags (
  pelicula_id INT REFERENCES peliculas(id),
  tag_id INT REFERENCES tags(id),
  PRIMARY KEY (pelicula_id, tag_id)
);
```
### Diagrama 

```text
+-----------------------+          +---------------------------+          +-----------------------+
|       peliculas       |          |      peliculas_tags       |          |         tags          |
+-----------------------+          +---------------------------+          +-----------------------+
| PK | id     | SERIAL  |N       N | PK,FK | pelicula_id | INT | N       N| PK | id  | SERIAL    |
|    | nombre | VARCHAR |<-------->| PK,FK | tag_id      | INT |<-------->|    | tag | VARCHAR(32)|
|    | año   | INTEGER  |          +---------------------------+          +-----------------------+
+-----------------------+
```
### 2. Inserta 5 películas y 5 tags; la primera película debe tener 3 tags asociados, la segunda película debe tener 2 tags asociados.

Se insertan 5 peliculas.<br>
<img width="360" height="165" alt="image" src="https://github.com/user-attachments/assets/4381eb8f-3bc2-4d6a-9b99-b664e2551e95" />
<br>

Se insertan 5 tags.<br>
<img width="288" height="168" alt="image" src="https://github.com/user-attachments/assets/dd3dbaa5-075b-4909-bfd5-5c66673111a1" />
<br>

Peliculas y tags asociados.<br>
<img width="231" height="316" alt="image" src="https://github.com/user-attachments/assets/56fcfab2-88cc-4fd1-b3e2-5914f1566437" />
<br>
### 3. Cuenta la cantidad de tags que tiene cada película. 
<img width="306" height="168" alt="image" src="https://github.com/user-attachments/assets/d944a234-ddab-4748-bb2a-cb87ed160374" />

### 4. Crea las tablas correspondientes respetando los nombres, tipos, claves primarias y foráneas y tipos de datos.
<img width="642" height="304" alt="image" src="https://github.com/user-attachments/assets/f73a0414-4517-4bf5-a367-82450ae1c7ff" />
<br>


```sql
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
```
### 5. Agrega 5 usuarios y 5 preguntas.
a. La primera pregunta debe estar respondida correctamente dos veces, por dos
usuarios diferentes.
b. La segunda pregunta debe estar contestada correctamente solo por un
usuario.
c. Las otras dos preguntas deben tener respuestas incorrectas.


```sql
INSERT INTO usuarios (nombre, edad) VALUES
  ('Ana', 28),
  ('Luis', 34),
  ('Carla', 22),
  ('Diego', 40),
  ('Sofia', 19);
```
<img width="355" height="167" alt="image" src="https://github.com/user-attachments/assets/14393c22-3ed8-400d-8f97-79706d905938" />

```sql
INSERT INTO preguntas (pregunta, respuesta_correcta) VALUES
  ('Que clausula filtra filas?', 'WHERE'),
  ('Que clausula agrupa registros?', 'GROUP BY'),
  ('Que funcion cuenta filas?', 'COUNT'),
  ('Que comando crea tablas?', 'CREATE TABLE'),
  ('Que funcion suma valores?', 'SUM');
```
<img width="458" height="167" alt="image" src="https://github.com/user-attachments/assets/97e8ead4-342d-443e-aa61-d27ee67da3a2" />

```sql
INSERT INTO respuestas (respuesta, usuario_id, pregunta_id) VALUES
  ('WHERE', 1, 1),      -- Usuario 1 acierta pregunta 1
  ('WHERE', 2, 1),      -- Usuario 2 acierta pregunta 1 (2 aciertos distintos)
  ('GROUP BY', 1, 2),   -- Usuario 1 acierta pregunta 2 (1 acierto)
  ('AVG', 3, 3),        -- Usuario 3 falla pregunta 3 (correcta: COUNT)
  ('DROP TABLE', 4, 4); -- Usuario 4 falla pregunta 4 (correcta: CREATE TABLE)
```
<img width="471" height="167" alt="image" src="https://github.com/user-attachments/assets/7cf1e3ae-0f0a-4d19-969e-f4c0409306e5" />

### 6. Cuenta la cantidad de respuestas correctas totales por usuario (independiente de la
pregunta).

```sql
SELECT usuarios.id, usuarios.nombre, COUNT(preguntas.id) AS respuestas_correctas
FROM usuarios
LEFT JOIN respuestas ON usuarios.id = respuestas.usuario_id
LEFT JOIN preguntas
  ON respuestas.pregunta_id = preguntas.id
 AND respuestas.respuesta = preguntas.respuesta_correcta
GROUP BY usuarios.id, usuarios.nombre
ORDER BY usuarios.id;
```
<img width="434" height="164" alt="image" src="https://github.com/user-attachments/assets/0dfc6856-3aae-48ab-8214-496cb9f7df5d" />


### 7. Por cada pregunta, en la tabla preguntas, cuenta cuántos usuarios respondieron
correctamente.

```sql
SELECT preguntas.id, preguntas.pregunta, COUNT(DISTINCT respuestas.usuario_id) AS usuarios_correctos
FROM preguntas
LEFT JOIN respuestas
  ON preguntas.id = respuestas.pregunta_id
 AND respuestas.respuesta = preguntas.respuesta_correcta
GROUP BY preguntas.id, preguntas.pregunta
ORDER BY preguntas.id;
```
<img width="453" height="165" alt="image" src="https://github.com/user-attachments/assets/74886582-c94f-44b9-b86d-94afbe080708" />

### 8. Implementa un borrado en cascada de las respuestas al borrar un usuario. Prueba la
implementación borrando el primer usuario.

```sql
DELETE FROM usuarios WHERE id = 1;
SELECT * FROM respuestas;

```
<img width="470" height="113" alt="image" src="https://github.com/user-attachments/assets/9524b7ae-8306-487b-964e-7fbe2e3e9e8c" />

### 9. Altera la tabla usuarios de forma que se agregue un constraint a la columna edad que permita agregar sólo personas mayores de 18 años.

```sql
ALTER TABLE usuarios
  ADD CONSTRAINT chk_usuarios_edad_minima CHECK (edad >= 18);

INSERT INTO usuarios (nombre, edad) VALUES ('Menor', 16);
```
<img width="615" height="60" alt="image" src="https://github.com/user-attachments/assets/0520e9c8-df52-4e2c-890d-3d339f160557" />

### 10. Altera la tabla usuarios de forma que se agregue una columna email única.

```sql
ALTER TABLE usuarios
  ADD COLUMN email VARCHAR(255) UNIQUE;
```
<img width="293" height="105" alt="image" src="https://github.com/user-attachments/assets/85ca7450-b390-4ccc-8c7a-fd65a48db366" />
<br>
<img width="275" height="140" alt="image" src="https://github.com/user-attachments/assets/a4720ef5-bdb7-4f79-92fc-cdb3a0ad581a" />
<br>

---

# 🙋‍♂️ Autor
© 2026. Kevin Alcaino. Todos los derechos reservados.

