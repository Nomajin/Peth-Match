
# Arquitectura del sistema Pet-Mach

## 1. Introducción

Pet-Mach es una plataforma web destinada a facilitar la adopción de animales. El objetivo de esta Prueba de Concepto (PoC) es comprobar el funcionamiento de una arquitectura web formada por un frontend, un backend y una base de datos, utilizando Docker para ejecutar los distintos servicios.

## 2. Tecnologías utilizadas

Las tecnologías utilizadas en el proyecto son:

- **Frontend:** HTML, CSS y JavaScript (Vanilla JS).
- **Servidor web:** Nginx.
- **Backend:** Node.js y Express.
- **Base de datos:** PostgreSQL 15.
- **Contenedores:** Docker y Docker Compose.

La aplicación utiliza JavaScript para solicitar los datos de los animales al backend mediante peticiones HTTP.

## 3. Arquitectura del sistema

La arquitectura está dividida en tres partes principales:

### 3.1. Capa de presentación

Está formada por el frontend desarrollado con HTML, CSS y JavaScript. Nginx se encarga de servir la página web y de redirigir las peticiones de la API al backend.

### 3.2. Capa de lógica de negocio

Está desarrollada con Node.js y Express. El backend proporciona los endpoints necesarios para consultar los animales y comprobar la conexión con la base de datos.

Endpoints principales:

- `/`: comprueba que la API funciona.
- `/health`: comprueba el estado de la conexión con PostgreSQL.
- `/api/animales`: devuelve los animales almacenados en la base de datos.

### 3.3. Capa de persistencia

Utiliza PostgreSQL 15 para almacenar la información de los animales.

La base de datos contiene una tabla llamada `animales`, con los campos `id`, `nombre` y `especie`.

## 4. Contenedores Docker

El proyecto utiliza Docker Compose para gestionar tres servicios:

| Servicio | Tecnología | Puerto |
|---|---|---|
| frontend | Nginx | 8080 |
| backend | Node.js y Express | 3000 |
| database | PostgreSQL 15 | 5432 |

Los servicios se comunican mediante la red interna creada por Docker Compose.

El backend se conecta a PostgreSQL utilizando el nombre del servicio `database`. El frontend utiliza Nginx como proxy inverso para enviar las peticiones `/api/` al backend.

Se utiliza un volumen llamado `postgres_data` para conservar los datos de PostgreSQL.

## 5. Ejecución de la PoC

Para iniciar los servicios, desde la carpeta raíz del proyecto se ejecuta:

```bash
docker compose up -d --build
```

Para comprobar el estado de los contenedores:

```bash
docker compose ps
```

Para detener los servicios:

```bash
docker compose down
```

La aplicación web se puede consultar desde el navegador en:

`http://localhost:8080`

## 6. Pruebas realizadas

Se han realizado las siguientes comprobaciones para verificar el funcionamiento de la PoC:

1. Comprobación de que los tres contenedores se ejecutan correctamente mediante `docker compose ps`.
2. Acceso al frontend desde el navegador.
3. Consulta de los registros almacenados en PostgreSQL.
4. Consulta de los animales mediante el endpoint `/api/animales`.
5. Comprobación de la comunicación entre Nginx, el backend y la base de datos.

Los datos de prueba almacenados en PostgreSQL son:

| ID | Nombre | Especie |
|---|---|---|
| 1 | Toby | Perro |
| 2 | Luna | Gato |
| 3 | Max | Perro |

## 7. Conclusión

La Prueba de Concepto ha permitido comprobar que los servicios del sistema Pet-Mach funcionan correctamente y se comunican entre sí.

El frontend muestra los animales disponibles, el backend obtiene la información mediante consultas a PostgreSQL y Docker Compose permite ejecutar toda la arquitectura de forma coordinada.

## 8. Evidencias de funcionamiento

### 8.1. Estado de los contenedores Docker

![Contenedores Docker](capturas/docker-compose-ps.png)

### 8.2. Frontend de Pet-Mach

![Página web](capturas/frontend.png)

### 8.3. Consulta de PostgreSQL

![Consulta SQL](capturas/postgresql.png)

### 8.4. Respuesta de la API

![Respuesta API](capturas/api.png)

