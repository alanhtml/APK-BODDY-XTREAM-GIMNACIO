# ⚡ BodyXtream - Sistema de Gestión de Entrenamiento de Alto Rendimiento

BodyXtream es una plataforma integral diseñada para gimnasios y centros de entrenamiento personalizado. Combina una interfaz estética "Neon-Fit" con una robusta arquitectura de software orientada al rendimiento y la escalabilidad.

## 🚀 Características Principales

### 🏗️ Para Entrenadores (Staff)
- **Centro de Comando:** Dashboard con estadísticas en vivo de alumnos activos y sesiones del día. Incluye gráficos de rendimiento utilizando `fl_chart`.
- **Gestión de Alumnos:** Asignación de atletas inscritos y visualización de perfiles físicos detallados (Peso, Altura, Tipo de Cuerpo, Objetivos).
- **Agenda Inteligente:** Control total de clases, horarios y cupos disponibles en tiempo real con sincronización con Firestore.
- **Plantillas de Rutinas:** Creación y edición de plantillas predeterminadas para optimizar la programación de entrenamientos.

### 🏃 Para Clientes (Atletas)
- **Perfil Físico:** Registro inicial de métricas, objetivos y condiciones físicas necesarias para el diseño de planes.
- **Seguimiento de Progreso:** Visualización de la evolución del entrenamiento y métricas personales.
- **Reserva de Clases:** Sistema de inscripción a sesiones disponibles según el cupo establecido por el entrenador.
- **Membresía:** Control de acceso dinámico. El sistema bloquea automáticamente el uso si la membresía no está activa o ha expirado.

## 🛠️ Stack Tecnológico
- **Frontend:** Flutter (Dart).
- **Gestión de Estado:** `Provider` para una arquitectura limpia y reactiva.
- **Backend:** Firebase Ecosystem:
  - **Cloud Firestore:** Base de datos NoSQL en tiempo real.
  - **Firebase Auth:** Autenticación segura y gestión de roles.
- **UI/UX:** Estilo visual "Dark & Neon" con fuentes Montserrat, Inter y Space Grotesk.

## 📂 Estructura del Proyecto
```text
lib/
├── models/         # Modelos de datos (User, Routine, Class)
├── providers/      # Lógica de estado (Auth, Membership status)
├── services/       # Comunicación con Firebase y APIs externas
└── ui/             # Vistas de la aplicación
    ├── auth/       # Login, Registro, Perfil Físico y Pantalla de Expiración
    ├── cliente/    # Dashboard y funcionalidades del alumno
    └── entrenador/ # Gestión de agenda, alumnos y rutinas
```

## 🧪 Estrategia de Calidad (BDD)
Este proyecto implementa **Behavior Driven Development** para asegurar que cada funcionalidad responda a una necesidad real del negocio.

### Estabilización y Fixes Recientes
- **Hero Tag Consistency:** Se eliminaron errores de colisión en animaciones entre páginas del dashboard.
- **Dependency Injection (DI):** Refactorización para inyectar `AuthService` a través de providers, permitiendo mockear la autenticación en tests.
- **Test HttpOverrides:** Solución para errores 400 en `NetworkImage` durante pruebas de widgets.
- **Membership Logic:** Implementación de un flujo de redirección automática hacia `MembershipExpiredPage` cuando se detecta una suscripción inactiva.

## 🛠️ Cómo ejecutar el proyecto

1. **Instalar Dependencias:**
   ```bash
   flutter pub get
   ```
2. **Generar archivos para Tests (BDD):**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```
3. **Ejecutar Pruebas:**
   ```bash
   flutter test
   ```
4. **Lanzar Aplicación:**
   ```bash
   flutter run
   ```

## 🔑 Reglas de Negocio Implementadas
- Un usuario no puede pasar del login si su `membresia_activa` es `false`.
- Los entrenadores solo pueden ver a los alumnos que han "reclamado" o asignado a su perfil.
- Las clases tienen un límite de cupos que se descuenta automáticamente al inscribirse un alumno.

---
**Proyecto desarrollado para la asignatura de Testing & Quality Assurance - UNIFRANZ 2024**
**Repositorio Oficial:** [https://github.com/alanhtml/APK-BODDY-XTREAM-GIMNACIO](https://github.com/alanhtml/APK-BODDY-XTREAM-GIMNACIO.git)
