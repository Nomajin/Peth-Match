

# **Arquitectura del Sistema — PetMatch**

**Módulo:** Proyecto Intermodular — 2.º DAW  
**Proyecto:** PetMatch  
**Equipo:** Noah Martos y Nerina Nahi  
**Fecha:** 29/11/2026

---

## **1\. Visión General de la Arquitectura**

### **1.1. Descripción general**

La aplicación seguirá una arquitectura desacoplada de cuatro capas. Esta separación permite dividir las responsabilidades del sistema, facilitar su mantenimiento y permitir que cada parte pueda evolucionar sin depender directamente de la implementación interna de las demás.

Las cuatro capas serán:

* **Capa 1 — Presentación:** interfaz web con la que interactúan los usuarios.  
* **Capa 2 — Lógica de negocio:** API REST desarrollada con Node.js y Express, encargada de procesar las peticiones y aplicar las reglas de PetMatch.  
* **Capa 3 — Persistencia:** base de datos PostgreSQL, donde se almacenará la información de usuarios, animales, protectoras y solicitudes de adopción.  
* **Capa 4 — Infraestructura:** contenedores Docker y redes necesarias para ejecutar y comunicar los servicios.

### **1.2. Flujo de datos**

El funcionamiento general seguirá este recorrido:

1. El usuario accede a PetMatch desde su navegador.  
2. El frontend muestra la interfaz y realiza una petición HTTP a la API del backend.  
3. Express recibe la petición y la dirige al controlador correspondiente.  
4. La lógica de negocio procesa la operación y consulta o modifica los datos mediante la capa de acceso a datos.  
5. PostgreSQL devuelve la información solicitada.  
6. El backend transforma el resultado en una respuesta JSON.  
7. El frontend recibe la respuesta y actualiza la información que se muestra al usuario.

La comunicación entre frontend y backend se realizará mediante HTTP y respuestas JSON. La comunicación entre backend y PostgreSQL se realizará a través de la red interna de Docker.

### **1.3. Tecnologías principales**

| Elemento | Tecnología | Función |
| ----- | ----- | ----- |
| Frontend | HTML, CSS y JavaScript | Interfaz de usuario |
| Backend | Node.js | Entorno de ejecución |
| Framework backend | Express | API REST |
| Base de datos | PostgreSQL | Persistencia de información |
| Contenedores | Docker | Entorno de ejecución aislado |
| Orquestación | Docker Compose | Arranque conjunto de servicios |
| Comunicación | HTTP y JSON | Intercambio de información |

---

## **2\. Diagrama de Arquitectura**

### **2.1. Arquitectura de cuatro capas**

El siguiente diagrama representa la arquitectura prevista para PetMatch y la comunicación entre sus componentes:

```
flowchart TB
    U["Usuario<br/>Navegador web"]

    subgraph C1["CAPA 1 — PRESENTACIÓN"]
        FE["Frontend<br/>HTML + CSS + JavaScript"]
    end

    subgraph C2["CAPA 2 — LÓGICA DE NEGOCIO"]
        API["API REST<br/>Node.js + Express"]
        ROUTER["Rutas"]
        CTRL["Controladores"]
        SERVICE["Servicios<br/>Reglas de negocio"]
        REPO["Acceso a datos"]
        API --> ROUTER --> CTRL --> SERVICE --> REPO
    end

    subgraph C3["CAPA 3 — PERSISTENCIA"]
        DB["PostgreSQL<br/>Base de datos"]
        DATA["Datos de PetMatch<br/>Usuarios, animales,<br/>protectoras y solicitudes"]
        DB --> DATA
    end

    subgraph C4["CAPA 4 — INFRAESTRUCTURA"]
        DOCKER["Docker Compose"]
        NET["Red interna Docker"]
        FEBOX["Contenedor frontend"]
        BEBOX["Contenedor backend"]
        DBBOX["Contenedor PostgreSQL"]
        DOCKER --> NET
        NET --> FEBOX
        NET --> BEBOX
        NET --> DBBOX
    end

    U -->|"HTTP"| FE
    FE -->|"HTTP / JSON"| API
    REPO -->|"SQL"| DB
    FE -.-> FEBOX
    API -.-> BEBOX
    DB -.-> DBBOX
```

