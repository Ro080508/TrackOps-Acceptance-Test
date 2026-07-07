# ============================================================
# EPIC: EP03 - Gestión de Órdenes de Trabajo y Reparaciones
# Proyecto: TrackOps - AutoSync
# US relacionadas: US07, US08, US10, US26, US27, US34
# ============================================================

Característica: Gestión de Órdenes de Trabajo y Reparaciones
  Como parte del sistema TrackOps
  Quiero gestionar las órdenes de trabajo del taller
  Para registrar, actualizar y hacer seguimiento de los servicios solicitados


# ============================================================
# US07 - Crear orden de trabajo
# ============================================================

Antecedentes:
  Dado el administrador ha iniciado sesión en TrackOps
  Y existe un cliente registrado con nombre "Carlos Ríos" y DNI "45231876"
  Y existe un vehículo registrado con placa "ABC-123" asociado al cliente


Escenario: Crear orden de trabajo exitosamente
  Dado el administrador accede al módulo de órdenes de trabajo
  Cuando ingresa los datos de la nueva orden con los siguientes campos:
    | campo        | valor            |
    | cliente      | Carlos Ríos      |
    | vehículo     | ABC-123          |
    | servicio     | Cambio de aceite |
    | técnico      | Juan Pérez       |
    | fecha_inicio | 2026-07-01       |
  Y confirma la creación de la orden
  Entonces el sistema debe almacenar la orden con estado "Pendiente"
  Y debe mostrar el mensaje "Orden de trabajo creada exitosamente"
  Y debe asignar un código único a la orden


Escenario: Crear orden sin seleccionar vehículo
  Dado el administrador accede al módulo de órdenes de trabajo
  Cuando intenta crear una orden sin seleccionar un vehículo
  Entonces el sistema debe mostrar el mensaje "Debe seleccionar un vehículo para continuar"
  Y no debe almacenar ninguna orden


Esquema del escenario: Crear órdenes con distintos tipos de servicio
  Dado el administrador accede al módulo de órdenes de trabajo
  Cuando crea una orden para el vehículo "<placa>" con el servicio "<servicio>"
  Entonces el sistema debe registrar la orden con tipo de servicio "<servicio>"
  Y el estado inicial debe ser "<estado>"

  Ejemplos:
    | placa   | servicio                  | estado    |
    | ABC-123 | Cambio de aceite          | Pendiente |
    | XYZ-456 | Revisión de frenos        | Pendiente |
    | LMN-789 | Reparación de transmisión | Pendiente |
    | QRS-321 | Diagnóstico eléctrico     | Pendiente |


# ============================================================
# US08 - Actualizar estado de orden
# ============================================================

Escenario: Técnico actualiza el estado de una orden activa
  Dado existe una orden de trabajo con código "ODT-001" en estado "Pendiente"
  Y el técnico "Juan Pérez" está asignado a la orden
  Cuando el técnico cambia el estado a "En proceso"
  Entonces el sistema debe registrar el cambio de estado
  Y debe mostrar la fecha y hora de la actualización
  Y debe notificar al cliente del cambio


Esquema del escenario: Actualizar orden a diferentes estados válidos
  Dado existe una orden con código "<codigo>" en estado "<estado_actual>"
  Cuando el técnico cambia el estado a "<nuevo_estado>"
  Entonces el sistema debe guardar el nuevo estado "<nuevo_estado>"
  Y debe registrar quién realizó el cambio

  Ejemplos:
    | codigo  | estado_actual | nuevo_estado |
    | ODT-001 | Pendiente     | En proceso   |
    | ODT-002 | En proceso    | Completado   |
    | ODT-003 | Pendiente     | Cancelado    |
    | ODT-004 | En proceso    | En espera    |


Escenario: Intentar revertir estado de orden completada
  Dado existe una orden con código "ODT-001" en estado "Completado"
  Cuando el administrador intenta cambiar el estado a "Pendiente"
  Entonces el sistema debe mostrar el mensaje "No se puede revertir el estado de una orden completada"
  Y el estado debe permanecer como "Completado"


# ============================================================
# US10 - Consultar estado de reparación
# ============================================================

Escenario: Cliente consulta el estado de su reparación
  Dado el cliente "Carlos Ríos" ha iniciado sesión
  Y su vehículo con placa "ABC-123" tiene una reparación en la orden "ODT-001"
  Cuando el cliente accede a la sección "Estado de mi reparación"
  Entonces el sistema debe mostrar:
    | campo    | valor            |
    | orden    | ODT-001          |
    | servicio | Cambio de aceite |
    | estado   | En proceso       |
    | progreso | 50%              |
    | técnico  | Juan Pérez       |


Escenario: Cliente consulta estado sin reparaciones activas
  Dado el cliente "María López" ha iniciado sesión
  Y no tiene reparaciones registradas en el sistema
  Cuando accede a la sección "Estado de mi reparación"
  Entonces el sistema debe mostrar el mensaje "No tienes reparaciones activas en este momento"


Esquema del escenario: Clientes consultan distintos estados de reparación
  Dado el cliente "<cliente>" tiene una reparación con estado "<estado>"
  Cuando consulta el estado de su vehículo "<placa>"
  Entonces el sistema debe mostrar el estado "<estado>" correctamente

  Ejemplos:
    | cliente     | placa   | estado     |
    | Carlos Ríos | ABC-123 | En proceso |
    | María López | XYZ-456 | Pendiente  |
    | Pedro Soto  | LMN-789 | Completado |
    | Ana Flores  | QRS-321 | En espera  |


# ============================================================
# US26 - Consultar estado del vehículo
# ============================================================

Escenario: Cliente consulta el estado de su vehículo
  Dado el cliente "Carlos Ríos" ha iniciado sesión
  Y existe una reparación en proceso para el vehículo "ABC-123"
  Cuando el cliente accede a la sección "Mi vehículo"
  Entonces el sistema debe mostrar el estado actual de la reparación
  Y debe mostrar el porcentaje de avance


# ============================================================
# US27 - Consultar historial de servicios
# ============================================================

Escenario: Cliente consulta historial de servicios de su vehículo
  Dado el cliente "Carlos Ríos" ha iniciado sesión
  Y el vehículo "ABC-123" tiene 3 servicios registrados
  Cuando el cliente accede al historial de servicios
  Entonces el sistema debe mostrar los 3 servicios con fecha, tipo y estado


Escenario: Cliente consulta historial sin servicios previos
  Dado el cliente "Ana Flores" ha iniciado sesión
  Y el vehículo "QRS-321" no tiene servicios registrados
  Cuando accede al historial de servicios
  Entonces el sistema debe mostrar el mensaje "No hay servicios registrados para este vehículo"


# ============================================================
# US34 - Consultar historial de reparaciones
# ============================================================

Escenario: Técnico consulta historial de reparaciones de un vehículo
  Dado el técnico "Juan Pérez" ha iniciado sesión
  Y el vehículo "ABC-123" tiene reparaciones registradas
  Cuando el técnico busca el historial del vehículo "ABC-123"
  Entonces el sistema debe mostrar todas las reparaciones anteriores con sus detalles


Esquema del escenario: Técnico consulta historial de diferentes vehículos
  Dado el técnico "Juan Pérez" ha iniciado sesión
  Cuando consulta el historial de reparaciones del vehículo "<placa>"
  Entonces el sistema debe mostrar "<cantidad>" reparaciones registradas

  Ejemplos:
    | placa   | cantidad |
    | ABC-123 | 3        |
    | XYZ-456 | 1        |
    | LMN-789 | 5        |
    | QRS-321 | 0        |