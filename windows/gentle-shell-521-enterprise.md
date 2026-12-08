# Gentle Shell 5.2.1 y Desktop 0.1.35 — Windows Enterprise

Estado observado: 2026-12-08. Instalación de usuario validada en el equipo de referencia; recuperación automatizada aún no probada en Windows nuevo. Requiere autorización de TI. No desactivar ni eludir controles corporativos.

## Arquitectura y versiones

- Node.js 24.23.0, npm 11.21.3; instalación existente bajo `~/apps/node-v24.23.0-win-x64`.
- `gentle-pi@5.2.1` instalado localmente en `~/apps/gentle-shell-5.2.1`, con Pi 1.8.0 (coding-agent, ai y tui). La instalación global 5.1.0 / Pi 1.7.0 se conserva para recuperación.
- Desktop 0.1.35 portátil en `~/apps/gentle-shell-gpui/0.1.35`; ZIP Windows verificado con SHA256 `52218b44421a10c6a3291ab560b2fdad5bc12d72d6f1a6dc286224855591eade`. Los ejecutables Desktop y server no estaban firmados; el server sufrió un bloqueo ASR previo. Una ejecución posterior funcionó, sin que ello constituya autorización de seguridad general.
- Lanzadores `~/apps/bin/gentle-shell.cmd` y `gentle-desktop.cmd`; el primero debe preceder a los shims npm antiguos en PATH.
- Home compartido entre ambas versiones: `~/.gentle-shell/agent`; configuración y sesiones no están aisladas por versión.
- Engram 3.6.0, servidor local 127.0.0.1:7437; extensión gentle-engram 0.4.2 y Claude Bridge 0.12.0 conservadas (sin actualización masiva). Verificar `/compatibility` y autorización de reutilización antes de emplear URL/BIN explícitos; no usar un servidor incompatible.

## Instalación manual observada

Con Node y npm autorizados y disponibles, cerrar CLI y Desktop, comprobar procesos residuales y respaldar home, configuración Desktop y lanzadores en una ubicación privada autorizada. Verificar que las variables de ruta no estén vacías antes de copiar. Robocopy con `/E /R:1 /W:1 /XF *.tmp /XJ` terminó con código 3, cero fallos; el respaldo no es espejo exacto. Se verificaron hashes de auth.json y lanzador. No publicar respaldos.

```powershell
$newGS = Join-Path $HOME 'apps\gentle-shell-5.2.1'
npm.cmd install --prefix "$newGS" --ignore-scripts --save-exact gentle-pi@5.2.1
npm.cmd ls --prefix "$newGS" @earendil-works/pi-coding-agent @earendil-works/pi-ai @earendil-works/pi-tui --all
& "$HOME\apps\node-v24.23.0-win-x64\node.exe" "$newGS\node_modules\gentle-pi\bin\gentle-shell.mjs" --isolated --version
```

Se instalaron 185 paquetes y Pi 1.8.0. npm publicó integridad `sha512-t6cSWs4OwWJcdtQmY0oXvE/RrwPPLSUinis80Wl+2pUSHbeTbNQHR9ca0hNneFFEqaiEOU8KMVzFIRrXl+3+kg==`. El comando original permite resolver peers según el registro; verificar versiones y conservar package-lock.json local para reproducibilidad. La propuesta de script fija también los peers Pi 1.8.0; esa variante aún no se ha ejecutado.

Desktop: obtener ZIP oficial autorizado de la [release v0.1.35](https://github.com/Gentleman-Programming/gentle-shell-gpui/releases/tag/v0.1.35), comprobar SHA256 antes de extraer, y verificar ambos ejecutables. No ejecutar un binario bloqueado; consultar TI.

## NaN y resolución del lanzador

En 5.1.0 el helper gráfico no podía registrar NaN. La [corrección #3534](https://github.com/Gentleman-Programming/gentle-shell/pull/3534) publica `runtime/provider-configs.mjs`, presente en 5.2.1. El helper de Desktop 0.1.35 interpreta rutas absolutas o ciertos formatos relativos de shims; no expande `%USERPROFILE%` en la ruta del script `.mjs`. Por ello se generan rutas absolutas en el lanzador CLI al instalarlo. Véanse [launch.rs](https://github.com/Gentleman-Programming/gentle-shell-gpui/blob/v0.1.35/crates/pi-rpc/src/launch.rs) y [home.rs](https://github.com/Gentleman-Programming/gentle-shell-gpui/blob/v0.1.35/crates/pi-rpc/src/home.rs).

La autenticación NaN realizada mediante `/login nan` en CLI se reconoció en Desktop sin volver a ingresar la API key. Providers mostró Anthropic, NaN y OpenAI Codex como signed in. No confundir estado de autenticación con prueba de todos los modelos.

## Evidencia funcional

- CLI 5.2.1 / Pi 1.8.0 y lanzador anterior 5.1.0 / Pi 1.7.0 confirmados mediante --version. Después del cambio, `gentle-shell --version` devuelve 5.2.1.
- Engram: puerto 7437 disponible y diagnóstico 10/10 con proyecto explícito de prueba; desde el home personal el diagnóstico inicial encontró varios repositorios, caller binding quedó desconocido.
- DeepSeek V4 Flash: respuesta de prueba correcta en CLI (low) y Desktop (low). Delegación CLI completada con NaN medium, modelSource binding; modelo confirmado por registros de sesión hijo según reporte del agente.
- Usuario confirmó cuatro pruebas adicionales de Desktop: GLM 5.3 Flash, activación perfil nan y delegación, diagnóstico Engram y persistencia de memoria. Registros individuales de esas cuatro pruebas no revisados; no inferir cobertura total ni benchmark de costes.
- Perfiles Claude, OpenIA y nan conservados. Perfil híbrido todavía pendiente.

## Límites y recuperación

Gentle AI nativo requerido 5.2.0 no aprovisionado (`never-provisioned`, `package-local-binary-missing`); el componente 5.1.0 sufrió bloqueo ASR durante validación. No instalar, volver a compilar ni ejecutar componentes bloqueados sin resolución de TI. La instalación JS sin scripts automáticos es el alcance parcial autorizado, no una reparación del componente nativo. No ejecutar actualizaciones masivas de extensiones ni setup automático. El bootstrap vigente apunta a 5.2.1; los instaladores anteriores se conservan como historicos.

Para revertir el ejecutable predeterminado, cerrar ambas interfaces y restaurar el lanzador 5.1.0 del respaldo privado. Verificar versión. Esto no revierte el home compartido; restaurar configuración únicamente tras revisar cambios y respaldar el estado actual. La base de datos Engram requiere respaldo independiente aprobado por TI. No subir auth.json, sesiones, memorias, tokens, rutas corporativas ni archivos de trabajo. Los respaldos deben almacenarse exclusivamente en ubicaciones privadas autorizadas, con permisos de acceso restringidos.

La propuesta `setup-gentle-shell-521.ps1` solo prepara la parte JS y genera lanzadores si no existen o ya coinciden; no instala Desktop, Node ni Engram, no cambia PATH ni reemplaza lanzadores existentes. Sintaxis PowerShell y preview del instalador y bootstrap validados el 2026-12-08 sin errores ni cambios; `-Apply` no validado en Windows. Instalación desde cero pendiente.
