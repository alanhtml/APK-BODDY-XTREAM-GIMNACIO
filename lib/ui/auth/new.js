rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Función para verificar si es el Admin Maestro
    function isMasterAdmin() {
      return request.auth != null && request.auth.token.email == 'alanquispe586@gmail.com';
    }

    match /usuarios/{userId} {
      // 1. Permitir lectura/escritura total al Admin
      // 2. Permitir que un usuario logueado lea/escriba su PROPIO perfil
      allow read, write: if isMasterAdmin() || (request.auth != null && request.auth.uid == userId);
      
      // 3. ¡ESTA ES LA CLAVE! 
      // Permitir que la App busque (query) un usuario por email o nombre de usuario
      // incluso antes de loguearse, pero limitando a consultas de 1 solo documento.
      allow list: if isMasterAdmin() || (request.query.limit <= 1);
    }
    
    // Reglas para otras colecciones (Membresías, Historial, etc.)
    match /{multiPath=**} {
      // Solo el admin o usuarios autenticados pueden ver el resto de la base de datos
      allow read, write: if isMasterAdmin() || request.auth != null;
    }
  }
}