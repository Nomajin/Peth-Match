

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

**Captura 2 — Respuesta del endpoint**

Insertar una captura del endpoint de comprobación mostrando la respuesta obtenida tras consultar PostgreSQL.

![][image1]

**Captura 3 — Frontend funcionando en el navegador**

Insertar una captura de la página web mostrando los datos recibidos desde el backend.

**![][image2]**

**Captura 4 — Respuesta de la API** 

### **5.7. Resultado esperado**

La PoC se considerará satisfactoria cuando se demuestre que los tres servicios funcionan conjuntamente y que el frontend puede mostrar información obtenida de PostgreSQL a través de la API REST.

Esta prueba constituye la base técnica sobre la que se desarrollarán posteriormente las funcionalidades completas de PetMatch, como el catálogo de animales, los perfiles de usuario, la información de las protectoras y las solicitudes de adopción.

[image1]: <data:image/png;base64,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>

[image2]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAloAAAEZCAIAAADAHRziAAAXZUlEQVR4Xu3df3DcdZ3H8e8f/WNnzEx3hs6wMzBjio6YHl67GmlTtU1jKzQ52iGVAsVSa7GA/XH0+gOhBSyGIHeZnpaWimLQ1rSUklLBbRXcyoEEEUlP4cJ5nQY0k9tDiqvDZ9w/Mpm9z+f73exu3ptAxTSfTz95PuY9m+9+9vv97pZ5z/s1303YDeZe2lg/s4miKIqiJnIFlUvWa9pFtRRFURQ1nuVcHFa+RIqiKIo62+VQHM6a3hC9plkzPlu+XvmiKYqiKGpsy6E4jF5Q5XrxIYqiKIo6SzVqHP7i2H9WLo5YjfOuqlwU1f0f/6Pr5Wf+W99WPqprzicXRi8ouvvSc93Hjz2beeP/rrz8On1XXy+WXnTtTZX/jGK1r1zw7Z+9VLlu6qML5ApFURRFhTVyHL749KuVi6PVogXX3L5he+V6sYoReO+2naPF4T9+ZJZ+NbOTC/S2TkF9+73de/XtxjVbox1KLzqMw9t2/vj3r/5Gb9y1+6d6/+vue/7FzoemRXH47B/MyszZM2q/8GL3H26sn71u509PdO6ZNnO9Xp9e95UfrL1y5zUN82/8/sJptTuva5i/tmPJJbWVK5X/sSiKoihfa4Q41NeFhx4+VqzKHaK6etHKW278alS337L98rnNlftENVoEltc/XPTJaUOXhseOPK1vjzySKt+h9KLDOLxxttk+uu3qdbNn642Vdx0+2X2qrXlu8erwuZ8/8uKzj+iNe4785q4fPP/52tk6DosnSXV2HNn3Xb3xpdra6XNuu/WzdZUrpWekKIqifK8R4rD+rF0d6vrZkV9W7lA//Orwf1/P6NvDB57Ut5vWbot2KL3oMA6/fY1551OH385w48TRb834zO06Dn9YFodHXzIbR35pbm878JtLy95lXfeputrPff2musK14KJLRlgpPSNFURTle40ch/Vn53eH73KZKH53+NgPj0S/O1w4d0m9+N0hRVEURY11jRqH41/RC/rkJXNHe4iiKIqizlI5FIf8f4cURVGUrXIoDqOqfIkURVEUdbbLuTisD3+P+Ilpn4n+1pSiKIqixqFcjEOKoiiKGuciDimKoiiKOKQoiqIo4pCiKIqi6ivj8Ctf+pdf/eLXuu7eel/l3hRFURTlZck41EEYbaxfvTnKRV1PPZmuPPJM6vYrFlcuvks9/v1hGdx+8PHi9g3bS9sj1ortjy+sWByx7rnj38QGRVEUNcFr1DgcbfFXv3hm/sym+U133DRf7lZZf2ccjlKLR4y9M4xDHYGP7O0s36AoiqKo94jDy+Zc+bOjPy9fabvu6kN7tu//xi33LjVRN//z99V/btOdzYsXLt9Z3OfHD26//UHzVRg6Dh98zHwSt944tE/vsPiKuqb6+ZvKdzbn7HjywcfMxZ+OQ72bfvSGhqb9B9t3HThU/6kvmBN+67brbj903bZD4f4mDvVdcyp9t2Ft2/IlOpvDOFzc/KmmtTuOLbx805lEI0VRFEVF9W5xeNetrQ9/+4dLr1hRvrilSefZWr3x4E1XHzp8YP7ie6I4rK+/qXlO08KGJSvqmx5/cPvSjQfmhyl4Q+vj9fVf1CkVxmFT2w1fqK9bXD9nib6+/Lo+qsGc6t59T26433ypUxSH85fet3Z+096D+4px+PieO3T+zW9YcsUN39FJqZ8iisO2A8f0835z+ZJDrbdFV4f6/HsP6qOW1M/5ovinFYs3SymKoihR7xaH9eGXN+nbx/YfqTzyHC3eLKUoiqIqS8ahqLZ77tcBueDTf9uvACmKoijq3Kr3iEOKoiiKmghFHFIURVEUcUhRFEVRxCFFURRF6QoUAAATHnEIAABxCAAAcQgAgCIOAQBQxCEAAIo4BABAEYcAACjiEAAARRwCAKCIQwAAFHEIAIAiDgEAUMQhAACKOAQAQBGHAAAo4hAAAEUcAgCgiEMAABRxCACAIg4BAFDEIYDx1Pujr1VVz5OrgAOIQ2AC6OvSISRK7lPypxEfHTrwMrFy3uL2sr3eA3EIZxGHwAQQxuGJtwv3Lghj7JnMsF2K3j6xb8TEkjn6x98Sh/AJcQhMAMPj8MQDN+u7655+U719qhBp4e3mY30H1zUXY+/+E38qP0dx/eDvzN3vXHtZ1Zx7LxqKw54DJufOSxYOjw5Z/LHCIaY+9s9qKA6TxcVpN5eeALCKOAQmgPI4fLsviqJ+peo/VIquF9pWRdsvfOP64mK56KiWpnlVM78W3T146k8XVF4dhleNvX9R6i/miQ6eChczv922facaisP+v5i1KHr3huEKWEccAhNA5e8OZ27Wy9FFYXmp4XFY37QqKjUUh2+/uCfKs2ifUhz2/br8PCYO33iqsFGm/M3Snn2b9fb9rwy7BgVsIQ6BCWD4m6VF0S8RxWJ5HBbjrbgdbVx+q061f1LFOAzPf8Hyg+aYjMlFk4LhhnjS8jjsfXQrcQh3EIfABDBKHL7w7+YN0gua2lTmtTAar1dDv1nU13/9fxy2czEOo9/8Xf198zZoIQ7feMY8evEq9UbhGvEnbwwd8qHr9anqphWOJQ7hLOIQmABGiUNt7yZzLRhVT7TDH1+L7q7+UV/5nsU4/Mmt1xR3Lr5Zuvnywkmu/17hL073/k71v2j+SDWqlqfN2YhDOIs4BACAOAQAgDgEAEARhwAAKOIQAABFHAIAoIhDAAAUcQgAgCIOAQBQxCEAAIo4BABAEYcAACjiEAAARRwC55b+41uCIGj/L7lecPrUlq/eKRdHN1mf6/ylcvW9nG+OWqSfbMumLf1/lo/+7cx59I+5HwhWP9FfXH31u4v085T2As4yug04l6yfFly2aPrkRbvlA+/L3xeHY4w4hF10G3DuONUZJsRpffvym2bB5NkHqpeuXKF/xuruVP1pvXE6jJbqD8aWLjeJEpt0/tKG6iha0pumB+fNXN9YuFuMQ/1z9Z70oouCpftORedvP7B//aKLJzfuKD759El6Odi/507zQ8fhn/v1z1dPq5mTgkW3tO5/eHd0zs4bzMnbH96tT169slOdflXfvWxt68zzguDj66MnrZ4cRK/5ef2vCM+jwtcc+0Cs/Zvm8rf12dPFODSnmzzz5cOt+jh9NxYE61t279/TGj0KjBX6CThnLDLXZRerMFFil5o3RcM4nKsKWTW9PA7DYDM5pxMr2jA/3nz5fHOMcXooDvsPry4sGeb8ha2GFcWnjhanb0qrwlGlOFz/8Vi0f+q35pl0HMbqWvXG6V/t0Dm2Y455NDyB2T/1e3P4jm6zp37NW57uL4/DFY+a12wCddr6YhxGJ4+sP9o/t/D6Yy+XriSBMUAcAueM8mAIhl/ezTShMywOozce9d1T4a/3ov11ni7d83Jxt6E4XBGlYJnTq6+aa57jI6uLS/rexSPFoda5p3XuNJPVZrsYh12tw+Iw3D+Kw/2/Mwv6NY8chytlHOoUjF5DpL1ty/QPFlMWGBv0E3COePP5YCjbou3+P7+fOJy7rdO8bxkEnd2nhg43745WN65ffenk6bekopOkjqZ2b1saTDaXnpGLzUFBe/Rm6XmlONS3ux9N6f2jpyh/s/T8q9qjN0sXbdoxc3L4dm6YpqPFoTmwbb2+1evFOIyuBjsP6GtN80/Wt/ufSKWeiN43BsYM/QRgLJmrw8+VfuMInCuIQwBjiTjEOYo4BACAOAQAgDgEAEARhwAAKOIQAABFHAIAoIhDAAAUcQgAgCIOMUEMDAzkAffozpTNCkuIQ/iPLITLZL/CEuIQ/pPjB3DJ4OCgbFnYQBzCf3L8AI6RLQsbiEP4T84ewDGyZWEDcQj/ydkDOEa2LGwgDuE/OXsAx8iWhQ3EIfwnZw/gGNmysIE4hP/k7AEcI1sWNhCH8J+cPYBjZMvCBuIQ/pOzB3CMbFnYQBzCf3L2AI6RLQsbiEP4T84ewDGyZWEDcQj/ydkDOEa2LGwgDuE/OXve6Q5KppY/UhMEufL7wLiQLQsbiEP4T86eUMe1iV2vmezLnUzpVNzY3p0P4zD9wMb4pCA7kNeLD53UO2SDWJ08GBhTsmVhA3EI/8nZE4riMHeiTceevpucFNRsSOs4zOo7ud4g3th1RzJINHe31nW8Lg4FxphsWdhAHMJ/cvaEojjMPrUmisPGeJC4tmPozdLwilCHYhDodXEgMOZky8IG4hD+k7MnVHyztC4exKunBkEsM2DeLE1U65tg2aO9+qH05hreKcU4kC0LG4hD+E/OnjP20FWJVJ9cBMacbFnYQBzCf3L2nJlGfdV4SaNcBc4C2bKwgTiE/+TsARwjWxY2EIfwn5w9gGNky8IG4hD+k7MHcIxsWdhAHMJ/cvYAjpEtCxuIQ/hPzh7AMbJlYQNxCP/J2QM4RrYsbCAO4T85ewDHyJaFDcQh/CdnT958PHekd0A+NIpcx4j/P37GfPy31vEK34SB90+2LGwgDuE/OXvy+Vhti1x6fzKpmnVp/bOuKkYe4n2TLQsbiEP4T86esqtDfdkXr16mV7ID5kst9EZ8Xlv33eZzSuumJPSjnX35nvaNPe+Yq8OpN6f0emzGxtKJojgcyAZVDXrnthPmKzKa23vjgT42n4yF35VxR5d5xkRz6ShgONmysIE4hP/k7Km4Oux6tEXHXrLKZFjso2t2LYinj6d15XI9PYWLPhOHzTs6w3XzzYgFQ1eH4S49HUfNUV2vZOIJ8+luybj5buE1R813RiWqkqWjgOFky8IG4hD+k7NHX6t9eFkUeNmBbKwq2ftcRypjLua6X+9t2NmTe2VX+rVMIqEv+PLxWasaq2O9OROH8QsbMpnempUd3Q+sSr8Vnqg8DnX+rdy1a11DywvZ8jiMTanLnOxKbi7tBgiyZWEDcQj/ydkziii9gPEnWxY2EIfwn5w9gGNky8IG4hD+k7MHcIxsWdhAHMJ/cvYAjpEtCxuIQ/hPzh7AMbJlYQNxCP/J2QM4RrYsbCAO4T85ewDHyJaFDcQh/CdnD+AY2bKwgTiE/+TsARwjWxY2EIfwn5w9gGNky8IG4hD+k7MHcMng4KBsWdhAHMJ/AwNn+q2GwPiT/QpLiENMCCQi3KQ7UzYrLCEOAQAgDgEAIA4BAFDEIQAAijjExDE4OCj/jAGwir+jcQpxiAlBziHAGbJZYQlxCP/J8QO4hGtERxCH8J8cP4BjZMvCBuIQ/pOzB3CMbFnYQBzCf3L2AI6RLQsbiEP4T84ewDGyZWEDcQj/ydkDOEa2LGwgDuE/OXsAx8iWhQ3EIfwnZw/gGNmysIE4hP/k7AEcI1sWNhCH8J+cPYBjZMvCBuIQ/pOzB3CMbFnYQBzCf3L2AI6RLQsbiEP4T84ewDGyZWEDcQj/ydmTzwdBkMrIRcAW2bKwgTiE/+TsGR6Hve3Na57K5jOdejGfSQXB1Fy4Qz6fbZhVF+48tfxYYMzJloUNxCH8J2fPu8Zh4tqOaAd9u2tDc2DEcmXHAmNOtixsIA7hPzl7hsdh9vjGmnWpji/XFOJweWe0Q+6lFrPyVhdxiLNNtixsIA7hPzl7AMfIloUNxCH8J2cP4BjZsrCBOIT/5OwBHCNbFjYQh/CfnD2AY2TLwgbiEP6TswdwjGxZ2EAcwn9y9gCOkS0LG4hD+E/OHsAxsmVhA3EI/8nZAzhGtixsIA7hPzl7AMfIloUNxCH8J2cP4BjZsrCBOIT/5OwJP4Mt0jsgHxpFrqNPLhXkMjVTgjX/aj7aDXh/ZMvCBuIQ/pOzJ5+P1bYUt3sOt8QuTOqNmik18UlB7ztmMR4LOk+aTypd9empy+7ujOIw3Wo+0Ts7kE9vqInSMfdSS82GdHQes3euNxYEjRse6rotGX3SqT7h1sO9hWcCRiFbFjYQh/CfnD366vDDy9LH07r0drIqSL9iPs87WZXQt7GPrtm1IK43Ns6IZd/p6Sl8ereJw1VPmN0SUxqK5+l5oLHtRC4/kDFXmlOac33p6KIzn8+m38q3zYvpfbbOiJ3xNSgmKNmysIE4hP/k7Bl+dah1PdrS2TcsDqOwzOWGxWHzjs5wvbt4YO7kQzXrUtFmPNHcOMXkX+fyhIjDDHGIdyVbFjYQh/CfnD1lvzvUIdexoSGWqNGLyfhU89vE8M3SuupY23FzLdjy5cbmzR1RHHbtbYnHYj3Z0pulRq43URXUXWvyNfvCQzXzlmVf69CXjEEQy+pzJoK2p4a+SgoYhWxZ2EAcwn9y9oxCx6FcAsaFbFnYQBzCf3L2AI6RLQsbiEP4T84ewDGyZWEDcQj/ydkDOEa2LGwgDuE/OXsAx8iWhQ3EIfwnZw/gGNmysIE4hP/k7AEcI1sWNhCH8J+cPYBjZMvCBuIQ/pOzB3CMbFnYQBzCf3L2AI6RLQsbiEP4T84ewCUDAwOyZWEDcQj/6XEjJxDgDNmvsIQ4xEQxODgo5xBgFdeFTiEOAQAgDgEAIA4BAFDEIQAAijjExMGf0sA1/CmNU4hD+I//0QIuk/0KS4hD+E+OH8Alg4ODsmVhA3EI/8nxAzhGtixsIA7hPzl7AMfIloUNxCH8J2cP4BjZsrCBOIT/5OwBHCNbFjYQh/CfnD2AY2TLwgbiEP6TswdwjGxZ2EAcwn9y9gCOkS0LG4hD+E/OHsAxsmVhA3EI/8nZAzhGtixsIA7hPzl7AMfIloUNxCH8J2cP4BjZsrCBOIT/5OzJ5wMjrjd2LYzrLfkwML5ky8IG4hD+k7MnjMNll5gUDIJYXVW0ESSqpwaJ5nyu1wRkrieoXiYPA84O2bKwgTiE/+TsCcOv+/CaVCYX1G5tCOOwuK5vs8e36o0s3wqF8SJbFjYQh/CfnD1h7GUG8kE8kX4rb+LwrXQwqyVa17ddrQ2JeKAfAsaHbFnYQBzCf3L2DMVhPAy/6OqwZkqsYXnLxgVTW7+SDCYlo31SfeI44KyQLQsbiEP4T84ewDGyZWEDcQj/ydkDOEa2LGwgDuE/OXsAx8iWhQ3EIfwnZw/gGNmysIE4hP/k7AEcI1sWNhCH8J+cPYBjZMvCBuIQ/pOzB3CMbFnYQBzCf3L2AI6RLQsbiEP4T84ewDGyZWEDcQj/ydkDOEa2LGwgDuE/OXvy+Vit+YTSMZBJ1axL6591VbGcfAw4U7JlYQNxCP/J2VP4vkMjn8/Fwy9yyg7kk5PMh5fG57V1312nN+qmJPSjnX35nvaNPe/kOvryU29O6fXYjI2lE0VxOJANqhr0zm0ncrkTbc3tvfFAH5tPxswJk3d0mWdMNJeOAoaTLQsbiEP4T86e4VeH2ROd0RdZJKummocuXNYyqxCWvdnu3sLXPJk4LKyGH/BdkEklrmxLHzeBl3+nO3o8cVVHPNFoThg3J9z6XFbfTo2ZbWBEsmVhA3EI/8nZo6/VPrwsfTytKzuQjVUle5/rSGXMxVz3670NO3tyr+xKv5ZJJPQFXz4+a1Vjdaw3Z+IwfmFDJtNbs7Kj+4FVha9/GnqzNJJcuWvXuoaWF7LlcRibUpc52ZXcXNoNEGTLwgbiEP6Ts2cUUXoB40+2LGwgDuE/OXsAx8iWhQ3EIfwnZw/gGNmysIE4hP/k7AEcI1sWNhCH8J+cPYBjZMvCBuIQ/pOzB3CMbFnYQBzCf3L2AI6RLQsbiEP4T84ewDGyZWEDcQj/ydkDOEa2LGwgDuE/OXsAx8iWhQ3EIfwnZw/gksHBQdmysIE4hP/k+AFc8te//lW2LGwgDjEhDAwUvpkCcIruTNmssIQ4BACAOAQAgDgEAEARhwAAKOIQAABFHAIAoIhDAAAUcQgAgCIOAQBQxCEAAIo4BABAEYcAACjiEAAARRwCAKCIQwAAFHEIAIAiDgEAUMQhAACKOAQAQBGHAAAo4hAAAEUcAgCgiEMAABRxCACAIg4BAFDEIQAAijgEAEARhwAAKOIQAABFHAIAoIhDAAAUcQgAgCIOAQBQxCEAAIo4BABAEYcAACjiEAAARRwCAKCIQwAAFHEIAIAiDgEAUMQhAACKOAQAQBGHAAAo4hAAAEUcAgCg/T+fx+fUwVrqXwAAAABJRU5ErkJggg==>