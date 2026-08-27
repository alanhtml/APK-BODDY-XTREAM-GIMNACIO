Feature: Completitud del Perfil Fisico
  Como nuevo cliente de BodyXtream
  Quiero completar mi perfil fisico (peso, altura, objetivo)
  Para que mi entrenador pueda asignarme rutinas adecuadas

  Scenario: Cliente completa perfil fisico por primera vez
    Given la aplicacion esta iniciada y el cliente "juanito" esta logueado
    And el cliente no tiene el perfil fisico completo
    When navego a la pantalla de "Mi Perfil"
    And ingreso "75" en el campo "Peso"
    And ingreso "175" en el campo "Altura"
    And ingreso "Ninguna" en el campo "Lesiones"
    And selecciono "Ganar Masa Muscular" en el objetivo
    And presiono el boton "GUARDAR PERFIL"
    Then deberia ver un mensaje de exito "Perfil actualizado"
    And mi estado de perfil deberia cambiar a completo
