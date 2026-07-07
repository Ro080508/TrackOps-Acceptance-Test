# ============================================================
# EPIC: EP09 - Administración de Usuarios, Roles y Seguridad
# Proyecto: TrackOps - AutoSync
# US relacionadas: US44, US45, US46, US47, US50
# ============================================================

Característica: Administración de Usuarios, Roles y Seguridad del Sistema
  Como sistema TrackOps
  Quiero garantizar el acceso seguro y controlado
  Para proteger la información del taller y sus usuarios


# ============================================================
# US44 - Iniciar sesión
# ============================================================

Escenario: Usuario inicia sesión con credenciales válidas
  Dado el usuario "admin@trackops.pe" tiene una cuenta registrada
  Cuando ingresa su correo "admin@trackops.pe" y contraseña "Admin123*"
  Entonces el sistema debe permitir el acceso
  Y debe redirigir al panel principal según su rol
  Y debe registrar la sesión con fecha y hora de ingreso


Escenario: Usuario intenta iniciar sesión con contraseña incorrecta
  Dado el usuario "tecnico@trackops.pe" tiene una cuenta registrada
  Cuando ingresa su contraseña incorrecta "wrongpass"
  Entonces el sistema debe mostrar el mensaje "Credenciales incorrectas"
  Y no debe permitir el acceso
  Y debe registrar el intento fallido


Escenario: Sistema bloquea cuenta tras múltiples intentos fallidos
  Dado el usuario "admin@trackops.pe" tiene una cuenta activa
  Cuando ingresa credenciales incorrectas 5 veces consecutivas
  Entonces el sistema debe bloquear temporalmente la cuenta por 15 minutos
  Y debe mostrar el mensaje "Cuenta bloqueada temporalmente. Intente en 15 minutos"


Esquema del escenario: Inicio de sesión con diferentes roles
  Dado existe un usuario "<usuario>" con rol "<rol>"
  Cuando inicia sesión correctamente con su contraseña "<password>"
  Entonces el sistema debe redirigir al panel de "<panel>"
  Y debe mostrar solo las funciones correspondientes al rol "<rol>"

  Ejemplos:
    | usuario               | rol           | password  | panel          |
    | admin@trackops.pe     | Administrador | Admin123* | Panel Admin    |
    | tecnico@trackops.pe   | Técnico       | Tech456*  | Panel Técnico  |
    | cliente@trackops.pe   | Cliente       | Cli789*   | Portal Cliente |
    | compras@trackops.pe   | Encargado     | Comp321*  | Panel Compras  |


Escenario: Sesión expira por inactividad de 30 minutos
  Dado el usuario "admin@trackops.pe" ha iniciado sesión
  Y no ha realizado ninguna acción en los últimos 30 minutos
  Cuando intenta realizar una acción en el sistema
  Entonces el sistema debe cerrar la sesión automáticamente
  Y debe mostrar el mensaje "Tu sesión ha expirado. Por favor, inicia sesión nuevamente"


# ============================================================
# US45 - Recuperar contraseña
# ============================================================

Escenario: Usuario recupera su contraseña exitosamente
  Dado el usuario "tecnico@trackops.pe" tiene cuenta registrada
  Cuando solicita recuperación de contraseña ingresando su correo
  Entonces el sistema debe enviar un enlace de recuperación al correo registrado
  Y el enlace debe expirar en 30 minutos
  Y debe mostrar el mensaje "Se ha enviado un correo con instrucciones para restablecer tu contraseña"


Escenario: Solicitar recuperación con correo no registrado
  Dado no existe ningún usuario con el correo "noexiste@trackops.pe"
  Cuando se solicita recuperación de contraseña con ese correo
  Entonces el sistema debe mostrar el mensaje "Si el correo existe, recibirás instrucciones en breve"
  Y no debe revelar si el correo está o no registrado


Esquema del escenario: Recuperación de contraseña para diferentes usuarios
  Dado existe el usuario "<usuario>" con correo "<correo>"
  Cuando solicita recuperación de contraseña
  Entonces el sistema debe enviar el correo de recuperación a "<correo>"
  Y el enlace debe ser válido por "<minutos>" minutos

  Ejemplos:
    | usuario       | correo                | minutos |
    | Administrador | admin@trackops.pe     | 30      |
    | Técnico       | tecnico@trackops.pe   | 30      |
    | Cliente       | cliente@trackops.pe   | 30      |
    | Encargado     | compras@trackops.pe   | 30      |


Escenario: Usuario restablece contraseña con enlace válido
  Dado el usuario "admin@trackops.pe" tiene un enlace de recuperación vigente
  Cuando accede al enlace e ingresa la nueva contraseña "NuevoAdmin123*"
  Y confirma la contraseña "NuevoAdmin123*"
  Entonces el sistema debe actualizar la contraseña correctamente
  Y debe mostrar el mensaje "Contraseña actualizada exitosamente"
  Y debe invalidar el enlace de recuperación utilizado


Escenario: Usuario intenta usar enlace de recuperación expirado
  Dado el usuario "tecnico@trackops.pe" tiene un enlace con más de 30 minutos de antigüedad
  Cuando intenta acceder al enlace
  Entonces el sistema debe mostrar el mensaje "El enlace ha expirado. Solicita uno nuevo"