### **2.2. Descripción de las capas**

**Capa 1 — Presentación**

Contiene la interfaz con la que interactúan los usuarios de PetMatch. Se utilizarán HTML, CSS y JavaScript para mostrar el catálogo de animales, sus fichas y las opciones de interacción.

El frontend enviará peticiones HTTP a la API REST y recibirá respuestas en formato JSON.

**Capa 2 — Lógica de negocio**

Estará desarrollada con Node.js y Express. Se encargará de recibir las peticiones, validar los datos, aplicar las reglas de negocio y coordinar las operaciones con la base de datos.

La estructura interna se organizará en:

* **Rutas:** definen los endpoints disponibles.  
* **Controladores:** reciben las peticiones y preparan las respuestas.  
* **Servicios:** contienen las reglas y operaciones propias de PetMatch.  
* **Acceso a datos:** centraliza las consultas a PostgreSQL.

Las respuestas de la API utilizarán JSON. Las operaciones privadas requerirán autenticación y autorización cuando corresponda.

**Capa 3 — Persistencia**

Se utilizará PostgreSQL como sistema gestor de bases de datos relacional.

Se almacenará información relacionada con:

* Usuarios y perfiles.  
* Animales publicados.  
* Protectoras y refugios.  
* Solicitudes de adopción.

La comunicación con la base de datos se realizará desde el backend. El frontend no accederá directamente a PostgreSQL.

La herramienta ORM o biblioteca de acceso a datos deberá coincidir con la que finalmente utilice el proyecto. No se considera implantada ninguna herramienta concreta hasta que esté integrada en el código.

**Capa 4 — Infraestructura**

Docker permitirá ejecutar los servicios de PetMatch en contenedores independientes. Docker Compose coordinará su configuración, sus dependencias y la red de comunicación.

Los puertos previstos para el entorno de desarrollo deberán coincidir con los declarados en `docker-compose.yml`:

| Servicio | Puerto del contenedor | Acceso |
| ----- | ----- | ----- |
| Frontend | 80, si se sirve mediante servidor web | Navegador |
| Backend Express | 3000 | API REST |
| PostgreSQL | 5432 | Red interna Docker |

El puerto de PostgreSQL no necesita exponerse públicamente para que el backend pueda conectarse: ambos servicios pueden comunicarse mediante el nombre del servicio dentro de la red de Docker.

---

## **3\. Patrones de Diseño Aplicados**

Para mantener el código organizado, facilitar su mantenimiento y evitar dependencias innecesarias, se contemplan los siguientes patrones.

### **3.1. Patrón Repository**

**Capa:** Backend.

El patrón Repository separa las operaciones de acceso a datos de la lógica de negocio.

En PetMatch se utilizará para centralizar las consultas relacionadas con los animales, usuarios, protectoras y solicitudes de adopción.

Por ejemplo, las operaciones para obtener los animales disponibles se mantendrán separadas de las reglas que determinan cómo deben mostrarse o filtrarse.

**Problema que resuelve:** evita que los controladores y servicios tengan consultas a la base de datos repartidas por todo el proyecto.

**Ventajas:**

* Facilita el mantenimiento.  
* Reduce el acoplamiento con PostgreSQL.  
* Permite modificar consultas sin alterar toda la lógica de negocio.  
* Facilita las pruebas del backend.

### **3.2. Patrón DTO (Data Transfer Object)**

**Capa:** Backend.

Los DTO permiten definir qué información se recibe o se devuelve en las comunicaciones entre el frontend y el backend.

En PetMatch se aplicarán, por ejemplo, al registrar un usuario, crear una ficha de animal o enviar una solicitud de adopción.

El backend validará los datos recibidos y devolverá únicamente la información necesaria para cada operación.

**Problema que resuelve:** evita enviar directamente todos los campos internos de las entidades de la base de datos y ayuda a controlar los datos que entran y salen de la API.

**Ventajas:**

* Mejora la validación de datos.  
* Evita exponer información interna innecesaria.  
* Mantiene una estructura de respuestas coherente.  
* Facilita la evolución de la API.

### **3.3. Patrón Middleware**

**Capa:** Backend.

