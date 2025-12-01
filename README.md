# 🥘 Platify  
Sistema de Evaluación Sensorial para Productos Gastronómicos

Platify es una aplicación desarrollada en **Flutter** con **Supabase** como backend. Permite registrar platos gastronómicos y recibir evaluaciones sensoriales de usuarios públicos. La administración de platos está reservada para usuarios autenticados, mientras que cualquier usuario puede evaluar sin necesidad de iniciar sesión.

---

## 📌 1. Descripción General del Sistema

El Sistema de Evaluación Sensorial para Productos Gastronómicos permite:

- Registrar platos con información detallada e imagen.
- Recibir evaluaciones sensoriales (olor, sabor, textura, apariencia).
- Mostrar estadísticas simples basadas en las evaluaciones.
- Restringir la gestión de platos a usuarios autenticados mediante **Supabase Auth**.

---

## 🎯 2. Objetivos del Sistema

- Proveer una plataforma simple para gestionar platos gastronómicos.  
- Permitir que usuarios no autenticados evalúen platos mediante calificaciones numéricas.  
- Generar estadísticas básicas sobre las evaluaciones recibidas.  
- Mantener una estructura sencilla para un desarrollo rápido.  
- Integrar funcionalidades esenciales mediante las capacidades de Supabase.  

---

## ⚙️ 3. Funcionalidades del Sistema

### **3.1 Gestión de Usuarios**
Autenticación manejada por **Supabase Auth**.

- Inicio de sesión con correo y contraseña.  
- Cierre de sesión del usuario autenticado.  
- Acceso restringido a las funciones administrativas (gestión de platos).  

---

### **3.2 Gestión de Platos**  
Disponible únicamente para usuarios con sesión iniciada.

- Crear nuevos platos (nombre, descripción, imagen).  
- Eliminar platos existentes.  
- Listar todos los platos registrados.  
- Consultar la información detallada de cada plato.  

---

### **3.3 Evaluación Sensorial de Platos**  
Disponible para cualquier usuario, incluso sin autenticación.

- Acceder a la lista pública de platos.  
- Visualizar detalles de cada plato.  
- Calificar atributos sensoriales con una escala del 1 al 10:  
  - Olor  
  - Sabor  
  - Textura  
  - Apariencia  
- Registrar la evaluación de forma anónima en Supabase.  

---

### **3.4 Estadísticas Básicas**  
(Disponible para usuarios autenticados)

- Mostrar el **promedio general** de cada plato.  
- Consultar el **total de evaluaciones** por plato.  
- Ver un **ranking simple** de los platos mejor calificados.  

---

## 🗂️ 4. Estructura de Datos en Supabase

### **Tabla: `platos`**
| Campo        | Descripción |
|--------------|-------------|
| id           | Identificador único |
| nombre       | Nombre del plato |
| descripcion  | Descripción del plato |
| imagen_url   | URL de la imagen almacenada en Supabase Storage |
| created_at   | Fecha de creación |
| created_by   | ID del usuario que creó el plato |

---

### **Tabla: `evaluaciones`**
| Campo      | Descripción |
|------------|-------------|
| id         | Identificador único |
| plato_id   | ID del plato evaluado |
| olor       | Puntaje de olor (1-10) |
| sabor      | Puntaje de sabor (1-10) |
| textura    | Puntaje de textura (1-10) |
| apariencia | Puntaje de apariencia (1-10) |
| created_at | Fecha de registro de la evaluación |

---

## 🛠️ 5. Tecnologías Utilizadas

- **Flutter** para la interfaz y lógica de la aplicación.  
- **Supabase** para:  
  - Autenticación  
  - Base de datos en PostgreSQL  
  - Almacenamiento de imágenes  
- **Supabase Storage** para almacenar imágenes de los platos.  

---

## 📄 Licencia
Este proyecto es de uso académico y puede adaptarse libremente para fines educativos.

---

Si quieres, puedo agregar ejemplos de endpoints, arquitectura del proyecto en Flutter, capturas, o una guía de instalación.
