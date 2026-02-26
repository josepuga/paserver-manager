# <img src="doc/paservermanager.png" alt="logo" style="width:80px;"/> PAServer Manager

Gestor gráfico de Linux para la utilidad **PAServer de Embarcadero-Delphi** que permite compilar y ejecutar aplicaciones desde Delphi en Windows a Linux.

- Permite gestionar diferentes versiones de PAServer de forma cómoda con un par de clicks.
- Estas versiones se guardan en **perfiles independientes**.
- Aplicación en **Formato AppImage**, compatiblidad con cualquiera de las distros más populares.

## Instalación

- Descargar el AppImage de [Releases](https://github.com/josepuga/paserver-manager/releases)
- Dependiendo de la distro es posible ejecutarlo haciendole click desde el navegador de archivos. No obstante, el método consola nunca falla.
  - Darle permisos de ejecutable:

```bash
chmod +x PAServer_Manager-x86_64.AppImage
```

- A partir de ahora podemos ejecutar el programa desde consola con:

```bash
./PAServer_Manager-x86_64.AppImage
```

## Configuracion. Parte Linux

- Seleccionar el perfil o versión que corresponda con la versión de Delphi que se use. y pulsar `install version...`

  <img src="doc/paserver-1-select-version.png" alt="" style="width:500px;"/>

- Opcionalmente, podemos seleccionar un directorio destino o dejar el que hay por defecto.
- Pulsamos `install` en unos segundo se instalará PAServer desde los repositorios oficiales de Embarcadero y volveremos a la pantalla principal.

  <img src="doc/paserver-2-install-version.png" alt="" style="width:500px;"/>

  <img src="doc/paserver-3-install-success.png" alt="" style="width:500px;"/>

## Uso. Parte Linux

A partir de ahora, cada vez que lanzemos la aplicación, seleccionamos el perfil, le damos al botón sup. izdo. de `PLAY` y veremos el mensaje `Status: running @ IP_del_equipo`. `STOP` (cuadrado) para detenerlo.

- Podemos seleccionar un Puerto de escucha y una constraseña.

<img src="doc/paserver-4-running.png" alt="" style="width:500px;"/>

## Configuración. Parte Windows

Se asume que Delphi ya está configurado para tener un **target platform** de Linux. Esa parte queda fuera de esta miniguía.

- En nuestro proyecto, tenemos que seleccionar arriba `Linux 64-bit`.
- Ejecutamos el proyecto (da igual con o sin debug).

  <img src="doc/delphi-design.png" alt="" style="width:500px;"/>

- La primera vez nos saldrá un asistente para crear un perfil de conexión con la máquina Linux. Le damos un nombre.

    <img src="doc/delphi-create-profile-1.png" alt="" style="width:500px;"/>

- Otra ventana nos preguntará la IP del Linux que ejecuta PAServer. Es la IP que aparece en `PAServer Manager` en status `Running @ ...`.
- Si no modificateis el puerto, dejad el valor por defecto. Lo mismo para la contraseña
- Asegurarse que `PAServer Manager` esté ejecutándose y pulsar `Test Connection` para comprobar que se comuniquen.

    <img src="doc/delphi-create-profile-2.png" alt="" style="width:500px;"/>

La primera vez el proceso de descarga tomará mucho tiempo. Pulsa `Yest to All` si te sale una ventana de confirmación diciendo que sobreescribe algún fichero.

## Uso. Parte Windows.

Ya no hay que hacer nada más, mientras tegamos seleccionado la target platform de Linux, el proceso de ejecutar/depurar será automático.

Aquí tienes un ejemplo del programa ejecutándose en Ubuntu.
<img src="doc/ubuntu-show-form*.png" alt="" style="width:500px;"/>

## Errores y limitaciones

- Las versiones de Delphi 10.x y algunas 11.x no están disponibles: Esto es debido a que estas versionen usan un sistema diferente para descargar el PAServer y me suponía modificar bastante código.
- No ha sido probado intensamente. Las pruebas que he realizado yo han salido correctas, pero no puedo garantizar un buen resultado para otros proyectos y otras versiones de Delphi.
