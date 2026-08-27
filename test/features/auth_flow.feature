Feature: Flujo de Autenticacion y Roles
  Como usuario del sistema BodyXtream
  Quiero iniciar sesion con mi cuenta
  Para acceder a las funciones segun mi rol (Cliente o Staff)

  Scenario: Login exitoso como Entrenador (Dante)
    Given la aplicacion esta iniciada
    And existe un entrenador con usuario "dante123" y clave "pass123"
    When ingreso "dante123" en el campo de usuario
    And ingreso "pass123" en el campo de contraseña
    And presiono el boton "ENTRAR"
    Then deberia ver el dashboard de entrenador con el titulo "TRAINER COMMAND"

  Scenario: Login fallido de Cliente con membresia vencida
    Given la aplicacion esta iniciada
    And existe un cliente con usuario "juanito" y membresia vencida
    When ingreso "juanito" en el campo de usuario
    And ingreso "pass123" en el campo de contraseña
    And presiono el boton "ENTRAR"
    Then deberia ver un mensaje de error que diga "Tu membresía no está activa"