# ============================================================
# US46 - Registrar usuario
# ============================================================

Escenario: Administrador registra un nuevo usuario exitosamente
  Dado el administrador ha iniciado sesión en TrackOps
  Cuando accede al módulo de usuarios y completa el formulario con:
    | campo      | valor               |
    | nombre     | Roberto Díaz        |
    | correo     | roberto@trackops.pe |
    | rol        | Técnico             |
    | contraseña | Tecnico2026*        |
  Y confirma el registro
  Entonces el sistema debe crear la cuenta del nuevo usuario
  Y debe enviar las credenciales al correo "roberto@trackops.pe"
  Y debe mostrar el mensaje "Usuario registrado exitosamente"


Escenario: Registrar usuario con correo ya existente
  Dado ya existe un usuario con correo "tecnico@trackops.pe"
  Cuando el administrador intenta registrar otro usuario con el mismo correo
  Entonces el sistema debe mostrar el mensaje "El correo ya está en uso por otro usuario"
  Y no debe crear la cuenta duplicada


Esquema del escenario: Registrar usuarios con diferentes roles
  Dado el administrador accede al módulo de gestión de usuarios
  Cuando registra un nuevo usuario con nombre "<nombre>", correo "<correo>" y rol "<rol>"
  Entonces el sistema debe crear el usuario con rol "<rol>"
  Y debe enviar credenciales a "<correo>"

  Ejemplos:
    | nombre        | correo            | rol           |
    | Ana Torres    | ana@trackops.pe   | Técnico       |
    | Luis Mendoza  | luis@trackops.pe  | Administrador |
    | Carmen Vega   | carmen@trackops.pe| Cliente       |
    | Jorge Paredes | jorge@trackops.pe | Encargado     |


Escenario: Registrar usuario con campos obligatorios vacíos
  Dado el administrador accede al formulario de registro de usuarios
  Cuando intenta guardar el formulario sin ingresar el correo electrónico
  Entonces el sistema debe mostrar el mensaje "El correo electrónico es obligatorio"
  Y no debe crear la cuenta


# ============================================================
# US47 - Asignar roles
# ============================================================

Escenario: Administrador asigna un nuevo rol a un usuario
  Dado existe el usuario "roberto@trackops.pe" con rol "Técnico"
  Cuando el administrador cambia el rol a "Administrador"
  Entonces el sistema debe guardar el nuevo rol asignado
  Y debe mostrar el mensaje "Rol actualizado correctamente"
  Y el usuario debe acceder al panel de "Administrador" en su próximo inicio de sesión


Escenario: Administrador intenta modificar su propio rol
  Dado el administrador "admin@trackops.pe" está gestionando roles
  Cuando intenta cambiar su propio rol
  Entonces el sistema debe mostrar el mensaje "No puedes modificar tu propio rol"
  Y el rol debe permanecer sin cambios


Esquema del escenario: Asignar diferentes roles a usuarios del sistema
  Dado existe el usuario "<usuario>" con rol actual "<rol_actual>"
  Cuando el administrador cambia el rol a "<nuevo_rol>"
  Entonces el sistema debe guardar el rol "<nuevo_rol>" para el usuario "<usuario>"

  Ejemplos:
    | usuario            | rol_actual    | nuevo_rol     |
    | ana@trackops.pe    | Técnico       | Administrador |
    | luis@trackops.pe   | Administrador | Técnico       |
    | carmen@trackops.pe | Cliente       | Encargado     |
    | jorge@trackops.pe  | Encargado     | Técnico       |


# ============================================================
# US50 - Configurar parámetros del sistema
# ============================================================

Escenario: Administrador configura parámetros del sistema
  Dado el administrador tiene permisos de configuración
  Cuando accede al módulo de configuración y modifica los siguientes parámetros:
    | parámetro             | valor              |
    | nombre_taller         | AutoSync Miraflores|
    | moneda                | PEN                |
    | tiempo_sesion_minutos | 30                 |
    | correo_notificaciones | taller@autosync.pe |
  Y confirma los cambios
  Entonces el sistema debe guardar los cambios realizados
  Y debe mostrar el mensaje "Configuración actualizada correctamente"


Escenario: Usuario sin permisos intenta acceder a configuración
  Dado el técnico "tecnico@trackops.pe" ha iniciado sesión
  Cuando intenta acceder al módulo de configuración del sistema
  Entonces el sistema debe mostrar el mensaje "No tienes permisos para acceder a esta sección"
  Y debe redirigir al panel del técnico


Esquema del escenario: Configurar diferentes parámetros del sistema
  Dado el administrador accede al módulo de configuración
  Cuando modifica el parámetro "<parametro>" con el valor "<valor>"
  Entonces el sistema debe guardar "<valor>" para el parámetro "<parametro>"

  Ejemplos:
    | parametro             | valor               |
    | nombre_taller         | TrackOps Lima Norte |
    | tiempo_sesion_minutos | 60                  |
    | moneda                | PEN                 |
    | correo_notificaciones | admin@taller.pe     |