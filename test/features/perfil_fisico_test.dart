// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/la_aplicacion_esta_iniciada_y_el_cliente_juanito_esta_logueado.dart';
import './step/el_cliente_no_tiene_el_perfil_fisico_completo.dart';
import './step/navego_a_la_pantalla_de_mi_perfil.dart';
import './step/ingreso75_en_el_campo_peso.dart';
import './step/ingreso175_en_el_campo_altura.dart';
import './step/ingreso_ninguna_en_el_campo_lesiones.dart';
import './step/selecciono_ganar_masa_muscular_en_el_objetivo.dart';
import './step/presiono_el_boton_guardar_perfil.dart';
import './step/deberia_ver_un_mensaje_de_exito_perfil_actualizado.dart';
import './step/mi_estado_de_perfil_deberia_cambiar_a_completo.dart';

void main() {
  group('''Completitud del Perfil Fisico''', () {
    testWidgets('''Cliente completa perfil fisico por primera vez''',
        (tester) async {
      await laAplicacionEstaIniciadaYElClienteJuanitoEstaLogueado(tester);
      await elClienteNoTieneElPerfilFisicoCompleto(tester);
      await navegoALaPantallaDeMiPerfil(tester);
      await ingreso75EnElCampoPeso(tester);
      await ingreso175EnElCampoAltura(tester);
      await ingresoNingunaEnElCampoLesiones(tester);
      await seleccionoGanarMasaMuscularEnElObjetivo(tester);
      await presionoElBotonGuardarPerfil(tester);
      await deberiaVerUnMensajeDeExitoPerfilActualizado(tester);
      await miEstadoDePerfilDeberiaCambiarACompleto(tester);
    });
  });
}
