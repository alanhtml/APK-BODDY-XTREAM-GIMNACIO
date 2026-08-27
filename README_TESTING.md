# 🧪 Guía de Testing BDD - BodyXtream

Este proyecto utiliza **BDD (Behavior Driven Development)** para asegurar que las reglas de negocio (como el acceso de entrenadores y la validación de membresías) funcionen correctamente.

## 🚀 Metodología: BDD con Gherkin

Escribimos las pruebas en lenguaje natural dentro de archivos `.feature`. Esto permite que cualquier persona entienda qué estamos testeando.

### Ubicación de las Pruebas
- **Características:** `test/features/*.feature`
- **Definición de Pasos:** `test/features/step/*.dart` (Generados automáticamente)

## 🛠️ Cómo ejecutar los tests

### 1. Generar código de pruebas
Cada vez que agregues o modifiques un archivo `.feature`, debes ejecutar:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 2. Correr los tests
Para ejecutar todas las pruebas:
```bash
flutter test
```

## 📝 Escenarios implementados

Actualmente contamos con el flujo de **Autenticación y Roles**:

1. **Login Entrenador (Dante):** Verifica que un staff con clave temporal pueda entrar y ver su dashboard específico.
2. **Login Cliente (Vencido):** Verifica que el sistema bloquee a usuarios con `membresia_activa: false` y muestre el mensaje correcto.

## 🧩 Estructura de un Test BDD

1. **Given (Dado):** Prepara el estado inicial (ej: "El usuario Dante existe en la base de datos").
2. **When (Cuando):** La acción que realiza el usuario (ej: "Presiona el botón ENTRAR").
3. **Then (Entonces):** El resultado esperado (ej: "Ve el dashboard de entrenador").

## 🛠️ Mocks y Firebase
Para los tests, no usamos la base de datos real. Utilizamos:
- `fake_cloud_firestore`: Una base de datos en memoria.
- `firebase_auth_mocks`: Para simular inicios de sesión sin internet.

---
**Desarrollado para el proyecto BodyXtream - Testing & Quality Assurance**
