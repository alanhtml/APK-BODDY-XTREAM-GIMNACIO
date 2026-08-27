// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/la_aplicacion_esta_iniciada.dart';
import './step/existe_un_entrenador_con_usuario_dante123_y_clave_pass123.dart';
import './step/ingreso_dante123_en_el_campo_de_usuario.dart';
import './step/ingreso_pass123_en_el_campo_de_contrasena.dart';
import './step/presiono_el_boton_entrar.dart';
import './step/deberia_ver_el_dashboard_de_entrenador_con_el_titulo_trainer_command.dart';
import './step/existe_un_cliente_con_usuario_juanito_y_membresia_vencida.dart';
import './step/ingreso_juanito_en_el_campo_de_usuario.dart';
import './step/deberia_ver_un_mensaje_de_error_que_diga_tu_membresia_no_esta_activa.dart';

void main() {
  group('''Flujo de Autenticacion y Roles''', () {
    testWidgets('''Login exitoso como Entrenador (Dante)''', (tester) async {
      await laAplicacionEstaIniciada(tester);
      await existeUnEntrenadorConUsuarioDante123YClavePass123(tester);
      await ingresoDante123EnElCampoDeUsuario(tester);
      await ingresoPass123EnElCampoDeContrasena(tester);
      await presionoElBotonEntrar(tester);
      await deberiaVerElDashboardDeEntrenadorConElTituloTrainerCommand(tester);
    });
    testWidgets('''Login fallido de Cliente con membresia vencida''',
        (tester) async {
      await laAplicacionEstaIniciada(tester);
      await existeUnClienteConUsuarioJuanitoYMembresiaVencida(tester);
      await ingresoJuanitoEnElCampoDeUsuario(tester);
      await ingresoPass123EnElCampoDeContrasena(tester);
      await presionoElBotonEntrar(tester);
      await deberiaVerUnMensajeDeErrorQueDigaTuMembresiaNoEstaActiva(tester);
    });
  });
}
