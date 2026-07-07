# ============================================================
# EPIC: EP05 - Gestión de Presupuestos, Pagos e Indicadores
# Proyecto: TrackOps - AutoSync
# US relacionadas: US09, US13, US14, US18, US19, US20, US48
# ============================================================

Característica: Gestión de Presupuestos, Pagos e Indicadores Financieros
  Como parte del sistema TrackOps
  Quiero gestionar presupuestos, pagos e indicadores del taller
  Para controlar el desempeño financiero y brindar transparencia al cliente


# ============================================================
# US09 - Registrar avance de reparación
# ============================================================

Antecedentes:
  Dado el administrador ha iniciado sesión en TrackOps
  Y existe una orden de trabajo con código "ODT-001" registrada en el sistema


Escenario: Técnico registra un avance de reparación
  Dado existe una reparación en proceso para la orden "ODT-001"
  Y el técnico "Juan Pérez" está asignado
  Cuando el técnico registra el siguiente avance:
    | campo       | valor                         |
    | descripcion | Se cambió el filtro de aceite |
    | porcentaje  | 50                            |
    | fecha       | 2026-07-01                    |
  Entonces el sistema debe almacenar el avance registrado
  Y debe actualizar el porcentaje de progreso de la orden a "50%"


Esquema del escenario: Registrar avances con distintos porcentajes
  Dado existe una reparación activa en la orden "<orden>"
  Cuando el técnico registra un avance con porcentaje "<porcentaje>"
  Entonces el sistema debe actualizar el progreso a "<porcentaje>%"

  Ejemplos:
    | orden   | porcentaje |
    | ODT-001 | 25         |
    | ODT-002 | 50         |
    | ODT-003 | 75         |
    | ODT-004 | 100        |


Escenario: Técnico intenta registrar avance en orden cancelada
  Dado existe una orden "ODT-005" con estado "Cancelado"
  Cuando el técnico intenta registrar un avance
  Entonces el sistema debe mostrar el mensaje "No se puede registrar avance en una orden cancelada"


# ============================================================
# US13 - Generar presupuesto
# ============================================================

Escenario: Administrador genera un presupuesto exitosamente
  Dado el administrador accede a la orden "ODT-001"
  Cuando ingresa los costos del servicio con los siguientes datos:
    | concepto            | cantidad | precio_unitario |
    | Mano de obra        | 2        | 80.00           |
    | Filtro de aceite    | 1        | 35.00           |
    | Aceite sintético 4L | 1        | 120.00          |
  Y confirma la generación del presupuesto
  Entonces el sistema debe calcular el total en S/. 315.00
  Y debe generar el presupuesto con estado "Pendiente de aprobación"
  Y debe notificar al cliente que tiene un presupuesto disponible


Escenario: Intentar generar presupuesto sin conceptos
  Dado el administrador accede a la orden "ODT-001"
  Cuando intenta generar un presupuesto sin ingresar ningún concepto
  Entonces el sistema debe mostrar el mensaje "Debe ingresar al menos un concepto para generar el presupuesto"


Esquema del escenario: Generar presupuestos con distintos montos
  Dado existe una orden "<orden>" con servicio "<servicio>"
  Cuando el administrador genera un presupuesto con monto total de S/. "<monto>"
  Entonces el sistema debe registrar el presupuesto con total S/. "<monto>"
  Y el estado del presupuesto debe ser "Pendiente de aprobación"

  Ejemplos:
    | orden   | servicio                  | monto  |
    | ODT-001 | Cambio de aceite          | 315.00 |
    | ODT-002 | Revisión de frenos        | 480.00 |
    | ODT-003 | Reparación de transmisión | 950.00 |
    | ODT-004 | Diagnóstico eléctrico     | 200.00 |


# ============================================================
# US14 - Aprobar presupuesto
# ============================================================

Escenario: Cliente aprueba un presupuesto exitosamente
  Dado el cliente "Carlos Ríos" ha iniciado sesión
  Y existe un presupuesto generado para su vehículo "ABC-123" con total S/. 315.00
  Cuando el cliente revisa el presupuesto y selecciona "Aprobar"
  Entonces el sistema debe registrar la aprobación
  Y debe cambiar el estado a "Aprobado"
  Y debe notificar al taller que puede iniciar la reparación


Escenario: Cliente rechaza un presupuesto con motivo
  Dado el cliente "Carlos Ríos" ha iniciado sesión
  Y existe un presupuesto con total S/. 950.00 para su vehículo
  Cuando el cliente selecciona "Rechazar" e ingresa el motivo "Monto elevado"
  Entonces el sistema debe registrar el rechazo con el motivo indicado
  Y debe cambiar el estado a "Rechazado"
  Y debe notificar al taller del rechazo


Esquema del escenario: Clientes aprueban o rechazan presupuestos
  Dado el cliente "<cliente>" tiene un presupuesto de S/. "<monto>" para su vehículo "<placa>"
  Cuando el cliente selecciona "<decision>"
  Entonces el sistema debe cambiar el estado del presupuesto a "<estado_resultado>"

  Ejemplos:
    | cliente     | monto  | placa   | decision | estado_resultado |
    | Carlos Ríos | 315.00 | ABC-123 | Aprobar  | Aprobado         |
    | María López | 480.00 | XYZ-456 | Aprobar  | Aprobado         |
    | Pedro Soto  | 950.00 | LMN-789 | Rechazar | Rechazado        |
    | Ana Flores  | 200.00 | QRS-321 | Aprobar  | Aprobado         |