Express permite utilizar middleware para ejecutar funciones durante el procesamiento de una petición HTTP.

En PetMatch se utilizará para tareas comunes como validar la autenticación, comprobar permisos, gestionar errores y procesar datos recibidos.

Por ejemplo, las operaciones de administración de animales deberán comprobar que la persona que realiza la petición tiene permisos de protectora.

**Problema que resuelve:** evita repetir las mismas comprobaciones en todos los controladores.

**Ventajas:**

* Centraliza tareas comunes.  
* Facilita la protección de rutas privadas.  
* Mejora la organización del backend.  
* Permite gestionar errores de forma uniforme.

### **3.4. Organización del frontend mediante componentes y responsabilidades separadas**

En el frontend se procurará separar la estructura visual, los estilos y la lógica JavaScript.

Por ejemplo, el catálogo de animales, las tarjetas de cada animal y los filtros tendrán responsabilidades diferenciadas.

**Problema que resuelve:** evita concentrar toda la interfaz y su comportamiento en un único archivo o bloque de código.

**Ventajas:**

* Facilita la reutilización de elementos.  
* Simplifica los cambios visuales.  
* Mejora la legibilidad.  
* Facilita la ampliación de nuevas funcionalidades.

---

## **4\. Estrategia de Rendimiento y Escalabilidad**

PetMatch aplicará medidas de optimización en la base de datos, el backend y el frontend para evitar consultas innecesarias y mejorar los tiempos de respuesta.

### **4.1. Indexación de la base de datos**

Se estudiará la creación de índices en los campos utilizados frecuentemente en búsquedas y filtros.

En particular, se valorarán índices para:

* Identificadores utilizados en relaciones entre tablas.  
* Estado de disponibilidad de los animales.  
* Localización de los animales o protectoras.  
* Campos utilizados habitualmente en búsquedas.

**Objetivo:** reducir el tiempo de ejecución de las consultas frecuentes del catálogo.

Los índices se añadirán según las consultas reales de la aplicación y se comprobará su utilidad mediante el análisis de consultas de PostgreSQL.

### **4.2. Paginación de resultados en la API**

El catálogo de animales no devolverá todos los registros en una única petición cuando el volumen de información sea elevado.

Se implementará paginación en el endpoint del catálogo, utilizando parámetros como:

* `page`: número de página.  
* `limit`: cantidad máxima de resultados por página.

Ejemplo de petición:

```
GET /api/animals?page=1&limit=10
```

La respuesta incluirá los animales correspondientes y, cuando proceda, información de paginación.

**Objetivo:** limitar la cantidad de información transferida y reducir el trabajo del backend y del navegador.

### **4.3. Diseño Stateless del backend**

El backend se diseñará para que las peticiones puedan procesarse sin depender de datos de sesión almacenados en la memoria de una instancia concreta del servidor.

La autenticación se realizará mediante un mecanismo basado en tokens, como JWT, si se adopta en la implementación definitiva.

**Objetivo:** facilitar que el backend pueda escalar horizontalmente mediante varias instancias sin depender de una sesión local.

Los tokens deberán validarse en las rutas protegidas y no deberán contener información sensible innecesaria.

### **4.4. Optimización del frontend**

Se evitará cargar información innecesaria en la primera visualización de la aplicación.

Se procurará:

* Cargar únicamente los datos necesarios para la pantalla actual.  
* Utilizar imágenes optimizadas y tamaños adecuados.  
* Evitar peticiones repetidas cuando los datos no hayan cambiado.  
* Separar los archivos JavaScript y CSS para facilitar su mantenimiento.

**Objetivo:** mejorar la carga inicial y reducir el consumo de recursos del navegador.

---

## **5\. Validación mediante Prueba de Concepto (PoC)**

### **5.1. Objetivo de la PoC**

La Prueba de Concepto de PetMatch, también denominada *Walking Skeleton*, tiene como objetivo demostrar que los tres componentes principales de la aplicación pueden comunicarse correctamente:

1. Frontend.  
2. Backend.  
3. Base de datos PostgreSQL.

La prueba debe verificar una comunicación real entre los servicios, sin sustituir la base de datos por datos simulados.

### **5.2. Estructura de carpetas prevista**

