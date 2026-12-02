# Gentle Shell 5.1.0 — Windows Enterprise
Estado observado 2026-12-01. Instalación local validada; recuperación automatizada pendiente de pruebas.
## Arquitectura
- Node.js 24.23.0, npm 11.21.3 y Corepack 0.36.0 de usuario; gentle-pi@5.1.0 global, Pi integrado 1.7.0.
- Lanzador apps\bin\gentle-shell.cmd, home .gentle-shell\agent.
- Engram 3.6.0 en apps\engram\engram.exe, puerto 7437; gentle-engram 0.4.2 físicamente instalado, declaración npm:gentle-engram sin pin. No ejecutar actualización masiva de extensiones.
- Claude Bridge 0.12.0 instalado; NaN y GPT-6.2 no probados funcionalmente. Gentle AI nativo 5.1.0 ausente; setup --check informa never-provisioned. No intentar eludir políticas TI.
- Herdr 0.9.5, WezTerm 20240203-110809-5046fc22; WezTerm abre Herdr por ruta directa.
## Evidencia
Arranque desde lanzador y terminal nueva, interfaz con memoria ready; doctor 10/10, lectura, escritura y recuperación de una observación de prueba; delegación explore completada. 10 agentes, 17 skills y 59 herramientas observados. No se verificó el modelo del subagente. Tras migrar Node se verificó reinicio de Windows, PATH, versiones y servidor Engram ready.
## Migración Node.js 24.23.0 (2026-12-01)
- ZIP oficial Windows x64: https://nodejs.org/dist/v24.23.0/node-v24.23.0-win-x64.zip
- SHA256: 7f8cb5585b380e593928948c25f94dedea987f5f5a8d51fbbf3b2a1511cc8772, cotejado con SHASUMS256.txt oficial.
- Extracción en apps\node-v24.23.0-win-x64. Instalar gentle-pi@5.1.0 global bajo el nuevo prefijo, previa autorización TI. No autorizar scripts adicionales de npm ni alterar controles de seguridad. Se observó aviso de postinstall para gentle-pi y protobufjs; no se habilitaron. El componente nativo sigue sin instalarse.
- Lanzador apps\bin\gentle-shell.cmd actualizado con las rutas absolutas de node.exe y node_modules\gentle-pi\bin\gentle-shell.mjs; mismo --isolated y variables Engram. PATH de usuario actualizado y respaldado. El reinicio resolvió el PATH heredado anterior.
- Diagnóstico 10/10 y recuperación de memoria previa comprobados con Node nuevo; escritura posterior no probada. Herdr mostró memoria ready antes del reinicio. Después del reinicio: versiones correctas y /compatibility ready, active_reuse_authorized true.
- Eliminado Node 24.17.0 tras comprobar procesos y referencias; su Claude Bridge global 0.9.3 también retirado. Se conserva extensión 0.12.0 en home aislado, sin prueba funcional específica. No se detectaron referencias antiguas en lanzadores ni Lua de Neovim.
- El instalador automatizado de Node no existe todavía; recuperación manual documentada, sujeta a TI.
## Actualización Git for Windows (2026-12-01)
- De 2.53.0.windows.2 a 2.56.1.windows.2 mediante instalador oficial x64, sobre instalación de usuario existente en AppData\Local\Programs\Git.
- URL y SHA256 en versions.json; digest de API oficial comparado, Authenticode Valid (firmante Johannes Schindelin). Configuración personal respaldada si existía y gitconfig de instalación respaldado localmente.
- Bash 5.3.20 y Git Credential Manager 3.1.0; credential.helper manager preservado. Git funciona también dentro de Bash. Una ruta Git en PATH.
- git ls-remote de repositorio público correcto, gh auth status activo por HTTPS, LazyGit 0.65.1 --version reconoce Git nuevo. Gentle Shell y Herdr muestran memoria ready. No se probó push ni autenticación independiente GCM.
- Recuperación manual mediante instalador aprobado y verificación de firma/hash, sin elevación ni cambios de políticas. No hay automatización de instalación de Git.
## Actualización Neovim 0.12.7 (2026-12-01)
- ZIP oficial x64 y SHA256 registrados en versions.json. Extracción paralela en apps\nvim-0.12.7\nvim-win64; PATH de usuario actualizado a bin de la nueva versión y respaldo local realizado.
- Configuración en AppData\Local\nvim respaldada; datos en AppData\Local\nvim-data preservados. Configuración activa sin repositorio Git; revisión upstream exacta desconocida.
- Arranque limpio y con GentlemanNvim verificados, Lazy 11.17.5, LazyVim, fzf-lua y vim.treesitter correctos. Parser Python devuelve module. Error E5009 inicial no reproducido en comprobaciones posteriores; causa sin determinar. Proveedores opcionales Node/Python/Perl con advertencias.
- Terminal nueva reconoce 0.12.7; ejecutable anterior 0.12.4 eliminado, configuración y plugins siguen presentes. Obsidian registrado; Orgmode no registrado. No se actualizaron plugins ni archivos Lua.
- Recuperación manual: extraer ZIP autorizado y verificado, revisar PATH y conservar configuración/datos. No hay instalador automatizado de Neovim. Comparación upstream y personalizaciones pendientes.
## Recuperación
Instalar Node/npm y dependencias autorizadas por TI. Revisar scripts y ejecutar bootstrap en preview. El nuevo setup-gentle-shell-510.ps1 propone instalación JS de versión fija, sin instalar el componente nativo. -Apply NO probado en PC nueva. No usar instaladores 480/490. Restaurar Engram autorizado y verificar /compatibility (ready y active_reuse_authorized true) antes de usar el lanzador que especifica ENGRAM_URL y ENGRAM_BIN; dichos valores omiten la detección automática, no son autorización para usar un servidor incompatible. No ejecutar memory migrate ni sustituir Engram sin respaldo y revisión. Instalar extensión 0.4.2 por separado; autenticar localmente. Validar memoria y delegación de nuevo. 
## Limpieza observada
Eliminadas instalaciones 4.8/4.9, bundle antiguo, Pi 0.73.1 y Node 20.17.0; PATH depurado. 14 archivos de sesiones respaldados y hashes comprobados, registro ATL y PATH respaldados localmente. No se conservan ejecutables anteriores como estrategia de recuperación. No se ha comprobado contenido de respaldos anteriores.
## Privacidad
Repositorio público: nunca subir auth.json, memorias, sesiones, tokens, archivos de trabajo ni configuraciones privadas. Usar respaldos corporativos autorizados.