# ============================================================
# US19 - Registrar pago
# ============================================================

Escenario: Administrador registra un pago exitosamente
  Dado existe una orden "ODT-001" con estado "Completado" y presupuesto aprobado de S/. 315.00
  Cuando el administrador registra el pago con los siguientes datos:
    | campo       | valor      |
    | monto       | 315.00     |
    | metodo_pago | Tarjeta    |
    | fecha_pago  | 2026-07-02 |
    | referencia  | TXN-98765  |
  Entonces el sistema debe almacenar el pago correctamente
  Y debe cambiar el estado de la orden a "Pagado"
  Y debe habilitar la emisión de factura


Esquema del escenario: Registrar pagos con diferentes métodos
  Dado existe una orden "<orden>" pendiente de pago con monto S/. "<monto>"
  Cuando el administrador registra el pago con método "<metodo>"
  Entonces el sistema debe guardar el pago con método "<metodo>"
  Y el estado de la orden debe actualizarse a "Pagado"

  Ejemplos:
    | orden   | monto  | metodo        |
    | ODT-001 | 315.00 | Efectivo      |
    | ODT-002 | 480.00 | Tarjeta       |
    | ODT-003 | 950.00 | Transferencia |
    | ODT-004 | 200.00 | Yape          |


Escenario: Registrar pago con monto cero
  Dado existe una orden "ODT-001" con total S/. 315.00
  Cuando el administrador intenta registrar un pago de S/. 0.00
  Entonces el sistema debe mostrar el mensaje "El monto del pago debe ser mayor a cero"
  Y no debe registrarse el pago


# ============================================================
# US20 - Emitir factura
# ============================================================

Escenario: Sistema emite factura tras pago registrado
  Dado la orden "ODT-001" tiene un pago registrado de S/. 315.00
  Y el cliente "Carlos Ríos" tiene su DNI registrado
  Cuando el administrador solicita la emisión de la factura
  Entonces el sistema debe generar la factura con los siguientes datos:
    | campo    | valor            |
    | cliente  | Carlos Ríos      |
    | monto    | 315.00           |
    | servicio | Cambio de aceite |
    | estado   | Emitida          |
  Y debe enviar la factura al correo del cliente


Escenario: Intentar emitir factura sin pago registrado
  Dado existe una orden "ODT-002" sin pago registrado
  Cuando el administrador intenta emitir la factura
  Entonces el sistema debe mostrar el mensaje "No se puede emitir factura sin un pago registrado"


Esquema del escenario: Emitir facturas para distintos clientes
  Dado la orden "<orden>" tiene pago registrado de S/. "<monto>"
  Cuando se solicita la emisión de factura para el cliente "<cliente>"
  Entonces el sistema debe generar la factura por S/. "<monto>" para "<cliente>"
  Y el estado de la factura debe ser "Emitida"

  Ejemplos:
    | orden   | monto  | cliente     |
    | ODT-001 | 315.00 | Carlos Ríos |
    | ODT-002 | 480.00 | María López |
    | ODT-003 | 950.00 | Pedro Soto  |
    | ODT-004 | 200.00 | Ana Flores  |


# ============================================================
# US18 - Generar reporte de ingresos
# ============================================================

Escenario: Administrador genera reporte de ingresos por período
  Dado existen pagos registrados en el sistema entre "2026-06-01" y "2026-06-30"
  Cuando el administrador selecciona el período "Junio 2026" y solicita el reporte
  Entonces el sistema debe mostrar el total de ingresos del período
  Y debe desglosar los ingresos por tipo de servicio


Esquema del escenario: Generar reportes de ingresos por diferentes períodos
  Dado existen pagos registrados en el período "<periodo>"
  Cuando el administrador solicita el reporte de ingresos para "<periodo>"
  Entonces el sistema debe mostrar el total de S/. "<total>" para ese período

  Ejemplos:
    | periodo       | total   |
    | Abril 2026    | 4500.00 |
    | Mayo 2026     | 6200.00 |
    | Junio 2026    | 3800.00 |
    | Julio 2026    | 1200.00 |


# ============================================================
# US48 - Visualizar indicadores
# ============================================================

Escenario: Administrador visualiza indicadores del taller
  Dado existen datos registrados en el sistema
  Cuando el administrador accede al panel principal de indicadores
  Entonces el sistema debe mostrar:
    | indicador                   | tipo   |
    | Órdenes completadas         | Número |
    | Ingresos del mes            | Monto  |
    | Técnico con más trabajos    | Nombre |
    | Tiempo promedio de servicio | Días   |


Escenario: Panel de indicadores sin datos registrados
  Dado no existen datos registrados en el sistema aún
  Cuando el administrador accede al panel de indicadores
  Entonces el sistema debe mostrar el mensaje "No hay datos suficientes para mostrar indicadores"