La estructura de la PoC se organizará de forma similar a la siguiente, adaptándola a los nombres reales del repositorio:

```
PetMatch/
│
├── frontend/
│   ├── index.html
│   ├── css/
│   └── js/
│
├── backend/
│   ├── src/
│   │   ├── routes/
│   │   ├── controllers/
│   │   ├── services/
│   │   └── repositories/
│   ├── package.json
│   └── Dockerfile
│
├── database/
│   └── init.sql
│
├── DOCS/
│   └── ARCHITECTURE.md
│
├── docker-compose.yml
└── README.md
```

### **5.3. Flujo vertical de prueba**

La PoC comprobará el siguiente recorrido:

1. PostgreSQL se inicia dentro de su contenedor.  
2. Se crea una tabla de prueba o se ejecuta una semilla inicial.  
3. El backend se conecta a PostgreSQL mediante la red interna de Docker.  
4. El endpoint de comprobación consulta la base de datos.  
5. El frontend realiza una petición al endpoint.  
6. El navegador muestra los datos obtenidos desde PostgreSQL.

El endpoint de prueba podrá utilizar una ruta como:

```
GET /api/health
```

La respuesta deberá indicar el estado de la conexión y, si se utiliza una tabla de prueba, mostrar algún dato recuperado realmente de ella.

**Importante:** una respuesta que únicamente indique que Express está funcionando no demuestra por sí sola la conectividad con PostgreSQL. La prueba debe ejecutar una consulta real a la base de datos.

### **5.4. Arranque de la aplicación con Docker**

Con Docker y Docker Compose instalados, desde la raíz del repositorio se ejecutará:

```
docker compose up --build
```

Este comando construirá las imágenes necesarias y levantará los servicios definidos en `docker-compose.yml`.

Para comprobar el estado de los contenedores:

```
docker compose ps
```

Para consultar los registros de ejecución:

```
docker compose logs
```

Para detener los servicios:

```
docker compose down
```

Si se necesita reconstruir los servicios después de modificar el código:

```
docker compose up --build
```

La aplicación se abrirá desde la dirección y el puerto configurados para el servicio frontend en el archivo `docker-compose.yml`.

El endpoint de comprobación se consultará desde el navegador o mediante una herramienta HTTP, utilizando el puerto publicado por el backend.

### **5.5. Comprobaciones de funcionamiento**

Para considerar validada la PoC deberán comprobarse los siguientes puntos:

| Comprobación | Resultado esperado |
| ----- | ----- |
| Inicio de Docker Compose | Los servicios arrancan correctamente |
| Contenedor PostgreSQL | Se encuentra en estado operativo |
| Conexión backend-BD | El backend realiza una consulta real |
| Endpoint de prueba | Devuelve una respuesta correcta |
| Comunicación frontend-backend | El frontend recibe la respuesta de la API |
| Visualización en navegador | Se muestran los datos obtenidos de la base de datos |

### **5.6. Evidencias visuales**

Se añadirán capturas reales de la ejecución de la PoC para demostrar el funcionamiento de los servicios.

**Captura 1 — Contenedores Docker en ejecución**

Insertar una captura del resultado de:

```
docker compose ps
```

Debe poder comprobarse que frontend, backend y PostgreSQL están iniciados.

![Contenedores Docker](capturas/docker-compose-ps.png)

**Captura 2 — Respuesta del endpoint**

Insertar una captura del endpoint de comprobación mostrando la respuesta obtenida tras consultar PostgreSQL.

![Consulta SQL](capturas/postgresql.png)

**Captura 3 — Frontend funcionando en el navegador**

Insertar una captura de la página web mostrando los datos recibidos desde el backend.

![Página web](capturas/frontend.png)

**Captura 4 — Respuesta de la API** 

![Respuesta API](capturas/api.png)

### **5.7. Resultado esperado**

La PoC se considerará satisfactoria cuando se demuestre que los tres servicios funcionan conjuntamente y que el frontend puede mostrar información obtenida de PostgreSQL a través de la API REST.

Esta prueba constituye la base técnica sobre la que se desarrollarán posteriormente las funcionalidades completas de PetMatch, como el catálogo de animales, los perfiles de usuario, la información de las protectoras y las solicitudes de adopción.
